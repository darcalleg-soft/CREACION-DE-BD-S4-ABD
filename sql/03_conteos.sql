-- 03_conteos.sql · compara filas reales con las esperadas; falla si algo no coincide
:on error exit
SET NOCOUNT ON;
DECLARE @r TABLE(tabla varchar(30) PRIMARY KEY, esperado bigint, obtenido bigint);
INSERT @r VALUES
('agencias',5,(SELECT COUNT_BIG(*) FROM coop.agencias)),('tipos_cuenta',4,(SELECT COUNT_BIG(*) FROM coop.tipos_cuenta)),
('proveedores',6,(SELECT COUNT_BIG(*) FROM coop.proveedores)),('tarifas_comision',8,(SELECT COUNT_BIG(*) FROM coop.tarifas_comision)),
('cajeros',10,(SELECT COUNT_BIG(*) FROM coop.cajeros)),('socios',10000,(SELECT COUNT_BIG(*) FROM coop.socios)),
('cuentas',15000,(SELECT COUNT_BIG(*) FROM coop.cuentas)),('tarjetas',5000,(SELECT COUNT_BIG(*) FROM coop.tarjetas)),
('limites',22500,(SELECT COUNT_BIG(*) FROM coop.limites)),('transferencias',1000,(SELECT COUNT_BIG(*) FROM coop.transferencias)),
('pagos_servicio',500,(SELECT COUNT_BIG(*) FROM coop.pagos_servicio)),('movimientos',1007500,(SELECT COUNT_BIG(*) FROM coop.movimientos)),
('intentos_acceso',2000,(SELECT COUNT_BIG(*) FROM coop.intentos_acceso)),('eventos_movil',2000,(SELECT COUNT_BIG(*) FROM coop.eventos_movil)),
('auditoria',0,(SELECT COUNT_BIG(*) FROM coop.auditoria));
SELECT tabla, esperado, obtenido, IIF(esperado = obtenido, 'OK', 'DIFERENTE') AS estado FROM @r ORDER BY tabla;
WITH ult AS (
  SELECT cuenta_id, saldo_resultante, ROW_NUMBER() OVER (PARTITION BY cuenta_id ORDER BY id DESC) AS n FROM coop.movimientos)
SELECT SUM(c.saldo) AS saldo_total, SUM(IIF(c.saldo = u.saldo_resultante, 0, 1)) AS cuentas_descuadradas
FROM coop.cuentas c LEFT JOIN ult u ON u.cuenta_id = c.id AND u.n = 1;
IF EXISTS (SELECT 1 FROM @r WHERE esperado <> obtenido) THROW 50002, N'Los conteos no coinciden.', 1;
PRINT 'OK 03: los 15 conteos coinciden';
GO
