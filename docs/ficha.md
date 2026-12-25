# Ficha técnica · Sistema S03

| Campo | Valor |
|---|---|
| Sistema | S03 · Core de cooperativa de ahorro con bitácora móvil |
| Propósito | Registrar socios, cuentas, transferencias y pagos de servicios, y guardar cada acción de la app móvil como evento de auditoría |
| Usuarios típicos | Cajero, oficial de crédito, auditor, servicio de eventos y DBA |
| SGBD principal | SQL Server 2025 Developer (17.0.1000.7), relacional, centralizado, en MV1 |
| SGBD secundario | Apache Cassandra 5.0.9, columnar de familias anchas, distribuido (un nodo en el laboratorio), en MV6 |

## Por qué este par
- **SQL Server:** una transferencia toca dos cuentas y el libro de movimientos. Necesita transacciones ACID, claves foráneas y CHECK (saldo >= 0). Un servidor central evita coordinar nodos en cada operación.
- **Cassandra:** los eventos son muchos, solo se agregan y se consultan por socio y día. La clave de partición (socio_id, dia) reparte la escritura y limita el tamaño de cada partición.

## CAP y PACELC
- **Cassandra:** ante una partición de red prioriza disponibilidad (AP). En PACELC es PA/EL en su configuración por defecto: con partición elige disponibilidad y sin partición elige latencia. La consistencia se ajusta por consulta (ONE, QUORUM). Con un solo nodo y factor de replicación 1 este efecto no se observa.
- **SQL Server:** aquí es una sola instancia, sin réplicas, así que CAP y PACELC no aplican.

## Red
| MV | Sistema | SGBD | IP solo-anfitrión | IP Red NAT | Puerto | Quién se conecta |
|---|---|---|---|---|---|---|
| MV1-SQLServer | Windows Server 2022 | SQL Server 2025 | 192.168.56.10 | 192.168.100.10 | 1433 | Anfitrión 192.168.56.1: `s03_app` (aplicación) y DBA |
| MV6-Cassandra | CentOS Stream 9 | Cassandra 5.0.9 | 192.168.56.16 | 192.168.100.16 | 9042 | Anfitrión 192.168.56.1 y MV1 192.168.100.10: `svc_eventos` (solo escribe eventos) y DBA |
