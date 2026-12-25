# Se ejecuta en el ANFITRION. Pide la clave de s03_app, la guarda como variable de entorno del usuario
# (S03_APP_PASSWORD, fuera del repositorio) y ejecuta sql/00_base_y_usuario.sql como administrador.
# La clave de sa se toma de SQLCMDPASSWORD.
param([string]$Servidor = '192.168.56.10', [string]$Base = 'cooperativa_s9')
$ErrorActionPreference = 'Stop'
$raiz = Split-Path $PSScriptRoot -Parent
function Leer-Texto($m) { $s = Read-Host $m -AsSecureString
  [Runtime.InteropServices.Marshal]::PtrToStringBSTR([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)) }
$clave = [Environment]::GetEnvironmentVariable('S03_APP_PASSWORD', 'User')
if (-not $clave) {
  do {
    $clave = Leer-Texto 'Clave nueva para s03_app (12 o mas: mayuscula, minuscula, numero y uno de . _ - ! # + =)'
    $bien = $clave -cmatch '^[A-Za-z0-9._\-!#+=]{12,}$' -and $clave -cmatch '[A-Z]' -and $clave -cmatch '[a-z]' -and $clave -match '[0-9]'
    if (-not $bien) { Write-Host 'No cumple las reglas, intenta otra vez.' -ForegroundColor Yellow; continue }
    if ($clave -cne (Leer-Texto 'Repite la clave')) { Write-Host 'No coinciden.' -ForegroundColor Yellow; $bien = $false }
  } until ($bien)
  [Environment]::SetEnvironmentVariable('S03_APP_PASSWORD', $clave, 'User')
}
if (-not $env:SQLCMDPASSWORD) { $env:SQLCMDPASSWORD = [Environment]::GetEnvironmentVariable('SQLCMDPASSWORD', 'User') }
$env:S03_APP_PASSWORD = $clave
& sqlcmd -S "tcp:$Servidor,1433" -U sa -C -N true -b -v "DB=$Base" -i "$raiz\sql\00_base_y_usuario.sql"
if ($LASTEXITCODE -ne 0) { Write-Host "Fallo (codigo $LASTEXITCODE)" -ForegroundColor Red; exit 1 }
Write-Host "Listo: base $Base y usuario s03_app creados en $Servidor" -ForegroundColor Green
