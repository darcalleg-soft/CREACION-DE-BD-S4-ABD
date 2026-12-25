# Se ejecuta DENTRO de MV1 como Administrador. Deja SQL Server escuchando solo en localhost y en la IP
# host-only, y el firewall abierto solo para el anfitrion. Las reglas anteriores se deshabilitan, no se borran.
# Deshacer:  mv1_red_sqlserver.ps1 -Deshacer
param([string]$IpMV = '192.168.56.10', [string]$Origen = '192.168.56.1', [switch]$Deshacer)
$ErrorActionPreference = 'Stop'
$carpeta = $PSScriptRoot; $log = Join-Path $carpeta 'evidencia_mv1.txt'; $lista = Join-Path $carpeta 'reglas_deshabilitadas.txt'
$tcp = 'HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQLServer\SuperSocketNetLib\Tcp'
$regla = 'S03 SQL Server 1433 solo anfitrion'
function Reglas-Sql {
  Get-NetFirewallRule -Direction Inbound -Action Allow -Enabled True | Where-Object {
    $p = $_ | Get-NetFirewallPortFilter; $a = $_ | Get-NetFirewallApplicationFilter
    ($p.LocalPort -contains '1433') -or ($p.LocalPort -contains '1434') -or ($a.Program -like '*sqlservr.exe') -or ($a.Program -like '*sqlbrowser.exe') }
}
function Foto($t) {
  "===== $t  $(Get-Date -Format s)"
  '--- Perfiles del firewall';  Get-NetFirewallProfile | Format-Table Name, Enabled, DefaultInboundAction -AutoSize
  '--- Reglas de entrada que afectan a SQL Server'
  Reglas-Sql | ForEach-Object { $p = $_ | Get-NetFirewallPortFilter; $d = $_ | Get-NetFirewallAddressFilter
    [pscustomobject]@{Regla=$_.DisplayName; Protocolo=$p.Protocol; Puerto=($p.LocalPort -join ','); Origen=($d.RemoteAddress -join ',')} } | Format-Table -AutoSize
  '--- Puertos en escucha'; Get-NetTCPConnection -State Listen -LocalPort 1433,1434 -ErrorAction SilentlyContinue | Format-Table LocalAddress, LocalPort -AutoSize
  '--- Servicio'; Get-Service MSSQLSERVER, SQLSERVERAGENT | Format-Table Name, Status, StartType -AutoSize
  "ListenOnAllIPs = $((Get-ItemProperty $tcp).ListenOnAllIPs)"
}
Foto 'ANTES' | Out-String -Width 160 | Tee-Object $log
if ($Deshacer) {
  Set-ItemProperty $tcp ListenOnAllIPs 1
  if (Test-Path $lista) { Get-Content $lista | ForEach-Object { Enable-NetFirewallRule -Name $_ } }
  Get-NetFirewallRule -DisplayName $regla -ErrorAction SilentlyContinue | Remove-NetFirewallRule
} else {
  $n = 0
  Get-ChildItem $tcp | Where-Object PSChildName -match '^IP\d+$' | ForEach-Object {
    $ip = (Get-ItemProperty $_.PSPath).IpAddress; $si = $ip -in $IpMV, '127.0.0.1'
    if ($si) { $n++; Set-ItemProperty $_.PSPath TcpPort '1433' }
    Set-ItemProperty $_.PSPath Enabled ([int]$si) }
  if ($n -ne 2) { throw "Esperaba 2 interfaces ($IpMV y 127.0.0.1) y hallé $n; no cambio nada mas." }
  Set-ItemProperty $tcp ListenOnAllIPs 0
  if (-not (Get-NetFirewallRule -DisplayName $regla -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName $regla -Direction Inbound -Action Allow -Protocol TCP -LocalPort 1433 -LocalAddress $IpMV -RemoteAddress $Origen | Out-Null }
  Reglas-Sql | Where-Object DisplayName -ne $regla | ForEach-Object { $_.Name | Add-Content $lista; $_ | Disable-NetFirewallRule }
}
Restart-Service MSSQLSERVER -Force; Start-Sleep 15
Foto 'DESPUES' | Out-String -Width 160 | Tee-Object $log -Append
Write-Host "Evidencia guardada en $log" -ForegroundColor Green
