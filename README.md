# Sistema S03 · Core de cooperativa de ahorro con bitácora móvil

SQL Server 2025 en MV1 (principal) y Cassandra 5.0.9 en MV6 (secundario). Todos los datos son ficticios.

## Contenido
- `sql/`: 00 base y usuario, 01 esquema, 02 datos sintéticos, 03 conteos
- `cql/`: keyspace y tabla de eventos
- `config/`: red y firewall de cada MV, sin secretos
- `tools/`: crea la base y pide la clave del usuario
- `docs/`: ficha técnica y runbook

## Reconstruir la base en una MV limpia
Requisitos en el anfitrión: VirtualBox, `sqlcmd` y la clave de `sa` en la variable de entorno `SQLCMDPASSWORD`.

**Preparar la MV limpia** (si se parte de una instantánea):
- Clonar la instantánea anterior a la base:
  `VBoxManage clonevm MV1-SQLServer --snapshot SQLServer-cooperativa-v01 --options link,keepallmacs --name MV1-S03-clon --register`
- La clave de `sa` es la que tenía el servidor cuando se tomó la instantánea. La de `SQLServer-configurado` (19-nov) no es la actual; la de `SQLServer-cooperativa-v01` (9-dic) sí.
- Apagar MV1 antes de encender el clon: los dos usan la IP 192.168.56.10.
- Esperar a que SQL Server responda; puede tardar varios minutos después de que responda el `ping`:
  `sqlcmd -S tcp:192.168.56.10,1433 -U sa -C -N true -l 10 -Q "SELECT 1"`

Los pasos se ejecutan en PowerShell desde la carpeta `sistema-03`:

1. Crear la base y el usuario `s03_app` (pide la clave solo si no existe la variable de usuario `S03_APP_PASSWORD`):
   `powershell -ExecutionPolicy Bypass -File tools\crear_base_y_usuario.ps1`
2. Crear el esquema:
   `sqlcmd -S tcp:192.168.56.10,1433 -U sa -C -N true -b -d cooperativa_s9 -i sql\01_esquema.sql`
3. Cargar los datos:
   `sqlcmd -S tcp:192.168.56.10,1433 -U sa -C -N true -b -d cooperativa_s9 -i sql\02_datos_sinteticos.sql`
4. Comprobar los conteos:
   `sqlcmd -S tcp:192.168.56.10,1433 -U sa -C -N true -b -d cooperativa_s9 -i sql\03_conteos.sql`

`-b` detiene la ejecución ante el primer error (equivale a `ON_ERROR_STOP=1`).

## Red
Dentro de MV1, como administrador: copiar `config\mv1_red_sqlserver.ps1` a la MV (carpeta compartida de VirtualBox) y ejecutarlo con `powershell -ExecutionPolicy Bypass -File`. El clon no trae la carpeta compartida: hay que agregarla. Con `-Deshacer` se revierte. En MV6: `config/firewalld_mv6.fragmento.txt`.
