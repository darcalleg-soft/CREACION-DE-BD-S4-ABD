# Se ejecuta en el ANFITRION. Lee el estado de Cassandra en MV6 por ssh (sin sudo, no cambia nada)
# y prueba desde MV6 que MV1 rechaza la conexion al 1433. Guarda evidencia_mv6.txt (fuera de Git).
$ErrorActionPreference = 'Continue'
$destino = Join-Path (Split-Path $PSScriptRoot -Parent) 'evidencia_mv6.txt'
$remoto = @'
r() { echo; echo "\$ $*"; eval "$*" 2>&1; }
r 'head -2 /etc/os-release'
r 'systemctl status cassandra --no-pager | head -5'
r 'nodetool version'
r 'nodetool status'
r getenforce
r 'ss -ltn | grep -E ":(9042|7000|7199) "'
r 'grep -E "^(authenticator|authorizer|listen_address|rpc_address|native_transport_port)" /etc/cassandra/conf/cassandra.yaml'
r 'cqlsh 192.168.56.16 -e "SELECT release_version, cluster_name FROM system.local; SELECT COUNT(*) FROM cooperativa_eventos.eventos_por_socio_y_dia; LIST ROLES; LIST ALL PERMISSIONS OF svc_eventos;"'
r 'cqlsh 192.168.56.16 -u cassandra -p clave-incorrecta -e "DESCRIBE KEYSPACES"'
for ip in 192.168.56.10 192.168.100.10; do
  echo; echo "\$ conexion desde MV6 a $ip:1433"
  if timeout 5 bash -c "</dev/tcp/$ip/1433" 2>/dev/null; then echo ABIERTO; else echo "RECHAZADO (codigo $?)"; fi
done
'@
$b64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(($remoto -replace "`r", '')))
$salida = & ssh -i "$env:USERPROFILE\.ssh\id_mv6" darwin@192.168.56.16 "echo $b64 | base64 -d | bash"
$salida | Out-File $destino -Encoding utf8
$salida
Write-Host "Guardado en $destino" -ForegroundColor Green
