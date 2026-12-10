/* =====================================================================
   PROYECTO FINAL · CENTRO MÉDICO LINDAVISTA · EQUIPO 4 · 3CV3
   04_usuario_app.sql · Usuario con el que se conecta la aplicación
   Ejecutar como administrador (sa o tu usuario de Windows) en SSMS.
   Requisito: SQL Server en modo de autenticación mixta
              (SSMS → clic derecho al servidor → Propiedades → Seguridad →
               "Modo de autenticación de SQL Server y Windows" → reiniciar el servicio).
   Mínimo privilegio: la aplicación solo puede LEER (vistas y tablas) y EJECUTAR
   procedimientos y funciones. No puede hacer INSERT, UPDATE ni DELETE directo:
   toda escritura pasa por los procedimientos almacenados con sus validaciones.
   ===================================================================== */
USE master;
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'app_centromedico')
    CREATE LOGIN app_centromedico
        WITH PASSWORD = N'CentroMedico#2026',
             DEFAULT_DATABASE = CentroMedicoLindavista,
             CHECK_POLICY = ON;
GO
USE CentroMedicoLindavista;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'app_centromedico')
    CREATE USER app_centromedico FOR LOGIN app_centromedico;
GO
GRANT SELECT  ON SCHEMA::dbo TO app_centromedico;
GRANT EXECUTE ON SCHEMA::dbo TO app_centromedico;
GO
PRINT N'04_usuario_app.sql terminado: usuario app_centromedico listo.';
GO



USE master;
GO

SELECT name, is_disabled
FROM sys.sql_logins
WHERE name = 'app_centromedico';


USE master;
GO

ALTER LOGIN app_centromedico ENABLE;
GO

ALTER LOGIN app_centromedico
WITH PASSWORD = 'CentroMedico#2026';
GO