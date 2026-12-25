# Runbook · S03

## MV1 · SQL Server (PowerShell como administrador)
| Necesito | Comando |
|---|---|
| Estado | `Get-Service MSSQLSERVER, SQLSERVERAGENT` |
| Iniciar | `Start-Service MSSQLSERVER` |
| Detener | `Stop-Service MSSQLSERVER -Force` |
| Reiniciar | `Restart-Service MSSQLSERVER -Force` |
| Registro de errores | `Get-Content "C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Log\ERRORLOG" -Tail 40` |
| Eventos de Windows | `Get-WinEvent -FilterHashtable @{LogName='Application'; ProviderName='MSSQLSERVER'} -MaxEvents 20` |
| Puerto en escucha | `Get-NetTCPConnection -State Listen -LocalPort 1433` |
| Firewall | `Get-NetFirewallRule -DisplayName 'S03*' \| Get-NetFirewallAddressFilter` |
| Prueba desde el anfitrión | `Test-NetConnection 192.168.56.10 -Port 1433` |

## MV6 · Cassandra (bash)
| Necesito | Comando |
|---|---|
| Estado | `systemctl status cassandra --no-pager` y `nodetool status` (UN = activo) |
| Iniciar | `sudo systemctl start cassandra` |
| Detener | `nodetool drain && sudo systemctl stop cassandra` |
| Registro | `sudo journalctl -u cassandra -n 50 --no-pager` y `tail -n 50 /var/log/cassandra/system.log` |
| Puerto en escucha | `ss -ltnp \| grep 9042` |
| Firewall | `sudo firewall-cmd --list-all` |
| SELinux | `getenforce` (debe decir Enforcing) |

## Diagnóstico por síntoma
| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| `i/o timeout` al puerto 1433 | MV1 apagada o congelada, o firewall | `ping 192.168.56.10`. Si no responde y el reloj de la consola está detenido, reiniciar la MV |
| Error 18456 | Clave o usuario incorrecto | Ver el estado en ERRORLOG |
| Error 4060 | El usuario no tiene acceso a esa base | Es lo esperado fuera de su base |
| Error 229 | Falta un permiso | Revisar `rol_app` en `sql/01_esquema.sql` |
| `Unauthorized` en Cassandra | El rol no tiene ese permiso | `LIST ALL PERMISSIONS OF svc_eventos` |
| SSMS falla por canalizaciones con nombre | Named Pipes está deshabilitado | Usar `tcp:192.168.56.10,1433` |

Al arrancar MV1 y MV6 a la vez, MV1 se congeló (24-dic-2026). Conviene encender una y esperar a que responda antes de encender la otra.
