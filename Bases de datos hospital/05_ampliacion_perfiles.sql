USE CentroMedicoLindavista;
GO
CREATE OR ALTER PROCEDURE dbo.sp_AltaPersonal
 @actor INT, @rol VARCHAR(15), @correo VARCHAR(100), @contrasena NVARCHAR(100), @numero VARCHAR(10), @nombre NVARCHAR(60), @apellido NVARCHAR(50), @materno NVARCHAR(50), @curp CHAR(18), @telefono VARCHAR(10), @sucursal INT, @cedula VARCHAR(10)=NULL, @especialidad INT=NULL, @consultorio INT=NULL, @entrada TIME(0)=NULL, @salida TIME(0)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRAN;
 IF NOT EXISTS(SELECT 1 FROM dbo.EMPLEADO e JOIN dbo.USUARIO u ON u.id_usuario=e.id_usuario WHERE e.id_empleado=@actor AND e.activo=1 AND u.activo=1 AND u.rol IN ('ADMIN','RECEPCIONISTA')) OR @rol NOT IN ('DOCTOR','RECEPCIONISTA') THROW 50060,N'Operación no autorizada.',1;
 IF LEN(@contrasena)<8 OR @contrasena COLLATE Latin1_General_BIN NOT LIKE '%[A-Z]%' OR @contrasena COLLATE Latin1_General_BIN NOT LIKE '%[a-z]%' OR @contrasena NOT LIKE '%[0-9]%' THROW 50061,N'Contraseña: mínimo 8 caracteres, mayúscula, minúscula y número.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.SUCURSAL WHERE id_sucursal=@sucursal AND activa=1) THROW 50062,N'Sucursal inválida.',1;
 IF @rol='DOCTOR' AND (@cedula IS NULL OR @entrada IS NULL OR @salida IS NULL OR @entrada>=@salida OR NOT EXISTS(SELECT 1 FROM dbo.ESPECIALIDAD WHERE id_especialidad=@especialidad AND activa=1) OR NOT EXISTS(SELECT 1 FROM dbo.CONSULTORIO c JOIN dbo.PISO p ON p.id_piso=c.id_piso JOIN dbo.EDIFICIO e ON e.id_edificio=p.id_edificio WHERE c.id_consultorio=@consultorio AND c.activo=1 AND e.id_sucursal=@sucursal)) THROW 50063,N'Datos del doctor o consultorio inválidos.',1;
 IF EXISTS(SELECT 1 FROM dbo.USUARIO WHERE correo=@correo) OR EXISTS(SELECT 1 FROM dbo.EMPLEADO WHERE curp=@curp OR numero_empleado=@numero) THROW 50064,N'Correo, CURP o número de empleado duplicado.',1;
 DECLARE @sal VARBINARY(16)=CRYPT_GEN_RANDOM(16), @u INT,@e INT;
 INSERT dbo.USUARIO(correo,contrasena_hash,sal,rol) VALUES(LOWER(TRIM(@correo)),HASHBYTES('SHA2_256',@sal+CAST(@contrasena AS VARBINARY(200))),@sal,@rol);
 SET @u=SCOPE_IDENTITY();
 INSERT dbo.EMPLEADO(id_usuario,numero_empleado,nombre,apellido_paterno,apellido_materno,curp,telefono,puesto,id_sucursal,id_registrado_por) VALUES(@u,@numero,@nombre,@apellido,NULLIF(@materno,''),UPPER(@curp),@telefono,@rol,@sucursal,@actor);
 SET @e=SCOPE_IDENTITY();
 IF @rol='DOCTOR' INSERT dbo.DOCTOR(id_empleado,cedula_profesional,id_especialidad,id_consultorio,hora_entrada,hora_salida) VALUES(@e,@cedula,@especialidad,@consultorio,@entrada,@salida);
 COMMIT; SELECT @e AS id_empleado;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_EstadoPersonal @actor INT,@empleado INT,@activo BIT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; BEGIN TRAN;
 IF NOT EXISTS(SELECT 1 FROM dbo.EMPLEADO e JOIN dbo.USUARIO u ON u.id_usuario=e.id_usuario WHERE e.id_empleado=@actor AND e.activo=1 AND u.activo=1 AND u.rol='ADMIN') THROW 50060,N'Operación no autorizada.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.EMPLEADO WHERE id_empleado=@empleado AND puesto IN ('DOCTOR','RECEPCIONISTA')) THROW 50065,N'Empleado inválido.',1;
 IF @activo=0 AND EXISTS(SELECT 1 FROM dbo.CITA WITH(UPDLOCK,HOLDLOCK) WHERE id_doctor=@empleado AND id_estatus IN(1,2)) THROW 50066,N'Cancela o atiende las citas pendientes antes de dar de baja al doctor.',1;
 UPDATE dbo.EMPLEADO SET activo=@activo WHERE id_empleado=@empleado;
 UPDATE dbo.USUARIO SET activo=@activo WHERE id_usuario=(SELECT id_usuario FROM dbo.EMPLEADO WHERE id_empleado=@empleado);
 COMMIT;
END
GO
CREATE OR ALTER PROCEDURE dbo.sp_AccionDoctor @actor INT,@folio INT,@accion VARCHAR(10),@ip VARCHAR(45)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON; EXEC dbo.sp_ExpirarCitas; BEGIN TRAN;
 DECLARE @correo VARCHAR(100),@estado INT,@inicio DATETIME2(0),@monto DECIMAL(10,2)=0;
 SELECT @correo=u.correo FROM dbo.EMPLEADO e JOIN dbo.USUARIO u ON u.id_usuario=e.id_usuario WHERE e.id_empleado=@actor AND e.activo=1 AND u.activo=1 AND u.rol='DOCTOR';
 IF @correo IS NULL THROW 50060,N'Operación no autorizada.',1;
 SELECT @estado=id_estatus,@inicio=DATEADD(SECOND,DATEDIFF(SECOND,CAST('00:00:00' AS TIME),hora_cita),CAST(fecha_cita AS DATETIME2(0))) FROM dbo.CITA WITH(UPDLOCK,HOLDLOCK) WHERE folio_cita=@folio AND id_doctor=@actor;
 IF @estado IS NULL OR @estado NOT IN(1,2) THROW 50067,N'Cita no disponible.',1;
 IF @accion='CANCELAR' BEGIN
 IF @inicio<=SYSDATETIME() THROW 50068,N'La cita ya comenzó.',1;
 IF @estado=2 BEGIN
 UPDATE dbo.PAGO SET porcentaje_devuelto=100,monto_devuelto=monto,fecha_devolucion=SYSDATETIME() WHERE folio_cita=@folio;
 SELECT @monto=monto_devuelto FROM dbo.PAGO WHERE folio_cita=@folio;
 END;
 UPDATE dbo.CITA SET id_estatus=5,fecha_cancelacion=SYSDATETIME(),motivo_cancelacion=N'Cancelada por doctor' WHERE folio_cita=@folio;
 END ELSE IF @accion='ATENDER' BEGIN
 IF @estado<>2 OR @inicio>SYSDATETIME() THROW 50069,N'Solo citas pagadas cuya hora ya llegó.',1;
 UPDATE dbo.CITA SET id_estatus=6 WHERE folio_cita=@folio;
 END ELSE THROW 50060,N'Acción inválida.',1;
 EXEC dbo.sp_RegistrarMovimiento @folio_cita=@folio,@usuario=@correo,@perfil='DOCTOR',@maquina_ip=@ip,@movimiento=@accion;
 COMMIT; SELECT @monto AS monto_devuelto;
END
GO
-- Permitir cancelación por doctor también cuando aún no se ha pagado.
CREATE OR ALTER TRIGGER dbo.trg_CITA_Estatus
ON dbo.CITA
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM inserted) RETURN;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN deleted d ON d.folio_cita = i.folio_cita
        WHERE i.id_estatus <> d.id_estatus
          AND NOT (   (d.id_estatus = 1 AND i.id_estatus IN (2, 3, 4, 5))
                   OR (d.id_estatus = 2 AND i.id_estatus IN (4, 5, 6, 7)))
    )
    BEGIN
        ;THROW 50020, N'Cambio de estatus no permitido para esta cita.', 1;
    END

    INSERT INTO dbo.BITACORA_ESTATUS_CITA
        (folio_cita, estatus_cita, fecha_cita, id_especialidad, costo, politica_cancela, monto_devuelto)
    SELECT i.folio_cita,
           st.nombre,
           DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), i.hora_cita), CAST(i.fecha_cita AS DATETIME2(0))),
           dr.id_especialidad,
           i.costo,
           CASE i.id_estatus
                WHEN 3 THEN 'Sin pago (0%)'
                WHEN 4 THEN CASE WHEN pg.id_pago IS NULL THEN 'Sin pago (0%)'
                                 ELSE CONCAT('Paciente ', CAST(ISNULL(pg.porcentaje_devuelto, 0) AS INT), '%') END
                WHEN 5 THEN CASE WHEN pg.id_pago IS NULL THEN 'Sin pago (0%)' ELSE 'Doctor 100%' END
                WHEN 7 THEN 'No acudio (0%)'
                ELSE NULL
           END,
           ISNULL(pg.monto_devuelto, 0)
    FROM inserted i
    LEFT JOIN deleted d      ON d.folio_cita = i.folio_cita
    JOIN dbo.ESTATUS_CITA st ON st.id_estatus = i.id_estatus
    JOIN dbo.DOCTOR dr       ON dr.id_empleado = i.id_doctor
    LEFT JOIN dbo.PAGO pg    ON pg.folio_cita = i.folio_cita
    WHERE d.folio_cita IS NULL OR d.id_estatus <> i.id_estatus;
END
GO
