-- 02_datos_sinteticos.sql · S03 · datos ficticios y repetibles (sin NEWID, RAND ni GETDATE)
-- Mismo script = mismas filas y mismos saldos en cualquier servidor. GENERATE_SERIES equivale a generate_series.
:on error exit
SET NOCOUNT ON; SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
INSERT coop.agencias(codigo, nombre, ciudad) VALUES
 ('AG-01',N'Matriz Quevedo',N'Quevedo'),('AG-02',N'Agencia Buena Fe',N'Buena Fe'),('AG-03',N'Agencia Valencia',N'Valencia'),
 ('AG-04',N'Agencia Mocache',N'Mocache'),('AG-05',N'Agencia Babahoyo',N'Babahoyo');
INSERT coop.tipos_cuenta(nombre, tasa_interes_anual, saldo_minimo) VALUES
 (N'Ahorro a la vista',1.50,10),(N'Ahorro programado',4.00,50),(N'Ahorro infantil',2.00,5),(N'Cuenta básica',0,0);
INSERT coop.proveedores(nombre, tipo_servicio) VALUES
 (N'Eléctrica del Litoral (ficticia)','LUZ'),(N'Agua Potable Quevedo (ficticia)','AGUA'),(N'Telefonía Andina (ficticia)','TELEFONIA'),
 (N'FibraRío Internet (ficticia)','INTERNET'),(N'Cable Guayas TV (ficticia)','TV'),(N'Municipio de Quevedo (ficticio)','MUNICIPIO');
INSERT coop.tarifas_comision(operacion, canal, monto_desde, monto_hasta, comision_fija, comision_pct) VALUES
 ('TRANSFERENCIA','APP',0,500,0,0),('TRANSFERENCIA','APP',500,999999,0.25,0.1),('TRANSFERENCIA','VENTANILLA',0,999999,0.5,0),
 ('PAGO_SERVICIO','APP',0,999999,0.3,0),('PAGO_SERVICIO','VENTANILLA',0,999999,0.45,0),('PAGO_SERVICIO','CAJERO_ATM',0,999999,0.35,0),
 ('RETIRO','CAJERO_ATM',0,100,0,0),('RETIRO','CAJERO_ATM',100,999999,0.5,0);
INSERT coop.cajeros(cedula, nombres, apellidos, agencia_id)
SELECT '99' + RIGHT(CONCAT('00000000', 90000000 + g), 8), CONCAT(N'Cajero ', g), N'Ficticio', 1 + (g - 1) % 5
FROM (SELECT value g FROM GENERATE_SERIES(1, 10)) x ORDER BY g;

INSERT coop.socios(cedula, nombres, apellidos, fecha_nacimiento, telefono, email, agencia_id, fecha_ingreso, preferencias_app)
SELECT '99' + RIGHT(CONCAT('00000000', g), 8),
       CHOOSE(1 + g % 8, N'María',N'José',N'Ana',N'Luis',N'Rosa',N'Carlos',N'Elena',N'Pedro'),
       CHOOSE(1 + g % 7, N'Vera',N'Zambrano',N'Cedeño',N'Mora',N'Macías',N'Loor',N'Bravo') + N' ' +
       CHOOSE(1 + g % 5, N'Andrade',N'Vélez',N'Ponce',N'Intriago',N'Rivas'),
       DATEADD(day, g % 14000, '1960-01-01'), CONCAT('09', RIGHT(CONCAT('00000000', g), 8)),
       CONCAT('socio', g, '@correo.ficticio'), 1 + g % 5, DATEADD(day, g % 2000, '2020-01-01'),
       N'{"idioma":"es","notificaciones":["push"]}'
FROM (SELECT value g FROM GENERATE_SERIES(1, 10000)) x ORDER BY g;

INSERT coop.cuentas(numero, socio_id, tipo_cuenta_id, agencia_id, apertura)
SELECT '40' + RIGHT(CONCAT('0000000000', g), 10), 1 + (g - 1) % 10000, 1 + g % 4, 1 + g % 5, DATEADD(day, g % 300, '2025-01-01')
FROM (SELECT value g FROM GENERATE_SERIES(1, 15000)) x ORDER BY g;

INSERT coop.tarjetas(cuenta_id, numero, tipo, vence)
SELECT g, '9999' + RIGHT(CONCAT('000000000000', g), 12), IIF(g % 4 = 0, 'CREDITO', 'DEBITO'), '2030-12-31'
FROM (SELECT value g FROM GENERATE_SERIES(1, 5000)) x ORDER BY g;

INSERT coop.limites(cuenta_id, canal, monto_diario)
SELECT g.value, c.canal, c.monto FROM GENERATE_SERIES(1, 7500) g
CROSS JOIN (VALUES ('APP', 1000), ('VENTANILLA', 5000), ('CAJERO_ATM', 500)) c(canal, monto);

INSERT coop.transferencias(cuenta_origen_id, cuenta_destino_id, monto, canal, fecha, concepto)
SELECT g, g + 5000, 20 + g % 80, 'APP', DATEADD(minute, g, CAST('2026-12-01T08:00:00-05:00' AS datetimeoffset)), N'Transferencia sintética'
FROM (SELECT value g FROM GENERATE_SERIES(1, 1000)) x ORDER BY g;

INSERT coop.pagos_servicio(cuenta_id, proveedor_id, referencia, monto, canal, fecha)
SELECT g + 2000, 1 + g % 6, CONCAT('REF-', g), 10 + g % 60, 'APP', DATEADD(minute, g, CAST('2026-12-02T08:00:00-05:00' AS datetimeoffset))
FROM (SELECT value g FROM GENERATE_SERIES(1, 500)) x ORDER BY g;

INSERT coop.intentos_acceso(socio_id, fecha, exitoso, ip, dispositivo)
SELECT 1 + g % 10000, DATEADD(minute, g, CAST('2026-12-01T06:00:00-05:00' AS datetimeoffset)), IIF(g % 10 = 0, 0, 1),
       CONCAT('10.20.', g % 250, '.', 1 + g % 200), CONCAT(N'Android Modelo-', 1 + g % 5)
FROM (SELECT value g FROM GENERATE_SERIES(1, 2000)) x ORDER BY g;

INSERT coop.eventos_movil(socio_id, fecha, tipo, detalle)
SELECT 1 + g % 10000, DATEADD(minute, g, CAST('2026-12-01T06:00:00-05:00' AS datetimeoffset)),
       CHOOSE(1 + g % 4, 'LOGIN', 'CONSULTA_SALDO', 'TRANSFERENCIA', 'PAGO_SERVICIO'),
       CONCAT(N'{"ip":"10.20.', g % 250, N'.', 1 + g % 200, N'","app_version":"3.2.1"}')
FROM (SELECT value g FROM GENERATE_SERIES(1, 2000)) x ORDER BY g;
GO
-- 15 000 cuentas x 67 movimientos = 1 005 000. Apertura de 500 y ciclos deposito, deposito, retiro:
-- cada deposito (50 a 145) supera a cada retiro (5 a 49), asi que el saldo nunca es negativo.
-- La suma por ventana calcula el saldo_resultante de cada fila.
WITH base AS (
  SELECT c.value AS cta, k.value AS k,
         CASE WHEN k.value = 1 THEN 'DEPOSITO' WHEN k.value % 3 = 0 THEN 'RETIRO' ELSE 'DEPOSITO' END AS tipo,
         CAST(CASE WHEN k.value = 1 THEN 500 WHEN k.value % 3 = 0 THEN 5 + (c.value * 7 + k.value * 13) % 45
                   ELSE 50 + (c.value * 11 + k.value * 17) % 96 END AS numeric(12,2)) AS monto,
         CHOOSE(1 + (c.value + k.value) % 3, 'APP', 'VENTANILLA', 'CAJERO_ATM') AS canal,
         DATEADD(minute, (c.value * 37) % 1440, DATEADD(day, 5 * k.value, CAST('2025-12-20T00:00:00-05:00' AS datetimeoffset))) AS fecha,
         CAST(NULL AS int) AS trf, CAST(NULL AS int) AS pago
  FROM GENERATE_SERIES(1, 15000) c CROSS JOIN GENERATE_SERIES(1, 67) k),
todo AS (
  SELECT * FROM base
  UNION ALL SELECT cuenta_origen_id,  100, 'TRANSF_ENVIADA',  monto, canal, fecha, id, NULL FROM coop.transferencias
  UNION ALL SELECT cuenta_destino_id, 101, 'TRANSF_RECIBIDA', monto, canal, fecha, id, NULL FROM coop.transferencias
  UNION ALL SELECT cuenta_id,         102, 'PAGO_SERVICIO',   monto, canal, fecha, NULL, id FROM coop.pagos_servicio)
INSERT coop.movimientos WITH (TABLOCK)(cuenta_id, tipo, monto, saldo_resultante, canal, fecha, cajero_id, transferencia_id, pago_id)
SELECT cta, tipo, monto,
       SUM(IIF(tipo IN ('DEPOSITO','TRANSF_RECIBIDA'), monto, -monto)) OVER (PARTITION BY cta ORDER BY k ROWS UNBOUNDED PRECEDING),
       canal, fecha, IIF(canal = 'VENTANILLA', 1 + cta % 10, NULL), trf, pago
FROM todo ORDER BY cta, k;

UPDATE c SET saldo = m.saldo
FROM coop.cuentas c JOIN (
  SELECT cuenta_id, SUM(IIF(tipo IN ('DEPOSITO','TRANSF_RECIBIDA'), monto, -monto)) AS saldo
  FROM coop.movimientos GROUP BY cuenta_id) m ON m.cuenta_id = c.id;
PRINT 'OK 02: datos cargados';
GO
