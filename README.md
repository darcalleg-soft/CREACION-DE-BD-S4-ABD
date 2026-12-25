# Sistema S03 · Core de cooperativa de ahorro con bitácora móvil

SQL Server 2025 en MV1 (principal) y Cassandra 5.0.9 en MV6 (secundario). Todos los datos son ficticios.

## Contenido
- `sql/`: 00 base y usuario, 01 esquema, 02 datos sintéticos, 03 conteos
- `cql/`: keyspace y tabla de eventos
- `config/`: red y firewall de cada MV, sin secretos
- `tools/`: crea la base y pide la clave del usuario
- `docs/`: ficha técnica y runbook

## Reconstruir la base en una MV limpia
Requisitos: MV1 con SQL Server 2025 y `sqlcmd` en el anfitrión. La clave de `sa` va en la variable de entorno `SQLCMDPASSWORD`.

1. Crear la base y el usuario `s03_app` (pide la clave):
   `powershell -ExecutionPolicy Bypass -File tools\crear_base_y_usuario.ps1`
2. Crear el esquema:
   `sqlcmd -S tcp:192.168.56.10,1433 -U sa -C -N true -b -d cooperativa_s9 -i sql\01_esquema.sql`
3. Cargar los datos:
   `sqlcmd -S tcp:192.168.56.10,1433 -U sa -C -N true -b -d cooperativa_s9 -i sql\02_datos_sinteticos.sql`
4. Comprobar los conteos:
   `sqlcmd -S tcp:192.168.56.10,1433 -U sa -C -N true -b -d cooperativa_s9 -i sql\03_conteos.sql`

`-b` detiene la ejecución ante el primer error (equivale a `ON_ERROR_STOP=1`).

## Red
Dentro de MV1, como administrador: `config\mv1_red_sqlserver.ps1`. En MV6: `config/firewalld_mv6.fragmento.txt`.
