-- 01_esquema.sql · S03 · 15 tablas, claves, restricciones, índices, 3 vistas y permisos
:on error exit
SET NOCOUNT ON; SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON; SET ANSI_NULLS ON;
GO
CREATE SCHEMA coop;
GO
CREATE TABLE coop.agencias(
  id int IDENTITY CONSTRAINT pk_agencias PRIMARY KEY,
  codigo varchar(6) NOT NULL CONSTRAINT uq_agencias_codigo UNIQUE,
  nombre nvarchar(60) NOT NULL CONSTRAINT uq_agencias_nombre UNIQUE,
  ciudad nvarchar(40) NOT NULL);
CREATE TABLE coop.tipos_cuenta(
  id int IDENTITY CONSTRAINT pk_tipos_cuenta PRIMARY KEY,
  nombre nvarchar(40) NOT NULL CONSTRAINT uq_tipos_cuenta UNIQUE,
  tasa_interes_anual numeric(5,2) NOT NULL CONSTRAINT ck_tipos_tasa CHECK (tasa_interes_anual BETWEEN 0 AND 20),
  saldo_minimo numeric(12,2) NOT NULL DEFAULT 0 CONSTRAINT ck_tipos_minimo CHECK (saldo_minimo >= 0));
CREATE TABLE coop.proveedores(
  id int IDENTITY CONSTRAINT pk_proveedores PRIMARY KEY,
  nombre nvarchar(80) NOT NULL CONSTRAINT uq_proveedores UNIQUE,
  tipo_servicio varchar(10) NOT NULL CONSTRAINT ck_prov_tipo CHECK (tipo_servicio IN ('LUZ','AGUA','TELEFONIA','INTERNET','TV','MUNICIPIO')),
  activo bit NOT NULL DEFAULT 1);
CREATE TABLE coop.tarifas_comision(
  id int IDENTITY CONSTRAINT pk_tarifas PRIMARY KEY,
  operacion varchar(13) NOT NULL CONSTRAINT ck_tar_oper CHECK (operacion IN ('TRANSFERENCIA','PAGO_SERVICIO','RETIRO')),
  canal varchar(10) NOT NULL CONSTRAINT ck_tar_canal CHECK (canal IN ('APP','VENTANILLA','CAJERO_ATM')),
  monto_desde numeric(12,2) NOT NULL CONSTRAINT ck_tar_desde CHECK (monto_desde >= 0),
  monto_hasta numeric(12,2) NOT NULL,
  comision_fija numeric(8,2) NOT NULL DEFAULT 0 CONSTRAINT ck_tar_fija CHECK (comision_fija >= 0),
  comision_pct numeric(5,3) NOT NULL DEFAULT 0 CONSTRAINT ck_tar_pct CHECK (comision_pct BETWEEN 0 AND 5),
  CONSTRAINT ck_tar_rango CHECK (monto_hasta > monto_desde),
  CONSTRAINT uq_tarifas UNIQUE (operacion, canal, monto_desde));
CREATE TABLE coop.socios(
  id int IDENTITY CONSTRAINT pk_socios PRIMARY KEY,
  cedula char(10) NOT NULL CONSTRAINT uq_socios_cedula UNIQUE
    CONSTRAINT ck_soc_cedula CHECK (cedula LIKE '99[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
  nombres nvarchar(60) NOT NULL, apellidos nvarchar(60) NOT NULL,
  fecha_nacimiento date NOT NULL CONSTRAINT ck_soc_nac CHECK (fecha_nacimiento > '1900-01-01'),
  telefono varchar(10) NULL, email varchar(80) NULL,
  agencia_id int NOT NULL CONSTRAINT fk_soc_agencia REFERENCES coop.agencias(id),
  fecha_ingreso date NOT NULL,
  estado varchar(9) NOT NULL DEFAULT 'ACTIVO' CONSTRAINT ck_soc_estado CHECK (estado IN ('ACTIVO','BLOQUEADO','INACTIVO')),
  preferencias_app json NULL,
  CONSTRAINT ck_soc_fechas CHECK (fecha_ingreso > fecha_nacimiento));
CREATE TABLE coop.cajeros(
  id int IDENTITY CONSTRAINT pk_cajeros PRIMARY KEY,
  cedula char(10) NOT NULL CONSTRAINT uq_cajeros UNIQUE
    CONSTRAINT ck_caj_cedula CHECK (cedula LIKE '99[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
  nombres nvarchar(60) NOT NULL, apellidos nvarchar(60) NOT NULL,
  agencia_id int NOT NULL CONSTRAINT fk_caj_agencia REFERENCES coop.agencias(id),
  activo bit NOT NULL DEFAULT 1);
CREATE TABLE coop.cuentas(
  id int IDENTITY CONSTRAINT pk_cuentas PRIMARY KEY,
  numero char(12) NOT NULL CONSTRAINT uq_cuentas UNIQUE
    CONSTRAINT ck_cta_numero CHECK (numero LIKE '40[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
  socio_id int NOT NULL CONSTRAINT fk_cta_socio REFERENCES coop.socios(id),
  tipo_cuenta_id int NOT NULL CONSTRAINT fk_cta_tipo REFERENCES coop.tipos_cuenta(id),
  agencia_id int NOT NULL CONSTRAINT fk_cta_agencia REFERENCES coop.agencias(id),
  saldo numeric(14,2) NOT NULL DEFAULT 0 CONSTRAINT ck_cta_saldo CHECK (saldo >= 0),
  estado varchar(9) NOT NULL DEFAULT 'ACTIVA' CONSTRAINT ck_cta_estado CHECK (estado IN ('ACTIVA','BLOQUEADA','CERRADA')),
  apertura date NOT NULL);
CREATE TABLE coop.tarjetas(
  id int IDENTITY CONSTRAINT pk_tarjetas PRIMARY KEY,
  cuenta_id int NOT NULL CONSTRAINT fk_tar_cuenta REFERENCES coop.cuentas(id),
  numero char(16) NOT NULL CONSTRAINT uq_tarjetas UNIQUE
    CONSTRAINT ck_tarj_numero CHECK (numero LIKE '9999[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'),
  tipo varchar(7) NOT NULL CONSTRAINT ck_tarj_tipo CHECK (tipo IN ('DEBITO','CREDITO')),
  vence date NOT NULL,
  estado varchar(9) NOT NULL DEFAULT 'ACTIVA' CONSTRAINT ck_tarj_estado CHECK (estado IN ('ACTIVA','BLOQUEADA','CANCELADA')));
CREATE TABLE coop.limites(
  cuenta_id int NOT NULL CONSTRAINT fk_lim_cuenta REFERENCES coop.cuentas(id),
  canal varchar(10) NOT NULL CONSTRAINT ck_lim_canal CHECK (canal IN ('APP','VENTANILLA','CAJERO_ATM')),
  monto_diario numeric(12,2) NOT NULL CONSTRAINT ck_lim_monto CHECK (monto_diario > 0),
  CONSTRAINT pk_limites PRIMARY KEY (cuenta_id, canal));
CREATE TABLE coop.transferencias(
  id int IDENTITY CONSTRAINT pk_transferencias PRIMARY KEY,
  cuenta_origen_id int NOT NULL CONSTRAINT fk_trf_origen REFERENCES coop.cuentas(id),
  cuenta_destino_id int NOT NULL CONSTRAINT fk_trf_destino REFERENCES coop.cuentas(id),
  monto numeric(12,2) NOT NULL CONSTRAINT ck_trf_monto CHECK (monto > 0),
  comision numeric(8,2) NOT NULL DEFAULT 0 CONSTRAINT ck_trf_comision CHECK (comision >= 0),
  canal varchar(10) NOT NULL CONSTRAINT ck_trf_canal CHECK (canal IN ('APP','VENTANILLA','CAJERO_ATM')),
  fecha datetimeoffset NOT NULL,
  estado varchar(10) NOT NULL DEFAULT 'APLICADA' CONSTRAINT ck_trf_estado CHECK (estado IN ('APLICADA','RECHAZADA','REVERSADA')),
  concepto nvarchar(100) NULL,
  CONSTRAINT ck_trf_distintas CHECK (cuenta_origen_id <> cuenta_destino_id));
CREATE TABLE coop.pagos_servicio(
  id int IDENTITY CONSTRAINT pk_pagos PRIMARY KEY,
  cuenta_id int NOT NULL CONSTRAINT fk_pag_cuenta REFERENCES coop.cuentas(id),
  proveedor_id int NOT NULL CONSTRAINT fk_pag_proveedor REFERENCES coop.proveedores(id),
  referencia varchar(20) NOT NULL,
  monto numeric(12,2) NOT NULL CONSTRAINT ck_pag_monto CHECK (monto > 0),
  comision numeric(8,2) NOT NULL DEFAULT 0 CONSTRAINT ck_pag_comision CHECK (comision >= 0),
  canal varchar(10) NOT NULL CONSTRAINT ck_pag_canal CHECK (canal IN ('APP','VENTANILLA','CAJERO_ATM')),
  fecha datetimeoffset NOT NULL);
CREATE TABLE coop.movimientos(
  id bigint IDENTITY CONSTRAINT pk_movimientos PRIMARY KEY,
  cuenta_id int NOT NULL CONSTRAINT fk_mov_cuenta REFERENCES coop.cuentas(id),
  tipo varchar(15) NOT NULL CONSTRAINT ck_mov_tipo CHECK (tipo IN ('DEPOSITO','RETIRO','TRANSF_ENVIADA','TRANSF_RECIBIDA','PAGO_SERVICIO','COMISION','INTERES')),
  monto numeric(12,2) NOT NULL CONSTRAINT ck_mov_monto CHECK (monto > 0),
  saldo_resultante numeric(14,2) NOT NULL CONSTRAINT ck_mov_saldo CHECK (saldo_resultante >= 0),
  canal varchar(10) NOT NULL CONSTRAINT ck_mov_canal CHECK (canal IN ('APP','VENTANILLA','CAJERO_ATM','SISTEMA')),
  fecha datetimeoffset NOT NULL,
  cajero_id int NULL CONSTRAINT fk_mov_cajero REFERENCES coop.cajeros(id),
  transferencia_id int NULL CONSTRAINT fk_mov_transf REFERENCES coop.transferencias(id),
  pago_id int NULL CONSTRAINT fk_mov_pago REFERENCES coop.pagos_servicio(id),
  CONSTRAINT ck_mov_transf CHECK (tipo NOT IN ('TRANSF_ENVIADA','TRANSF_RECIBIDA') OR transferencia_id IS NOT NULL),
  CONSTRAINT ck_mov_pago CHECK (tipo <> 'PAGO_SERVICIO' OR pago_id IS NOT NULL),
  CONSTRAINT ck_mov_ventanilla CHECK (canal <> 'VENTANILLA' OR cajero_id IS NOT NULL));
CREATE TABLE coop.intentos_acceso(
  id bigint IDENTITY CONSTRAINT pk_intentos PRIMARY KEY,
  socio_id int NOT NULL CONSTRAINT fk_int_socio REFERENCES coop.socios(id),
  fecha datetimeoffset NOT NULL, exitoso bit NOT NULL, ip varchar(45) NOT NULL, dispositivo nvarchar(60) NOT NULL);
CREATE TABLE coop.eventos_movil(
  id bigint IDENTITY CONSTRAINT pk_eventos PRIMARY KEY,
  socio_id int NOT NULL CONSTRAINT fk_eve_socio REFERENCES coop.socios(id),
  fecha datetimeoffset NOT NULL,
  tipo varchar(16) NOT NULL CONSTRAINT ck_eve_tipo CHECK (tipo IN ('LOGIN','LOGIN_FALLIDO','CONSULTA_SALDO','TRANSFERENCIA','PAGO_SERVICIO','BLOQUEO','CAMBIO_CLAVE')),
  detalle json NOT NULL, publicado bit NOT NULL DEFAULT 0);
CREATE TABLE coop.auditoria(
  id bigint IDENTITY CONSTRAINT pk_auditoria PRIMARY KEY,
  tabla sysname NOT NULL, operacion varchar(6) NOT NULL,
  usuario sysname NOT NULL DEFAULT SUSER_SNAME(),
  momento datetimeoffset NOT NULL DEFAULT (SYSDATETIMEOFFSET() AT TIME ZONE 'SA Pacific Standard Time'),
  antes json NULL, despues json NULL);
GO
CREATE INDEX ix_cuentas_socio ON coop.cuentas(socio_id);
CREATE INDEX ix_movimientos_cuenta_fecha ON coop.movimientos(cuenta_id, fecha);
CREATE INDEX ix_intentos_socio_fecha ON coop.intentos_acceso(socio_id, fecha DESC);
CREATE INDEX ix_eventos_pendientes ON coop.eventos_movil(id) WHERE publicado = 0;
CREATE UNIQUE INDEX ux_socios_email ON coop.socios(email) WHERE email IS NOT NULL;
CREATE UNIQUE INDEX ux_tarjetas_activa ON coop.tarjetas(cuenta_id) WHERE estado = 'ACTIVA';
GO
CREATE VIEW coop.v_cuentas_ventanilla AS
SELECT c.numero, s.cedula, s.apellidos + N', ' + s.nombres AS titular, t.nombre AS tipo_cuenta, c.saldo, c.estado, a.nombre AS agencia
FROM coop.cuentas c JOIN coop.socios s ON s.id = c.socio_id
JOIN coop.tipos_cuenta t ON t.id = c.tipo_cuenta_id JOIN coop.agencias a ON a.id = c.agencia_id;
GO
CREATE VIEW coop.v_tarjetas_enmascaradas AS
SELECT t.id, c.numero AS cuenta, 'XXXX-XXXX-XXXX-' + RIGHT(t.numero, 4) AS tarjeta, t.tipo, t.vence, t.estado
FROM coop.tarjetas t JOIN coop.cuentas c ON c.id = t.cuenta_id;
GO
CREATE VIEW coop.v_captaciones_agencia AS
SELECT a.nombre AS agencia, COUNT(*) AS cuentas, SUM(c.saldo) AS saldo_total
FROM coop.cuentas c JOIN coop.agencias a ON a.id = c.agencia_id GROUP BY a.nombre;
GO
-- Permisos mínimos de la aplicación: lee, registra operaciones y actualiza saldos. Sin DELETE ni DDL.
GRANT SELECT ON SCHEMA::coop TO rol_app;
GRANT INSERT ON coop.movimientos     TO rol_app;
GRANT INSERT ON coop.transferencias  TO rol_app;
GRANT INSERT ON coop.pagos_servicio  TO rol_app;
GRANT INSERT ON coop.intentos_acceso TO rol_app;
GRANT INSERT ON coop.eventos_movil   TO rol_app;
GRANT UPDATE ON coop.cuentas(saldo, estado)   TO rol_app;
GRANT UPDATE ON coop.eventos_movil(publicado) TO rol_app;
DENY  SELECT ON coop.tarjetas  TO rol_app;   -- dato sensible: solo por la vista enmascarada
DENY  SELECT ON coop.auditoria TO rol_app;
PRINT 'OK 01: esquema creado';
GO
