-- 00_base_y_usuario.sql · S03 · lo ejecuta un administrador UNA vez por servidor
-- Crea la base, un dueño que no es sysadmin y el usuario de la aplicación.
-- Variables: DB (nombre de la base) y S03_APP_PASSWORD (variable de entorno, no se escribe aquí).
:on error exit
SET NOCOUNT ON;
IF DB_ID(N'$(DB)') IS NOT NULL THROW 50001, N'La base ya existe: este script es para una instalación limpia.', 1;
GO
CREATE DATABASE [$(DB)] COLLATE Latin1_General_100_CI_AS_SC_UTF8;
GO
ALTER DATABASE [$(DB)] SET RECOVERY SIMPLE;   -- solo para la carga; producción usa FULL (RPO 5 min)
GO
-- Dueño: login deshabilitado y con clave aleatoria que nadie conoce. Solo sirve para no dejar a sa como dueño.
IF SUSER_ID(N's03_dueno') IS NULL
BEGIN
  DECLARE @q nvarchar(max) = N'CREATE LOGIN s03_dueno WITH PASSWORD = ''' + CONVERT(nvarchar(200), CRYPT_GEN_RANDOM(40), 1)
                           + N'aZ!'', CHECK_POLICY = ON; ALTER LOGIN s03_dueno DISABLE;';
  EXEC (@q);
END;
ALTER AUTHORIZATION ON DATABASE::[$(DB)] TO s03_dueno;
GO
-- Usuario de la aplicación: equivale a CREATE ROLE <usuario_app> LOGIN de PostgreSQL.
IF SUSER_ID(N's03_app') IS NULL
  CREATE LOGIN s03_app WITH PASSWORD = N'$(S03_APP_PASSWORD)', CHECK_POLICY = ON, DEFAULT_DATABASE = [$(DB)];
GO
USE [$(DB)];
GO
CREATE USER s03_app FOR LOGIN s03_app;
CREATE ROLE rol_app;
ALTER ROLE rol_app ADD MEMBER s03_app;
PRINT 'OK 00: base, dueño y usuario creados';
GO
