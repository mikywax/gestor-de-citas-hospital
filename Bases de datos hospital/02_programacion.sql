/* =====================================================================
   PROYECTO FINAL · CENTRO MÉDICO LINDAVISTA · EQUIPO 4 · 3CV3
   02_programacion.sql · Funciones, vistas, triggers y procedimientos
   Requiere: 01_estructura.sql
   Convenciones:
     · Estatus 1 Agendada pendiente de pago · 2 Pagada pendiente por atender
       3 Cancelada falta de pago · 4 Cancelada paciente · 5 Cancelada doctor
       6 Atendida · 7 No acudió
     · Toda cita dura 30 min y empieza en minuto :00 o :30 (RN-09), por eso
       dos citas se traslapan solo si empiezan a la misma hora.
     · Los errores de negocio usan THROW 50000–50099 con mensajes en español
       que la aplicación muestra tal cual al usuario.
   ===================================================================== */
USE CentroMedicoLindavista;
GO

/* =====================================================================
   FUNCIONES (4)
   ===================================================================== */

-- F1 · fn_Edad: edad cumplida en años a partir de la fecha de nacimiento (RN-41)
CREATE OR ALTER FUNCTION dbo.fn_Edad (@fecha_nacimiento DATE)
RETURNS INT
AS
BEGIN
    DECLARE @hoy DATE = CAST(SYSDATETIME() AS DATE);
    RETURN DATEDIFF(YEAR, @fecha_nacimiento, @hoy)
         - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, @fecha_nacimiento, @hoy), @fecha_nacimiento) > @hoy
                THEN 1 ELSE 0 END;
END
GO

-- F2 · fn_PorcentajeDevolucion: tramo de la política de cancelación (RN-20 a RN-23)
--      Se mide en segundos para que 47 h 59 min dé 50 % y 48 h 00 min dé 100 %.
CREATE OR ALTER FUNCTION dbo.fn_PorcentajeDevolucion
    (@fecha_cita DATE, @hora_cita TIME(0), @momento_cancelacion DATETIME2(0), @cancela_doctor BIT)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @inicio DATETIME2(0) =
        DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), @hora_cita), CAST(@fecha_cita AS DATETIME2(0)));
    DECLARE @segundos BIGINT = DATEDIFF_BIG(SECOND, @momento_cancelacion, @inicio);
    RETURN CASE
             WHEN @cancela_doctor = 1      THEN 100   -- RN-23
             WHEN @segundos >= 48 * 3600   THEN 100   -- RN-20
             WHEN @segundos >= 24 * 3600   THEN 50    -- RN-21
             ELSE 0                                   -- RN-22
           END;
END
GO

-- F3 · fn_UbicacionConsultorio: texto de ubicación para el comprobante (RN-12)
CREATE OR ALTER FUNCTION dbo.fn_UbicacionConsultorio (@id_consultorio INT)
RETURNS NVARCHAR(250)
AS
BEGIN
    DECLARE @texto NVARCHAR(250);
    SELECT @texto = CONCAT(N'Consultorio ', c.numero, N' · Piso ', p.numero,
                           N' · Edificio ', e.nombre, N' · Sucursal ', s.nombre)
    FROM dbo.CONSULTORIO c
    JOIN dbo.PISO p      ON p.id_piso = c.id_piso
    JOIN dbo.EDIFICIO e  ON e.id_edificio = p.id_edificio
    JOIN dbo.SUCURSAL s  ON s.id_sucursal = e.id_sucursal
    WHERE c.id_consultorio = @id_consultorio;
    RETURN @texto;
END
GO

-- F4 · fn_HorariosDisponibles (función de tabla en línea)
--      Bloques de 30 min libres de un doctor en una fecha para un paciente:
--      dentro de la jornada (RN-04), de lunes a viernes, entre 48 h y 3 meses (RN-01),
--      sin cita pendiente del doctor (RN-03), del consultorio (RN-09) ni del paciente (RN-06).
CREATE OR ALTER FUNCTION dbo.fn_HorariosDisponibles (@id_doctor INT, @fecha DATE, @id_paciente INT)
RETURNS TABLE
AS
RETURN
WITH numeros AS (               -- 0..47 (48 bloques de 30 min = 24 h)
    SELECT TOP (48) CAST(ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS INT) AS k
    FROM (VALUES (0),(0),(0),(0),(0),(0),(0),(0)) AS a(x)
    CROSS JOIN (VALUES (0),(0),(0),(0),(0),(0)) AS b(x)
),
bloques AS (
    SELECT d.id_empleado, d.id_consultorio,
           DATEADD(MINUTE, 30 * n.k, d.hora_entrada) AS hora,
           DATEADD(MINUTE, DATEDIFF(MINUTE, CAST('00:00:00' AS TIME(0)), d.hora_entrada) + 30 * n.k,
                   CAST(@fecha AS DATETIME2(0))) AS inicio
    FROM dbo.DOCTOR d
    JOIN dbo.EMPLEADO e      ON e.id_empleado = d.id_empleado
    JOIN dbo.ESPECIALIDAD es ON es.id_especialidad = d.id_especialidad
    JOIN dbo.CONSULTORIO co  ON co.id_consultorio = d.id_consultorio
    CROSS JOIN numeros n
    WHERE d.id_empleado = @id_doctor
      AND e.activo = 1 AND es.activa = 1 AND co.activo = 1
      AND 30 * n.k + 30 <= DATEDIFF(MINUTE, d.hora_entrada, d.hora_salida)
      AND DATEDIFF(DAY, CAST('19000101' AS DATE), @fecha) % 7 < 5      -- 1900-01-01 fue lunes: 0..4 = lunes..viernes
)
SELECT b.hora, b.inicio
FROM bloques b
WHERE b.inicio >= DATEADD(HOUR, 48, SYSDATETIME())
  AND b.inicio <= DATEADD(MONTH, 3, SYSDATETIME())
  AND NOT EXISTS (SELECT 1 FROM dbo.CITA c
                  WHERE c.id_doctor = b.id_empleado AND c.fecha_cita = @fecha AND c.hora_cita = b.hora
                    AND c.id_estatus IN (1, 2))
  AND NOT EXISTS (SELECT 1 FROM dbo.CITA c
                  WHERE c.id_consultorio = b.id_consultorio AND c.fecha_cita = @fecha AND c.hora_cita = b.hora
                    AND c.id_estatus IN (1, 2))
  AND NOT EXISTS (SELECT 1 FROM dbo.CITA c
                  WHERE c.id_paciente = @id_paciente AND c.fecha_cita = @fecha AND c.hora_cita = b.hora
                    AND c.id_estatus IN (1, 2));
GO

/* =====================================================================
   VISTAS (4)
   ===================================================================== */

-- V1 · vw_DetalleCita: todos los datos de una cita (comprobante e historial del paciente)
CREATE OR ALTER VIEW dbo.vw_DetalleCita
AS
SELECT c.folio_cita,
       c.id_paciente,
       CONCAT(p.nombre, N' ', p.apellido_paterno, ISNULL(N' ' + p.apellido_materno, N'')) AS paciente,
       c.fecha_cita,
       c.hora_cita,
       DATEADD(MINUTE, 30, c.hora_cita)                       AS hora_fin,
       c.id_doctor,
       CONCAT(e.nombre, N' ', e.apellido_paterno, ISNULL(N' ' + e.apellido_materno, N'')) AS doctor,
       es.id_especialidad,
       es.nombre                                              AS especialidad,
       c.id_consultorio,
       co.numero                                              AS consultorio,
       pi.numero                                              AS piso,
       ed.nombre                                              AS edificio,
       s.nombre                                               AS sucursal,
       dbo.fn_UbicacionConsultorio(c.id_consultorio)          AS ubicacion,
       c.costo,
       c.linea_pago,
       c.fecha_registro,
       DATEADD(HOUR, 8, c.fecha_registro)                     AS limite_pago,
       c.id_estatus,
       st.nombre                                              AS estatus,
       c.solicita_cancelacion,
       c.fecha_cancelacion,
       pg.fecha_pago,
       pg.porcentaje_devuelto,
       ISNULL(pg.monto_devuelto, 0)                           AS monto_devuelto
FROM dbo.CITA c
JOIN dbo.PACIENTE p      ON p.id_paciente = c.id_paciente
JOIN dbo.DOCTOR d        ON d.id_empleado = c.id_doctor
JOIN dbo.EMPLEADO e      ON e.id_empleado = d.id_empleado
JOIN dbo.ESPECIALIDAD es ON es.id_especialidad = d.id_especialidad
JOIN dbo.CONSULTORIO co  ON co.id_consultorio = c.id_consultorio
JOIN dbo.PISO pi         ON pi.id_piso = co.id_piso
JOIN dbo.EDIFICIO ed     ON ed.id_edificio = pi.id_edificio
JOIN dbo.SUCURSAL s      ON s.id_sucursal = ed.id_sucursal
JOIN dbo.ESTATUS_CITA st ON st.id_estatus = c.id_estatus
LEFT JOIN dbo.PAGO pg    ON pg.folio_cita = c.folio_cita;
GO

-- V2 · vw_DoctoresActivos: doctores que se pueden ofertar al agendar (RN-10)
CREATE OR ALTER VIEW dbo.vw_DoctoresActivos
AS
SELECT d.id_empleado                                          AS id_doctor,
       CONCAT(e.nombre, N' ', e.apellido_paterno, ISNULL(N' ' + e.apellido_materno, N'')) AS doctor,
       d.cedula_profesional,
       es.id_especialidad,
       es.nombre                                              AS especialidad,
       es.costo,
       d.hora_entrada,
       d.hora_salida,
       d.id_consultorio,
       co.numero                                              AS consultorio,
       s.id_sucursal,
       s.nombre                                               AS sucursal
FROM dbo.DOCTOR d
JOIN dbo.EMPLEADO e      ON e.id_empleado = d.id_empleado
JOIN dbo.ESPECIALIDAD es ON es.id_especialidad = d.id_especialidad
JOIN dbo.CONSULTORIO co  ON co.id_consultorio = d.id_consultorio
JOIN dbo.PISO pi         ON pi.id_piso = co.id_piso
JOIN dbo.EDIFICIO ed     ON ed.id_edificio = pi.id_edificio
JOIN dbo.SUCURSAL s      ON s.id_sucursal = ed.id_sucursal
WHERE e.activo = 1 AND es.activa = 1 AND co.activo = 1 AND s.activa = 1;
GO

-- V3 · vw_RecetaCompleta: receta con los datos que pide la especificación (RN-41, RN-42)
--      Una fila por medicamento recetado.
CREATE OR ALTER VIEW dbo.vw_RecetaCompleta
AS
SELECT r.folio_receta,
       r.fecha_emision,
       r.folio_cita,
       CONCAT(e.nombre, N' ', e.apellido_paterno, ISNULL(N' ' + e.apellido_materno, N'')) AS doctor,
       d.cedula_profesional,
       c.id_paciente,
       CONCAT(p.nombre, N' ', p.apellido_paterno, ISNULL(N' ' + p.apellido_materno, N'')) AS paciente,
       dbo.fn_Edad(p.fecha_nacimiento)                        AS edad,
       r.diagnostico,
       r.tratamiento,
       r.observaciones,
       rd.numero_linea,
       CONCAT(m.nombre, N' ', m.presentacion)                 AS medicamento,
       rd.dosis,
       rd.frecuencia,
       rd.duracion,
       rd.cantidad
FROM dbo.RECETA r
JOIN dbo.CITA c                 ON c.folio_cita = r.folio_cita
JOIN dbo.PACIENTE p             ON p.id_paciente = c.id_paciente
JOIN dbo.DOCTOR d               ON d.id_empleado = c.id_doctor
JOIN dbo.EMPLEADO e             ON e.id_empleado = d.id_empleado
LEFT JOIN dbo.RECETA_DETALLE rd ON rd.folio_receta = r.folio_receta
LEFT JOIN dbo.MEDICAMENTO m     ON m.id_medicamento = rd.id_medicamento;
GO

-- V4 · vw_InventarioSucursal: existencias por sucursal con alerta de bajo stock (RN-44, RF42)
CREATE OR ALTER VIEW dbo.vw_InventarioSucursal
AS
SELECT s.id_sucursal,
       s.nombre                                               AS sucursal,
       m.id_medicamento,
       m.nombre                                               AS medicamento,
       m.presentacion,
       m.requiere_receta,
       m.precio,
       i.stock,
       i.stock_minimo,
       CASE WHEN i.stock = 0               THEN N'Agotado'
            WHEN i.stock <= i.stock_minimo THEN N'Bajo stock'
            ELSE N'Suficiente' END                            AS alerta
FROM dbo.INVENTARIO i
JOIN dbo.SUCURSAL s    ON s.id_sucursal = i.id_sucursal
JOIN dbo.MEDICAMENTO m ON m.id_medicamento = i.id_medicamento
WHERE m.activo = 1;
GO

/* =====================================================================
   TRIGGERS
   ===================================================================== */

-- T1 · trg_CITA_Estatus: valida las transiciones permitidas (RN-17) y escribe la
--      bitácora de estatus en cada alta o cambio de estatus (RN-19, RN-54).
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
          AND NOT (   (d.id_estatus = 1 AND i.id_estatus IN (2, 3, 4))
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
                WHEN 5 THEN 'Doctor 100%'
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

-- T2 y T3 · Las bitácoras solo admiten consulta e inserción (RN-56)
CREATE OR ALTER TRIGGER dbo.trg_BITACORA_ESTATUS_SoloInsercion
ON dbo.BITACORA_ESTATUS_CITA
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    THROW 50090, N'Las bitácoras solo admiten consulta e inserción.', 1;
END
GO

CREATE OR ALTER TRIGGER dbo.trg_BITACORA_HISTORIAL_SoloInsercion
ON dbo.BITACORA_HISTORIAL_CITA
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    THROW 50090, N'Las bitácoras solo admiten consulta e inserción.', 1;
END
GO

-- Además del trigger, se niega el permiso a todos los usuarios de la base.
DENY UPDATE, DELETE ON dbo.BITACORA_ESTATUS_CITA   TO PUBLIC;
DENY UPDATE, DELETE ON dbo.BITACORA_HISTORIAL_CITA TO PUBLIC;
GO

/* =====================================================================
   PROCEDIMIENTOS ALMACENADOS
   ===================================================================== */

-- P1 · sp_ExpirarCitas: cancela por falta de pago las citas con más de 8 h sin pagar (RN-15)
--      SQL Server Express no tiene SQL Agent, así que se ejecuta al iniciar sesión,
--      al consultar horarios y antes de agendar, pagar o cancelar.
CREATE OR ALTER PROCEDURE dbo.sp_ExpirarCitas
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.CITA
       SET id_estatus = 3,
           fecha_cancelacion = SYSDATETIME()
     WHERE id_estatus = 1
       AND DATEADD(HOUR, 8, fecha_registro) <= SYSDATETIME();
END
GO

-- P2 · sp_RegistrarMovimiento: escribe la bitácora de historial de citas (RN-55)
CREATE OR ALTER PROCEDURE dbo.sp_RegistrarMovimiento
    @folio_cita   INT,
    @usuario      VARCHAR(100),
    @perfil       VARCHAR(15),
    @maquina_ip   VARCHAR(45) = NULL,
    @movimiento   VARCHAR(20),
    @folio_receta INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.BITACORA_HISTORIAL_CITA
        (usuario, perfil, maquina_ip, movimiento, folio_cita, fecha_cita, hora_cita,
         id_paciente, folio_receta, id_doctor, estatus_consulta, especialidad, consultorio)
    SELECT @usuario, @perfil, @maquina_ip, @movimiento, c.folio_cita, c.fecha_cita, c.hora_cita,
           c.id_paciente, @folio_receta, c.id_doctor, st.nombre, es.nombre, co.numero
    FROM dbo.CITA c
    JOIN dbo.ESTATUS_CITA st ON st.id_estatus = c.id_estatus
    JOIN dbo.DOCTOR d        ON d.id_empleado = c.id_doctor
    JOIN dbo.ESPECIALIDAD es ON es.id_especialidad = d.id_especialidad
    JOIN dbo.CONSULTORIO co  ON co.id_consultorio = c.id_consultorio
    WHERE c.folio_cita = @folio_cita;
END
GO

-- P3 · sp_RegistrarPaciente: autoalta del paciente (RN-29, RF02)
--      Crea la cuenta, el paciente y su historial médico vacío en una sola transacción.
CREATE OR ALTER PROCEDURE dbo.sp_RegistrarPaciente
    @correo                      VARCHAR(100),
    @contrasena                  NVARCHAR(100),
    @nombre                      NVARCHAR(60),
    @apellido_paterno            NVARCHAR(50),
    @apellido_materno            NVARCHAR(50) = NULL,
    @fecha_nacimiento            DATE,
    @sexo                        CHAR(1),
    @curp                        CHAR(18),
    @telefono                    VARCHAR(10),
    @contacto_emergencia_nombre  NVARCHAR(100),
    @contacto_emergencia_tel     VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @correo = LOWER(LTRIM(RTRIM(@correo)));
    SET @curp = UPPER(LTRIM(RTRIM(@curp)));
    IF @apellido_materno = N'' SET @apellido_materno = NULL;

    IF @correo NOT LIKE '%_@_%._%'
        THROW 50030, N'El correo no tiene un formato válido.', 1;
    IF LEN(@contrasena) < 8
       OR @contrasena COLLATE Latin1_General_BIN NOT LIKE N'%[A-Z]%'
       OR @contrasena COLLATE Latin1_General_BIN NOT LIKE N'%[a-z]%'
       OR @contrasena NOT LIKE N'%[0-9]%'
        THROW 50031, N'La contraseña debe tener al menos 8 caracteres, con mayúscula, minúscula y número.', 1;
    IF LEN(@curp) <> 18
        THROW 50032, N'La CURP debe tener 18 caracteres.', 1;
    IF LEN(@telefono) <> 10 OR @telefono LIKE '%[^0-9]%'
       OR LEN(@contacto_emergencia_tel) <> 10 OR @contacto_emergencia_tel LIKE '%[^0-9]%'
        THROW 50033, N'Los teléfonos deben tener 10 dígitos.', 1;
    IF @fecha_nacimiento > CAST(SYSDATETIME() AS DATE)
        THROW 50034, N'La fecha de nacimiento no puede ser futura.', 1;
    IF @sexo NOT IN ('F', 'M')
        THROW 50035, N'Selecciona el sexo.', 1;
    IF EXISTS (SELECT 1 FROM dbo.USUARIO WHERE correo = @correo)
        THROW 50036, N'Ese correo ya está registrado.', 1;
    IF EXISTS (SELECT 1 FROM dbo.PACIENTE WHERE curp = @curp)
        THROW 50037, N'Ya existe un paciente registrado con esa CURP.', 1;

    DECLARE @sal VARBINARY(16) = CRYPT_GEN_RANDOM(16);
    DECLARE @id_usuario INT, @id_paciente INT;

    BEGIN TRY
        BEGIN TRANSACTION;
            INSERT INTO dbo.USUARIO (correo, contrasena_hash, sal, rol)
            VALUES (@correo, HASHBYTES('SHA2_256', @sal + CAST(@contrasena AS VARBINARY(200))), @sal, 'PACIENTE');
            SET @id_usuario = SCOPE_IDENTITY();

            INSERT INTO dbo.PACIENTE (id_usuario, nombre, apellido_paterno, apellido_materno, fecha_nacimiento,
                                      sexo, curp, telefono, contacto_emergencia_nombre, contacto_emergencia_tel)
            VALUES (@id_usuario, @nombre, @apellido_paterno, @apellido_materno, @fecha_nacimiento,
                    @sexo, @curp, @telefono, @contacto_emergencia_nombre, @contacto_emergencia_tel);
            SET @id_paciente = SCOPE_IDENTITY();

            INSERT INTO dbo.HISTORIAL_MEDICO (id_paciente) VALUES (@id_paciente);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH

    SELECT @id_paciente AS id_paciente;
END
GO

-- P4 · sp_Login: valida correo y contraseña (RN-28). Si no coincide no devuelve filas
--      y la aplicación muestra un mensaje genérico (no revela si el correo existe).
CREATE OR ALTER PROCEDURE dbo.sp_Login
    @correo      VARCHAR(100),
    @contrasena  NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_ExpirarCitas;

    SELECT u.id_usuario,
           u.correo,
           u.rol,
           p.id_paciente,
           e.id_empleado,
           CASE WHEN p.id_paciente IS NOT NULL THEN CONCAT(p.nombre, N' ', p.apellido_paterno)
                ELSE CONCAT(e.nombre, N' ', e.apellido_paterno) END AS nombre
    FROM dbo.USUARIO u
    LEFT JOIN dbo.PACIENTE p ON p.id_usuario = u.id_usuario
    LEFT JOIN dbo.EMPLEADO e ON e.id_usuario = u.id_usuario
    WHERE u.correo = LOWER(LTRIM(RTRIM(@correo)))
      AND u.activo = 1
      AND u.contrasena_hash = HASHBYTES('SHA2_256', u.sal + CAST(@contrasena AS VARBINARY(200)));
END
GO

-- P5 · sp_FechasDisponibles: fechas con al menos un horario libre en la ventana de 48 h a 3 meses (RF15)
CREATE OR ALTER PROCEDURE dbo.sp_FechasDisponibles
    @id_doctor    INT,
    @id_paciente  INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_ExpirarCitas;

    WITH dias AS (                  -- hoy + 0..99 días (3 meses caben en 93 días)
        SELECT DATEADD(DAY, a.x * 10 + b.x, CAST(SYSDATETIME() AS DATE)) AS fecha
        FROM (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS a(x)
        CROSS JOIN (VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9)) AS b(x)
    )
    SELECT d.fecha, COUNT(*) AS horarios_libres
    FROM dias d
    CROSS APPLY dbo.fn_HorariosDisponibles(@id_doctor, d.fecha, @id_paciente) h
    GROUP BY d.fecha
    ORDER BY d.fecha;
END
GO

-- P6 · sp_AgendarCita: inserta la cita aplicando TODAS las validaciones (RN-01 a RN-12)
CREATE OR ALTER PROCEDURE dbo.sp_AgendarCita
    @id_paciente  INT,
    @id_doctor    INT,
    @fecha        DATE,
    @hora         TIME(0),
    @usuario      VARCHAR(100),
    @perfil       VARCHAR(15) = 'PACIENTE',
    @maquina_ip   VARCHAR(45) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    EXEC dbo.sp_ExpirarCitas;

    DECLARE @ahora DATETIME2(0) = SYSDATETIME();
    DECLARE @inicio DATETIME2(0);
    DECLARE @entrada TIME(0), @salida TIME(0), @id_consultorio INT, @costo DECIMAL(10,2);
    DECLARE @folio INT, @linea VARCHAR(30);

    -- Datos completos
    IF @fecha IS NULL OR @hora IS NULL
        THROW 50001, N'Debes elegir una fecha y un horario.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.PACIENTE p JOIN dbo.USUARIO u ON u.id_usuario = p.id_usuario
                   WHERE p.id_paciente = @id_paciente AND u.activo = 1)
        THROW 50002, N'El paciente no existe o su cuenta está desactivada.', 1;

    -- RN-10: solo doctores y especialidades activos
    SELECT @entrada = d.hora_entrada, @salida = d.hora_salida,
           @id_consultorio = d.id_consultorio, @costo = es.costo
    FROM dbo.DOCTOR d
    JOIN dbo.EMPLEADO e      ON e.id_empleado = d.id_empleado
    JOIN dbo.ESPECIALIDAD es ON es.id_especialidad = d.id_especialidad
    JOIN dbo.CONSULTORIO co  ON co.id_consultorio = d.id_consultorio
    WHERE d.id_empleado = @id_doctor AND e.activo = 1 AND es.activa = 1 AND co.activo = 1;
    IF @id_consultorio IS NULL
        THROW 50003, N'El doctor o la especialidad no están disponibles.', 1;

    SET @inicio = DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), @hora), CAST(@fecha AS DATETIME2(0)));

    -- RN-02: no fechas pasadas
    IF @inicio < @ahora
        THROW 50004, N'No puedes agendar una cita en una fecha u hora pasada.', 1;
    -- RN-01: mínimo 48 h y máximo 3 meses de anticipación
    IF @inicio < DATEADD(HOUR, 48, @ahora)
        THROW 50005, N'La cita debe agendarse con al menos 48 horas de anticipación.', 1;
    IF @inicio > DATEADD(MONTH, 3, @ahora)
        THROW 50006, N'La cita no puede agendarse con más de 3 meses de anticipación.', 1;
    -- RN-04: dentro de la jornada (lunes a viernes, entre entrada y salida) y en bloques de 30 min
    IF DATEDIFF(DAY, CAST('19000101' AS DATE), @fecha) % 7 >= 5
        THROW 50007, N'El doctor no atiende en fin de semana.', 1;
    IF DATEDIFF(MINUTE, @entrada, @hora) < 0 OR DATEDIFF(MINUTE, @hora, @salida) < 30
        THROW 50008, N'El horario está fuera de la jornada del doctor.', 1;
    IF DATEDIFF(MINUTE, @entrada, @hora) % 30 <> 0
        THROW 50009, N'El horario no corresponde a un bloque de 30 minutos.', 1;

    SET @linea = CONCAT('LP', FORMAT(@ahora, 'yyMMdd'),
                        UPPER(LEFT(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''), 10)));

    BEGIN TRY
        BEGIN TRANSACTION;
            -- UPDLOCK + HOLDLOCK bloquea el rango leído hasta el COMMIT: dos solicitudes
            -- simultáneas del mismo horario no pueden pasar las dos (RF20).
            -- RN-05: una sola cita pendiente con el mismo doctor
            IF EXISTS (SELECT 1 FROM dbo.CITA WITH (UPDLOCK, HOLDLOCK)
                       WHERE id_paciente = @id_paciente AND id_doctor = @id_doctor AND id_estatus IN (1, 2))
                THROW 50010, N'Ya tienes una cita pendiente con este doctor.', 1;
            -- RN-03: doctor ocupado
            IF EXISTS (SELECT 1 FROM dbo.CITA WITH (UPDLOCK, HOLDLOCK)
                       WHERE id_doctor = @id_doctor AND fecha_cita = @fecha AND hora_cita = @hora AND id_estatus IN (1, 2))
                THROW 50011, N'El doctor ya tiene una cita en ese horario.', 1;
            -- RN-09: consultorio ocupado
            IF EXISTS (SELECT 1 FROM dbo.CITA WITH (UPDLOCK, HOLDLOCK)
                       WHERE id_consultorio = @id_consultorio AND fecha_cita = @fecha AND hora_cita = @hora AND id_estatus IN (1, 2))
                THROW 50012, N'El consultorio está ocupado en ese horario.', 1;
            -- RN-06: el paciente ya tiene otra cita a esa hora
            IF EXISTS (SELECT 1 FROM dbo.CITA WITH (UPDLOCK, HOLDLOCK)
                       WHERE id_paciente = @id_paciente AND fecha_cita = @fecha AND hora_cita = @hora AND id_estatus IN (1, 2))
                THROW 50013, N'Ya tienes otra cita a esa misma hora.', 1;

            -- RN-11: el costo se toma de la especialidad y se guarda en la cita
            INSERT INTO dbo.CITA (id_paciente, id_doctor, id_consultorio, fecha_cita, hora_cita,
                                  id_estatus, costo, linea_pago, fecha_registro)
            VALUES (@id_paciente, @id_doctor, @id_consultorio, @fecha, @hora,
                    1, @costo, @linea, @ahora);
            SET @folio = SCOPE_IDENTITY();

            EXEC dbo.sp_RegistrarMovimiento @folio_cita = @folio, @usuario = @usuario, @perfil = @perfil,
                                            @maquina_ip = @maquina_ip, @movimiento = 'AGENDAR';
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        -- Última defensa: los índices únicos filtrados (2601/2627) si otra sesión ganó el horario
        IF ERROR_NUMBER() IN (2601, 2627)
            THROW 50014, N'Ese horario acaba de ser ocupado. Elige otro.', 1;
        THROW;
    END CATCH

    SELECT @folio AS folio_cita;
END
GO

-- P7 · sp_PagarCita: pago simulado con el botón Pagado (RN-13 a RN-15)
CREATE OR ALTER PROCEDURE dbo.sp_PagarCita
    @folio_cita   INT,
    @id_paciente  INT = NULL,          -- si lo manda el paciente, se verifica que la cita sea suya
    @usuario      VARCHAR(100),
    @perfil       VARCHAR(15) = 'PACIENTE',
    @maquina_ip   VARCHAR(45) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    EXEC dbo.sp_ExpirarCitas;

    DECLARE @estatus TINYINT, @costo DECIMAL(10,2), @registro DATETIME2(0), @dueno INT;

    BEGIN TRY
        BEGIN TRANSACTION;
            SELECT @estatus = id_estatus, @costo = costo, @registro = fecha_registro, @dueno = id_paciente
            FROM dbo.CITA WITH (UPDLOCK, HOLDLOCK)
            WHERE folio_cita = @folio_cita;

            IF @estatus IS NULL OR (@id_paciente IS NOT NULL AND @dueno <> @id_paciente)
                THROW 50040, N'La cita no existe.', 1;
            IF @estatus = 2 OR EXISTS (SELECT 1 FROM dbo.PAGO WHERE folio_cita = @folio_cita)
                THROW 50041, N'Esta cita ya está pagada.', 1;
            IF @estatus = 3 OR DATEADD(HOUR, 8, @registro) <= SYSDATETIME()
                THROW 50042, N'La línea de pago venció: la cita se canceló por falta de pago. Agenda una nueva.', 1;
            IF @estatus <> 1
                THROW 50043, N'Solo se pueden pagar citas pendientes de pago.', 1;

            INSERT INTO dbo.PAGO (folio_cita, monto) VALUES (@folio_cita, @costo);
            UPDATE dbo.CITA SET id_estatus = 2 WHERE folio_cita = @folio_cita;

            EXEC dbo.sp_RegistrarMovimiento @folio_cita = @folio_cita, @usuario = @usuario, @perfil = @perfil,
                                            @maquina_ip = @maquina_ip, @movimiento = 'PAGAR';
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

-- P8 · sp_VistaPreviaCancelacion: cuánto se devolvería si el paciente cancela ahora (RF26)
CREATE OR ALTER PROCEDURE dbo.sp_VistaPreviaCancelacion
    @folio_cita   INT,
    @id_paciente  INT
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.sp_ExpirarCitas;

    SELECT c.folio_cita,
           c.id_estatus,
           st.nombre AS estatus,
           CASE WHEN pg.id_pago IS NULL THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END AS pagada,
           CASE WHEN pg.id_pago IS NULL THEN CAST(0 AS DECIMAL(5,2))
                ELSE dbo.fn_PorcentajeDevolucion(c.fecha_cita, c.hora_cita, SYSDATETIME(), 0) END AS porcentaje,
           CASE WHEN pg.id_pago IS NULL THEN CAST(0 AS DECIMAL(10,2))
                ELSE CAST(ROUND(pg.monto * dbo.fn_PorcentajeDevolucion(c.fecha_cita, c.hora_cita, SYSDATETIME(), 0) / 100, 2)
                          AS DECIMAL(10,2)) END AS monto_devolver
    FROM dbo.CITA c
    JOIN dbo.ESTATUS_CITA st ON st.id_estatus = c.id_estatus
    LEFT JOIN dbo.PAGO pg    ON pg.folio_cita = c.folio_cita
    WHERE c.folio_cita = @folio_cita AND c.id_paciente = @id_paciente;
END
GO

-- P9 · sp_CancelarCitaPaciente: cancelación del paciente con política de devolución (RN-20 a RN-24, RN-27)
CREATE OR ALTER PROCEDURE dbo.sp_CancelarCitaPaciente
    @folio_cita   INT,
    @id_paciente  INT,
    @usuario      VARCHAR(100),
    @perfil       VARCHAR(15) = 'PACIENTE',
    @maquina_ip   VARCHAR(45) = NULL,
    @motivo       NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    EXEC dbo.sp_ExpirarCitas;

    DECLARE @ahora DATETIME2(0) = SYSDATETIME();
    DECLARE @estatus TINYINT, @fecha DATE, @hora TIME(0), @inicio DATETIME2(0);
    DECLARE @porcentaje DECIMAL(5,2) = 0, @monto_devuelto DECIMAL(10,2) = 0;

    BEGIN TRY
        BEGIN TRANSACTION;
            SELECT @estatus = id_estatus, @fecha = fecha_cita, @hora = hora_cita
            FROM dbo.CITA WITH (UPDLOCK, HOLDLOCK)
            WHERE folio_cita = @folio_cita AND id_paciente = @id_paciente;

            IF @estatus IS NULL
                THROW 50040, N'La cita no existe.', 1;
            IF @estatus NOT IN (1, 2)
                THROW 50050, N'Solo se pueden cancelar citas pendientes.', 1;

            SET @inicio = DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), @hora), CAST(@fecha AS DATETIME2(0)));
            IF @inicio <= @ahora
                THROW 50051, N'La cita ya pasó; no se puede cancelar.', 1;

            IF @estatus = 2   -- pagada: se aplica la política (RN-20 a RN-22)
            BEGIN
                SET @porcentaje = dbo.fn_PorcentajeDevolucion(@fecha, @hora, @ahora, 0);
                UPDATE dbo.PAGO
                   SET porcentaje_devuelto = @porcentaje,
                       monto_devuelto = CAST(ROUND(monto * @porcentaje / 100, 2) AS DECIMAL(10,2)),
                       fecha_devolucion = @ahora
                 WHERE folio_cita = @folio_cita;
                SELECT @monto_devuelto = monto_devuelto FROM dbo.PAGO WHERE folio_cita = @folio_cita;
            END
            -- si no estaba pagada no hay devolución y se libera el horario (RN-24)

            UPDATE dbo.CITA
               SET id_estatus = 4, fecha_cancelacion = @ahora, motivo_cancelacion = @motivo
             WHERE folio_cita = @folio_cita;

            EXEC dbo.sp_RegistrarMovimiento @folio_cita = @folio_cita, @usuario = @usuario, @perfil = @perfil,
                                            @maquina_ip = @maquina_ip, @movimiento = 'CANCELAR';
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH

    SELECT @porcentaje AS porcentaje, @monto_devuelto AS monto_devuelto;
END
GO

PRINT N'02_programacion.sql terminado: 4 funciones, 4 vistas, 3 triggers y 9 procedimientos.';
GO
