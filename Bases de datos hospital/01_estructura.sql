/* =====================================================================
   PROYECTO FINAL · CENTRO MÉDICO LINDAVISTA · EQUIPO 4 · 3CV3
   01_estructura.sql  ·  Base de datos, tablas, restricciones e índices
   Motor: Microsoft SQL Server 2022 Express
   Orden de ejecución: 01_estructura.sql → 02_programacion.sql → 03_datos.sql → 04_usuario_app.sql
   ADVERTENCIA: este script BORRA y vuelve a crear la base CentroMedicoLindavista.
   ===================================================================== */
USE master;
GO
IF DB_ID(N'CentroMedicoLindavista') IS NOT NULL
BEGIN
    ALTER DATABASE CentroMedicoLindavista SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE CentroMedicoLindavista;
END
GO
CREATE DATABASE CentroMedicoLindavista;
GO
USE CentroMedicoLindavista;
GO
SET NOCOUNT ON;
GO

/* ---------------------------------------------------------------------
   D1 · USUARIOS (la cuenta va primero porque PACIENTE y EMPLEADO la usan)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.USUARIO (
    id_usuario        INT IDENTITY(1,1) NOT NULL,
    correo            VARCHAR(100)      NOT NULL,
    contrasena_hash   VARBINARY(64)     NOT NULL,
    sal               VARBINARY(16)     NOT NULL,
    rol               VARCHAR(15)       NOT NULL,
    activo            BIT               NOT NULL CONSTRAINT DF_USUARIO_activo DEFAULT (1),
    fecha_alta        DATETIME2(0)      NOT NULL CONSTRAINT DF_USUARIO_fecha_alta DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_USUARIO PRIMARY KEY (id_usuario),
    CONSTRAINT UQ_USUARIO_correo UNIQUE (correo),
    CONSTRAINT CK_USUARIO_correo CHECK (correo LIKE '%_@_%._%'),
    CONSTRAINT CK_USUARIO_rol CHECK (rol IN ('PACIENTE','DOCTOR','RECEPCIONISTA','ADMIN'))
);
GO

/* ---------------------------------------------------------------------
   D2 · ESTRUCTURA DEL HOSPITAL  (Sucursal → Edificio → Piso → Consultorio)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.SUCURSAL (
    id_sucursal    INT IDENTITY(1,1) NOT NULL,
    nombre         NVARCHAR(80)      NOT NULL,
    calle          NVARCHAR(80)      NOT NULL,
    numero         VARCHAR(10)       NOT NULL,
    colonia        NVARCHAR(60)      NOT NULL,
    municipio      NVARCHAR(60)      NOT NULL,
    codigo_postal  CHAR(5)           NOT NULL,
    telefono       VARCHAR(10)       NOT NULL,
    activa         BIT               NOT NULL CONSTRAINT DF_SUCURSAL_activa DEFAULT (1),
    CONSTRAINT PK_SUCURSAL PRIMARY KEY (id_sucursal),
    CONSTRAINT UQ_SUCURSAL_nombre UNIQUE (nombre),
    CONSTRAINT CK_SUCURSAL_cp CHECK (LEN(codigo_postal) = 5 AND codigo_postal NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_SUCURSAL_telefono CHECK (LEN(telefono) = 10 AND telefono NOT LIKE '%[^0-9]%')
);

CREATE TABLE dbo.EDIFICIO (
    id_edificio  INT IDENTITY(1,1) NOT NULL,
    id_sucursal  INT               NOT NULL,
    nombre       NVARCHAR(40)      NOT NULL,
    CONSTRAINT PK_EDIFICIO PRIMARY KEY (id_edificio),
    CONSTRAINT FK_EDIFICIO_SUCURSAL FOREIGN KEY (id_sucursal) REFERENCES dbo.SUCURSAL (id_sucursal) ON DELETE NO ACTION,
    CONSTRAINT UQ_EDIFICIO_sucursal_nombre UNIQUE (id_sucursal, nombre)
);

CREATE TABLE dbo.PISO (
    id_piso      INT IDENTITY(1,1) NOT NULL,
    id_edificio  INT               NOT NULL,
    numero       SMALLINT          NOT NULL,
    CONSTRAINT PK_PISO PRIMARY KEY (id_piso),
    CONSTRAINT FK_PISO_EDIFICIO FOREIGN KEY (id_edificio) REFERENCES dbo.EDIFICIO (id_edificio) ON DELETE NO ACTION,
    CONSTRAINT UQ_PISO_edificio_numero UNIQUE (id_edificio, numero)
);

CREATE TABLE dbo.CONSULTORIO (
    id_consultorio  INT IDENTITY(1,1) NOT NULL,
    id_piso         INT               NOT NULL,
    numero          VARCHAR(10)       NOT NULL,
    activo          BIT               NOT NULL CONSTRAINT DF_CONSULTORIO_activo DEFAULT (1),
    CONSTRAINT PK_CONSULTORIO PRIMARY KEY (id_consultorio),
    CONSTRAINT FK_CONSULTORIO_PISO FOREIGN KEY (id_piso) REFERENCES dbo.PISO (id_piso) ON DELETE NO ACTION,
    CONSTRAINT UQ_CONSULTORIO_piso_numero UNIQUE (id_piso, numero)
);
GO

/* ---------------------------------------------------------------------
   D3 · CATÁLOGOS
   --------------------------------------------------------------------- */
CREATE TABLE dbo.ESPECIALIDAD (
    id_especialidad  INT IDENTITY(1,1) NOT NULL,
    nombre           NVARCHAR(60)      NOT NULL,
    costo            DECIMAL(10,2)     NOT NULL,
    activa           BIT               NOT NULL CONSTRAINT DF_ESPECIALIDAD_activa DEFAULT (1),
    CONSTRAINT PK_ESPECIALIDAD PRIMARY KEY (id_especialidad),
    CONSTRAINT UQ_ESPECIALIDAD_nombre UNIQUE (nombre),
    CONSTRAINT CK_ESPECIALIDAD_costo CHECK (costo > 0)
);

CREATE TABLE dbo.SERVICIO (
    id_servicio  INT IDENTITY(1,1) NOT NULL,
    nombre       NVARCHAR(60)      NOT NULL,
    costo        DECIMAL(10,2)     NOT NULL,
    activo       BIT               NOT NULL CONSTRAINT DF_SERVICIO_activo DEFAULT (1),
    CONSTRAINT PK_SERVICIO PRIMARY KEY (id_servicio),
    CONSTRAINT UQ_SERVICIO_nombre UNIQUE (nombre),
    CONSTRAINT CK_SERVICIO_costo CHECK (costo > 0)
);

CREATE TABLE dbo.ESTATUS_CITA (
    id_estatus  TINYINT       NOT NULL,
    nombre      NVARCHAR(40)  NOT NULL,
    CONSTRAINT PK_ESTATUS_CITA PRIMARY KEY (id_estatus),
    CONSTRAINT UQ_ESTATUS_CITA_nombre UNIQUE (nombre)
);
GO

/* ---------------------------------------------------------------------
   D1 · PERSONAS
   --------------------------------------------------------------------- */
CREATE TABLE dbo.PACIENTE (
    id_paciente                 INT IDENTITY(1,1) NOT NULL,
    id_usuario                  INT               NOT NULL,
    nombre                      NVARCHAR(60)      NOT NULL,
    apellido_paterno            NVARCHAR(50)      NOT NULL,
    apellido_materno            NVARCHAR(50)      NULL,
    fecha_nacimiento            DATE              NOT NULL,
    sexo                        CHAR(1)           NOT NULL,
    curp                        CHAR(18)          NOT NULL,
    telefono                    VARCHAR(10)       NOT NULL,
    contacto_emergencia_nombre  NVARCHAR(100)     NOT NULL,
    contacto_emergencia_tel     VARCHAR(10)       NOT NULL,
    CONSTRAINT PK_PACIENTE PRIMARY KEY (id_paciente),
    CONSTRAINT FK_PACIENTE_USUARIO FOREIGN KEY (id_usuario) REFERENCES dbo.USUARIO (id_usuario) ON DELETE NO ACTION,
    CONSTRAINT UQ_PACIENTE_usuario UNIQUE (id_usuario),
    CONSTRAINT UQ_PACIENTE_curp UNIQUE (curp),
    CONSTRAINT CK_PACIENTE_fecha_nac CHECK (fecha_nacimiento <= CAST(SYSDATETIME() AS DATE)),
    CONSTRAINT CK_PACIENTE_sexo CHECK (sexo IN ('F','M')),
    CONSTRAINT CK_PACIENTE_curp CHECK (LEN(curp) = 18),
    CONSTRAINT CK_PACIENTE_telefono CHECK (LEN(telefono) = 10 AND telefono NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_PACIENTE_tel_emergencia CHECK (LEN(contacto_emergencia_tel) = 10 AND contacto_emergencia_tel NOT LIKE '%[^0-9]%')
);

CREATE TABLE dbo.EMPLEADO (
    id_empleado        INT IDENTITY(1,1) NOT NULL,
    id_usuario         INT               NOT NULL,
    numero_empleado    VARCHAR(10)       NOT NULL,
    nombre             NVARCHAR(60)      NOT NULL,
    apellido_paterno   NVARCHAR(50)      NOT NULL,
    apellido_materno   NVARCHAR(50)      NULL,
    curp               CHAR(18)          NOT NULL,
    telefono           VARCHAR(10)       NOT NULL,
    puesto             VARCHAR(15)       NOT NULL,
    id_sucursal        INT               NOT NULL,
    id_registrado_por  INT               NULL,
    activo             BIT               NOT NULL CONSTRAINT DF_EMPLEADO_activo DEFAULT (1),
    CONSTRAINT PK_EMPLEADO PRIMARY KEY (id_empleado),
    CONSTRAINT FK_EMPLEADO_USUARIO FOREIGN KEY (id_usuario) REFERENCES dbo.USUARIO (id_usuario) ON DELETE NO ACTION,
    CONSTRAINT FK_EMPLEADO_SUCURSAL FOREIGN KEY (id_sucursal) REFERENCES dbo.SUCURSAL (id_sucursal) ON DELETE NO ACTION,
    CONSTRAINT FK_EMPLEADO_REGISTRADO_POR FOREIGN KEY (id_registrado_por) REFERENCES dbo.EMPLEADO (id_empleado) ON DELETE NO ACTION,
    CONSTRAINT UQ_EMPLEADO_usuario UNIQUE (id_usuario),
    CONSTRAINT UQ_EMPLEADO_numero UNIQUE (numero_empleado),
    CONSTRAINT UQ_EMPLEADO_curp UNIQUE (curp),
    CONSTRAINT CK_EMPLEADO_curp CHECK (LEN(curp) = 18),
    CONSTRAINT CK_EMPLEADO_telefono CHECK (LEN(telefono) = 10 AND telefono NOT LIKE '%[^0-9]%'),
    CONSTRAINT CK_EMPLEADO_puesto CHECK (puesto IN ('DOCTOR','RECEPCIONISTA','ADMIN'))
);

CREATE TABLE dbo.DOCTOR (
    id_empleado         INT          NOT NULL,
    cedula_profesional  VARCHAR(10)  NOT NULL,
    id_especialidad     INT          NOT NULL,
    id_consultorio      INT          NOT NULL,
    hora_entrada        TIME(0)      NOT NULL,
    hora_salida         TIME(0)      NOT NULL,
    CONSTRAINT PK_DOCTOR PRIMARY KEY (id_empleado),
    CONSTRAINT FK_DOCTOR_EMPLEADO FOREIGN KEY (id_empleado) REFERENCES dbo.EMPLEADO (id_empleado) ON DELETE NO ACTION,
    CONSTRAINT FK_DOCTOR_ESPECIALIDAD FOREIGN KEY (id_especialidad) REFERENCES dbo.ESPECIALIDAD (id_especialidad) ON DELETE NO ACTION,
    CONSTRAINT FK_DOCTOR_CONSULTORIO FOREIGN KEY (id_consultorio) REFERENCES dbo.CONSULTORIO (id_consultorio) ON DELETE NO ACTION,
    CONSTRAINT UQ_DOCTOR_cedula UNIQUE (cedula_profesional),
    CONSTRAINT CK_DOCTOR_jornada CHECK (hora_salida > hora_entrada)
);
GO

/* ---------------------------------------------------------------------
   D4 · CITAS Y PAGOS
   --------------------------------------------------------------------- */
CREATE TABLE dbo.CITA (
    folio_cita            INT IDENTITY(1,1) NOT NULL,
    id_paciente           INT               NOT NULL,
    id_doctor             INT               NOT NULL,
    id_consultorio        INT               NOT NULL,
    fecha_cita            DATE              NOT NULL,
    hora_cita             TIME(0)           NOT NULL,
    id_estatus            TINYINT           NOT NULL CONSTRAINT DF_CITA_estatus DEFAULT (1),
    costo                 DECIMAL(10,2)     NOT NULL,
    linea_pago            VARCHAR(30)       NOT NULL,
    fecha_registro        DATETIME2(0)      NOT NULL CONSTRAINT DF_CITA_fecha_registro DEFAULT (SYSDATETIME()),
    solicita_cancelacion  BIT               NOT NULL CONSTRAINT DF_CITA_solicita DEFAULT (0),
    motivo_cancelacion    NVARCHAR(200)     NULL,
    fecha_cancelacion     DATETIME2(0)      NULL,
    CONSTRAINT PK_CITA PRIMARY KEY (folio_cita),
    CONSTRAINT FK_CITA_PACIENTE FOREIGN KEY (id_paciente) REFERENCES dbo.PACIENTE (id_paciente) ON DELETE NO ACTION,
    CONSTRAINT FK_CITA_DOCTOR FOREIGN KEY (id_doctor) REFERENCES dbo.DOCTOR (id_empleado) ON DELETE NO ACTION,
    CONSTRAINT FK_CITA_CONSULTORIO FOREIGN KEY (id_consultorio) REFERENCES dbo.CONSULTORIO (id_consultorio) ON DELETE NO ACTION,
    CONSTRAINT FK_CITA_ESTATUS FOREIGN KEY (id_estatus) REFERENCES dbo.ESTATUS_CITA (id_estatus) ON DELETE NO ACTION,
    CONSTRAINT UQ_CITA_linea_pago UNIQUE (linea_pago),
    CONSTRAINT CK_CITA_hora CHECK (DATEPART(MINUTE, hora_cita) IN (0, 30) AND DATEPART(SECOND, hora_cita) = 0),
    CONSTRAINT CK_CITA_costo CHECK (costo > 0)
);
GO
-- Estatus 1 = Agendada pendiente de pago, 2 = Pagada pendiente por atender (citas "pendientes")
-- RN-03: el doctor no puede tener dos citas pendientes en el mismo horario
CREATE UNIQUE INDEX UX_Doctor_Horario   ON dbo.CITA (id_doctor, fecha_cita, hora_cita)   WHERE id_estatus IN (1, 2);
-- RN-05: una sola cita pendiente por paciente y doctor
CREATE UNIQUE INDEX UX_Paciente_Doctor  ON dbo.CITA (id_paciente, id_doctor)            WHERE id_estatus IN (1, 2);
-- RN-06: el paciente no puede tener dos citas pendientes a la misma hora
CREATE UNIQUE INDEX UX_Paciente_Horario ON dbo.CITA (id_paciente, fecha_cita, hora_cita) WHERE id_estatus IN (1, 2);
-- Índices de búsqueda
CREATE INDEX IX_CITA_paciente ON dbo.CITA (id_paciente, fecha_cita);
CREATE INDEX IX_CITA_doctor_fecha ON dbo.CITA (id_doctor, fecha_cita);
GO

CREATE TABLE dbo.PAGO (
    id_pago              INT IDENTITY(1,1) NOT NULL,
    folio_cita           INT               NOT NULL,
    monto                DECIMAL(10,2)     NOT NULL,
    fecha_pago           DATETIME2(0)      NOT NULL CONSTRAINT DF_PAGO_fecha DEFAULT (SYSDATETIME()),
    porcentaje_devuelto  DECIMAL(5,2)      NULL,
    monto_devuelto       DECIMAL(10,2)     NOT NULL CONSTRAINT DF_PAGO_devuelto DEFAULT (0),
    fecha_devolucion     DATETIME2(0)      NULL,
    CONSTRAINT PK_PAGO PRIMARY KEY (id_pago),
    CONSTRAINT FK_PAGO_CITA FOREIGN KEY (folio_cita) REFERENCES dbo.CITA (folio_cita) ON DELETE NO ACTION,
    CONSTRAINT UQ_PAGO_cita UNIQUE (folio_cita),
    CONSTRAINT CK_PAGO_monto CHECK (monto > 0),
    CONSTRAINT CK_PAGO_porcentaje CHECK (porcentaje_devuelto IN (0, 50, 100)),
    CONSTRAINT CK_PAGO_devuelto CHECK (monto_devuelto >= 0 AND monto_devuelto <= monto)
);
GO

/* ---------------------------------------------------------------------
   D5 · EXPEDIENTE Y RECETAS
   --------------------------------------------------------------------- */
CREATE TABLE dbo.HISTORIAL_MEDICO (
    id_historial         INT IDENTITY(1,1) NOT NULL,
    id_paciente          INT               NOT NULL,
    tipo_sangre          VARCHAR(3)        NULL,
    peso                 DECIMAL(5,2)      NULL,
    estatura             DECIMAL(3,2)      NULL,
    fecha_actualizacion  DATETIME2(0)      NOT NULL CONSTRAINT DF_HISTORIAL_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_HISTORIAL_MEDICO PRIMARY KEY (id_historial),
    CONSTRAINT FK_HISTORIAL_PACIENTE FOREIGN KEY (id_paciente) REFERENCES dbo.PACIENTE (id_paciente) ON DELETE NO ACTION,
    CONSTRAINT UQ_HISTORIAL_paciente UNIQUE (id_paciente),
    CONSTRAINT CK_HISTORIAL_sangre CHECK (tipo_sangre IN ('A+','A-','B+','B-','AB+','AB-','O+','O-')),
    CONSTRAINT CK_HISTORIAL_peso CHECK (peso > 0),
    CONSTRAINT CK_HISTORIAL_estatura CHECK (estatura > 0)
);

CREATE TABLE dbo.ALERGIA (
    id_alergia    INT IDENTITY(1,1) NOT NULL,
    id_historial  INT               NOT NULL,
    descripcion   NVARCHAR(100)     NOT NULL,
    CONSTRAINT PK_ALERGIA PRIMARY KEY (id_alergia),
    CONSTRAINT FK_ALERGIA_HISTORIAL FOREIGN KEY (id_historial) REFERENCES dbo.HISTORIAL_MEDICO (id_historial) ON DELETE NO ACTION,
    CONSTRAINT UQ_ALERGIA_historial_desc UNIQUE (id_historial, descripcion)
);

CREATE TABLE dbo.PADECIMIENTO (
    id_padecimiento  INT IDENTITY(1,1) NOT NULL,
    id_historial     INT               NOT NULL,
    descripcion      NVARCHAR(150)     NOT NULL,
    CONSTRAINT PK_PADECIMIENTO PRIMARY KEY (id_padecimiento),
    CONSTRAINT FK_PADECIMIENTO_HISTORIAL FOREIGN KEY (id_historial) REFERENCES dbo.HISTORIAL_MEDICO (id_historial) ON DELETE NO ACTION
);

CREATE TABLE dbo.MEDICAMENTO (
    id_medicamento    INT IDENTITY(1,1) NOT NULL,
    nombre            NVARCHAR(100)     NOT NULL,
    sustancia_activa  NVARCHAR(100)     NOT NULL,
    presentacion      NVARCHAR(60)      NOT NULL,
    precio            DECIMAL(10,2)     NOT NULL,
    requiere_receta   BIT               NOT NULL CONSTRAINT DF_MEDICAMENTO_receta DEFAULT (0),
    activo            BIT               NOT NULL CONSTRAINT DF_MEDICAMENTO_activo DEFAULT (1),
    CONSTRAINT PK_MEDICAMENTO PRIMARY KEY (id_medicamento),
    CONSTRAINT UQ_MEDICAMENTO_nombre_present UNIQUE (nombre, presentacion),
    CONSTRAINT CK_MEDICAMENTO_precio CHECK (precio > 0)
);

CREATE TABLE dbo.RECETA (
    folio_receta   INT IDENTITY(1,1) NOT NULL,
    folio_cita     INT               NOT NULL,
    fecha_emision  DATETIME2(0)      NOT NULL CONSTRAINT DF_RECETA_fecha DEFAULT (SYSDATETIME()),
    diagnostico    NVARCHAR(300)     NOT NULL,
    tratamiento    NVARCHAR(500)     NOT NULL,
    observaciones  NVARCHAR(300)     NULL,
    CONSTRAINT PK_RECETA PRIMARY KEY (folio_receta),
    CONSTRAINT FK_RECETA_CITA FOREIGN KEY (folio_cita) REFERENCES dbo.CITA (folio_cita) ON DELETE NO ACTION,
    CONSTRAINT UQ_RECETA_cita UNIQUE (folio_cita)
);

CREATE TABLE dbo.RECETA_DETALLE (
    folio_receta    INT           NOT NULL,
    numero_linea    TINYINT       NOT NULL,
    id_medicamento  INT           NOT NULL,
    dosis           NVARCHAR(50)  NOT NULL,
    frecuencia      NVARCHAR(50)  NOT NULL,
    duracion        NVARCHAR(50)  NOT NULL,
    cantidad        SMALLINT      NOT NULL,
    CONSTRAINT PK_RECETA_DETALLE PRIMARY KEY (folio_receta, numero_linea),
    CONSTRAINT FK_RECETA_DETALLE_RECETA FOREIGN KEY (folio_receta) REFERENCES dbo.RECETA (folio_receta) ON DELETE NO ACTION,
    CONSTRAINT FK_RECETA_DETALLE_MEDICAMENTO FOREIGN KEY (id_medicamento) REFERENCES dbo.MEDICAMENTO (id_medicamento) ON DELETE NO ACTION,
    CONSTRAINT CK_RECETA_DETALLE_linea CHECK (numero_linea > 0),
    CONSTRAINT CK_RECETA_DETALLE_cantidad CHECK (cantidad > 0)
);
GO

/* ---------------------------------------------------------------------
   D6 · FARMACIA Y VENTAS
   --------------------------------------------------------------------- */
CREATE TABLE dbo.INVENTARIO (
    id_sucursal     INT  NOT NULL,
    id_medicamento  INT  NOT NULL,
    stock           INT  NOT NULL,
    stock_minimo    INT  NOT NULL CONSTRAINT DF_INVENTARIO_minimo DEFAULT (10),
    CONSTRAINT PK_INVENTARIO PRIMARY KEY (id_sucursal, id_medicamento),
    CONSTRAINT FK_INVENTARIO_SUCURSAL FOREIGN KEY (id_sucursal) REFERENCES dbo.SUCURSAL (id_sucursal) ON DELETE NO ACTION,
    CONSTRAINT FK_INVENTARIO_MEDICAMENTO FOREIGN KEY (id_medicamento) REFERENCES dbo.MEDICAMENTO (id_medicamento) ON DELETE NO ACTION,
    CONSTRAINT CK_INVENTARIO_stock CHECK (stock >= 0),
    CONSTRAINT CK_INVENTARIO_minimo CHECK (stock_minimo >= 0)
);

CREATE TABLE dbo.TICKET (
    folio_ticket    INT IDENTITY(1,1) NOT NULL,
    id_sucursal     INT               NOT NULL,
    nombre_cliente  NVARCHAR(150)     NOT NULL,
    fecha           DATETIME2(0)      NOT NULL CONSTRAINT DF_TICKET_fecha DEFAULT (SYSDATETIME()),
    total           DECIMAL(10,2)     NOT NULL CONSTRAINT DF_TICKET_total DEFAULT (0),
    estado          VARCHAR(10)       NOT NULL CONSTRAINT DF_TICKET_estado DEFAULT ('ABIERTO'),
    fecha_pago      DATETIME2(0)      NULL,
    CONSTRAINT PK_TICKET PRIMARY KEY (folio_ticket),
    CONSTRAINT FK_TICKET_SUCURSAL FOREIGN KEY (id_sucursal) REFERENCES dbo.SUCURSAL (id_sucursal) ON DELETE NO ACTION,
    CONSTRAINT CK_TICKET_total CHECK (total >= 0),
    CONSTRAINT CK_TICKET_estado CHECK (estado IN ('ABIERTO','PAGADO','CANCELADO'))
);

CREATE TABLE dbo.TICKET_DETALLE (
    folio_ticket     INT            NOT NULL,
    numero_linea     SMALLINT       NOT NULL,
    id_medicamento   INT            NULL,
    id_servicio      INT            NULL,
    folio_receta     INT            NULL,
    cantidad         SMALLINT       NOT NULL,
    precio_unitario  DECIMAL(10,2)  NOT NULL,
    subtotal         AS CAST(cantidad * precio_unitario AS DECIMAL(10,2)) PERSISTED NOT NULL,
    CONSTRAINT PK_TICKET_DETALLE PRIMARY KEY (folio_ticket, numero_linea),
    CONSTRAINT FK_TICKET_DETALLE_TICKET FOREIGN KEY (folio_ticket) REFERENCES dbo.TICKET (folio_ticket) ON DELETE NO ACTION,
    CONSTRAINT FK_TICKET_DETALLE_MEDICAMENTO FOREIGN KEY (id_medicamento) REFERENCES dbo.MEDICAMENTO (id_medicamento) ON DELETE NO ACTION,
    CONSTRAINT FK_TICKET_DETALLE_SERVICIO FOREIGN KEY (id_servicio) REFERENCES dbo.SERVICIO (id_servicio) ON DELETE NO ACTION,
    CONSTRAINT FK_TICKET_DETALLE_RECETA FOREIGN KEY (folio_receta) REFERENCES dbo.RECETA (folio_receta) ON DELETE NO ACTION,
    CONSTRAINT CK_TICKET_DETALLE_linea CHECK (numero_linea > 0),
    CONSTRAINT CK_TICKET_DETALLE_cantidad CHECK (cantidad > 0),
    CONSTRAINT CK_TICKET_DETALLE_precio CHECK (precio_unitario > 0),
    CONSTRAINT CK_TICKET_DETALLE_uno CHECK ((id_medicamento IS NOT NULL AND id_servicio IS NULL)
                                         OR (id_medicamento IS NULL AND id_servicio IS NOT NULL))
);
GO

/* ---------------------------------------------------------------------
   D7 · BITÁCORAS (solo inserción; sin FK porque guardan copias)
   --------------------------------------------------------------------- */
CREATE TABLE dbo.BITACORA_ESTATUS_CITA (
    id_bitacora       BIGINT IDENTITY(1,1) NOT NULL,
    folio_cita        INT                  NOT NULL,
    fecha_mov         DATETIME2(0)         NOT NULL CONSTRAINT DF_BIT_EST_fecha DEFAULT (SYSDATETIME()),
    estatus_cita      NVARCHAR(40)         NOT NULL,
    fecha_cita        DATETIME2(0)         NOT NULL,
    id_especialidad   INT                  NOT NULL,
    costo             DECIMAL(10,2)        NOT NULL,
    politica_cancela  VARCHAR(30)          NULL,
    monto_devuelto    DECIMAL(10,2)        NOT NULL CONSTRAINT DF_BIT_EST_devuelto DEFAULT (0),
    CONSTRAINT PK_BITACORA_ESTATUS_CITA PRIMARY KEY (id_bitacora)
);

CREATE TABLE dbo.BITACORA_HISTORIAL_CITA (
    id_historial      BIGINT IDENTITY(1,1) NOT NULL,
    usuario           VARCHAR(100)         NOT NULL,
    perfil            VARCHAR(15)          NOT NULL,
    maquina_ip        VARCHAR(45)          NULL,
    movimiento        VARCHAR(20)          NOT NULL,
    folio_cita        INT                  NOT NULL,
    fecha_cita        DATE                 NOT NULL,
    hora_cita         TIME(0)              NOT NULL,
    id_paciente       INT                  NOT NULL,
    folio_receta      INT                  NULL,
    id_doctor         INT                  NOT NULL,
    estatus_consulta  NVARCHAR(40)         NOT NULL,
    especialidad      NVARCHAR(60)         NOT NULL,
    consultorio       VARCHAR(10)          NOT NULL,
    fecha_mov         DATETIME2(0)         NOT NULL CONSTRAINT DF_BIT_HIS_fecha DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_BITACORA_HISTORIAL_CITA PRIMARY KEY (id_historial),
    CONSTRAINT CK_BIT_HIS_perfil CHECK (perfil IN ('PACIENTE','DOCTOR','RECEPCIONISTA','ADMIN')),
    CONSTRAINT CK_BIT_HIS_movimiento CHECK (movimiento IN ('AGENDAR','PAGAR','CANCELAR','ATENDER','NO_ACUDIO','RECETA'))
);
GO
CREATE INDEX IX_BIT_EST_folio ON dbo.BITACORA_ESTATUS_CITA (folio_cita);
CREATE INDEX IX_BIT_HIS_folio ON dbo.BITACORA_HISTORIAL_CITA (folio_cita);
GO

PRINT N'01_estructura.sql terminado: 24 tablas creadas.';
GO
