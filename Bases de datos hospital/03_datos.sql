/* =====================================================================
   PROYECTO FINAL · CENTRO MÉDICO LINDAVISTA · EQUIPO 4 · 3CV3
   03_datos.sql · Datos de prueba (al menos 10 registros por tabla)
   Requiere: 01_estructura.sql y 02_programacion.sql
   · Todos los datos son ficticios.
   · Las fechas se calculan a partir del día en que se ejecuta el script,
     así las citas futuras siempre quedan entre 48 h y 3 meses.
   · Las citas en estatus 1 (Agendada pendiente de pago) vencen 8 h después
     de ejecutar el script (sirven para demostrar la expiración).
   Contraseñas: pacientes Paciente123 · doctores Doctor123 · recepcionistas Recep1234 · admin Admin1234
   ===================================================================== */
USE CentroMedicoLindavista;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- ESTATUS_CITA (catálogo fijo de 7 estatus; no aplica el mínimo de 10)
INSERT INTO dbo.ESTATUS_CITA (id_estatus, nombre) VALUES
  (1, N'Agendada pendiente de pago'),
  (2, N'Pagada pendiente por atender'),
  (3, N'Cancelada por falta de pago'),
  (4, N'Cancelada por paciente'),
  (5, N'Cancelada por doctor'),
  (6, N'Atendida'),
  (7, N'No acudió');

-- ESPECIALIDAD (10)
SET IDENTITY_INSERT dbo.ESPECIALIDAD ON;
INSERT INTO dbo.ESPECIALIDAD (id_especialidad, nombre, costo) VALUES
  (1, N'Cardiología', 900.00),
  (2, N'Dermatología', 750.00),
  (3, N'Ginecología', 800.00),
  (4, N'Medicina General', 450.00),
  (5, N'Nefrología', 950.00),
  (6, N'Nutriología', 600.00),
  (7, N'Oftalmología', 700.00),
  (8, N'Oncología', 1200.00),
  (9, N'Ortopedia', 850.00),
  (10, N'Pediatría', 650.00);
SET IDENTITY_INSERT dbo.ESPECIALIDAD OFF;

-- SERVICIO (10)
SET IDENTITY_INSERT dbo.SERVICIO ON;
INSERT INTO dbo.SERVICIO (id_servicio, nombre, costo) VALUES
  (1, N'Inyección', 80.00),
  (2, N'Vacuna', 150.00),
  (3, N'Curación', 200.00),
  (4, N'Estudio de sangre', 350.00),
  (5, N'Toma de presión arterial', 50.00),
  (6, N'Glucosa capilar', 70.00),
  (7, N'Nebulización', 180.00),
  (8, N'Retiro de puntos', 250.00),
  (9, N'Electrocardiograma', 400.00),
  (10, N'Aplicación de suero', 300.00);
SET IDENTITY_INSERT dbo.SERVICIO OFF;

-- SUCURSAL (10)
SET IDENTITY_INSERT dbo.SUCURSAL ON;
INSERT INTO dbo.SUCURSAL (id_sucursal, nombre, calle, numero, colonia, municipio, codigo_postal, telefono) VALUES
  (1, N'Lindavista', N'Av. Montevideo', '363', N'Lindavista', N'Gustavo A. Madero', '07300', '5505000000'),
  (2, N'Satélite', N'Blvd. Manuel Ávila Camacho', '1910', N'Ciudad Satélite', N'Naucalpan', '53100', '5505111111'),
  (3, N'Coyoacán', N'Av. Universidad', '1450', N'Oxtopulco', N'Coyoacán', '04318', '5505222222'),
  (4, N'Polanco', N'Av. Presidente Masaryk', '220', N'Polanco', N'Miguel Hidalgo', '11560', '5505333333'),
  (5, N'Tlalpan', N'Calz. de Tlalpan', '4515', N'Toriello Guerra', N'Tlalpan', '14050', '5505444444'),
  (6, N'Iztapalapa', N'Av. Ermita Iztapalapa', '1800', N'San Miguel', N'Iztapalapa', '09360', '5505555555'),
  (7, N'Azcapotzalco', N'Av. Aquiles Serdán', '720', N'Santa Bárbara', N'Azcapotzalco', '02230', '5505666666'),
  (8, N'Ecatepec', N'Av. Central', '35', N'Jardines de Morelos', N'Ecatepec', '55070', '5505777777'),
  (9, N'Tlalnepantla', N'Av. Gustavo Baz', '180', N'Centro', N'Tlalnepantla', '54000', '5505888888'),
  (10, N'Del Valle', N'Av. Insurgentes Sur', '1050', N'Del Valle', N'Benito Juárez', '03100', '5505999999');
SET IDENTITY_INSERT dbo.SUCURSAL OFF;

-- EDIFICIO (11)
SET IDENTITY_INSERT dbo.EDIFICIO ON;
INSERT INTO dbo.EDIFICIO (id_edificio, id_sucursal, nombre) VALUES
  (1, 1, N'A'),
  (2, 1, N'B'),
  (3, 2, N'A'),
  (4, 3, N'A'),
  (5, 4, N'A'),
  (6, 5, N'A'),
  (7, 6, N'A'),
  (8, 7, N'A'),
  (9, 8, N'A'),
  (10, 9, N'A'),
  (11, 10, N'A');
SET IDENTITY_INSERT dbo.EDIFICIO OFF;

-- PISO (13)
SET IDENTITY_INSERT dbo.PISO ON;
INSERT INTO dbo.PISO (id_piso, id_edificio, numero) VALUES
  (1, 1, 1),
  (2, 1, 2),
  (3, 2, 1),
  (4, 2, 2),
  (5, 3, 1),
  (6, 4, 1),
  (7, 5, 1),
  (8, 6, 1),
  (9, 7, 1),
  (10, 8, 1),
  (11, 9, 1),
  (12, 10, 1),
  (13, 11, 1);
SET IDENTITY_INSERT dbo.PISO OFF;

-- CONSULTORIO (29)
SET IDENTITY_INSERT dbo.CONSULTORIO ON;
INSERT INTO dbo.CONSULTORIO (id_consultorio, id_piso, numero) VALUES
  (1, 1, 'A-101'),
  (2, 1, 'A-102'),
  (3, 1, 'A-103'),
  (4, 1, 'A-104'),
  (5, 2, 'A-201'),
  (6, 2, 'A-202'),
  (7, 2, 'A-203'),
  (8, 2, 'A-204'),
  (9, 3, 'B-101'),
  (10, 3, 'B-102'),
  (11, 3, 'B-103'),
  (12, 3, 'B-104'),
  (13, 4, 'B-201'),
  (14, 4, 'B-202'),
  (15, 4, 'B-203'),
  (16, 4, 'B-204'),
  (17, 5, 'A-101'),
  (18, 5, 'A-102'),
  (19, 5, 'A-103'),
  (20, 5, 'A-104'),
  (21, 5, 'A-105'),
  (22, 6, 'A-101'),
  (23, 7, 'A-101'),
  (24, 8, 'A-101'),
  (25, 9, 'A-101'),
  (26, 10, 'A-101'),
  (27, 11, 'A-101'),
  (28, 12, 'A-101'),
  (29, 13, 'A-101');
SET IDENTITY_INSERT dbo.CONSULTORIO OFF;

-- USUARIO (63). El hash se calcula después con la sal de cada fila.
SET IDENTITY_INSERT dbo.USUARIO ON;
INSERT INTO dbo.USUARIO (id_usuario, correo, contrasena_hash, sal, rol) VALUES
  (1, 'admin@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'ADMIN'),
  (2, 'recepcion01@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (3, 'recepcion02@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (4, 'recepcion03@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (5, 'recepcion04@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (6, 'recepcion05@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (7, 'recepcion06@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (8, 'recepcion07@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (9, 'recepcion08@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (10, 'recepcion09@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (11, 'recepcion10@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'RECEPCIONISTA'),
  (12, 'doctor01@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (13, 'doctor02@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (14, 'doctor03@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (15, 'doctor04@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (16, 'doctor05@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (17, 'doctor06@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (18, 'doctor07@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (19, 'doctor08@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (20, 'doctor09@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (21, 'doctor10@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (22, 'doctor11@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (23, 'doctor12@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (24, 'doctor13@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (25, 'doctor14@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (26, 'doctor15@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (27, 'doctor16@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (28, 'doctor17@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (29, 'doctor18@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (30, 'doctor19@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (31, 'doctor20@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (32, 'doctor21@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (33, 'doctor22@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (34, 'doctor23@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (35, 'doctor24@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (36, 'doctor25@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (37, 'doctor26@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (38, 'doctor27@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (39, 'doctor28@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (40, 'doctor29@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (41, 'doctor30@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (42, 'doctor31@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (43, 'doctor32@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (44, 'doctor33@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (45, 'doctor34@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (46, 'doctor35@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (47, 'doctor36@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (48, 'doctor37@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (49, 'doctor38@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (50, 'doctor39@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (51, 'doctor40@lindavista.mx', 0x00, CRYPT_GEN_RANDOM(16), 'DOCTOR'),
  (52, 'ana.ramirez@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (53, 'diego.hernandez@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (54, 'mariana.lopez@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (55, 'jose.castro@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (56, 'valeria.mendoza@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (57, 'emiliano.perez@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (58, 'regina.ortega@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (59, 'santiago.navarro@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (60, 'camila.guerrero@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (61, 'mateo.dominguez@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (62, 'ximena.salinas@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE'),
  (63, 'leonardo.aguirre@correo.mx', 0x00, CRYPT_GEN_RANDOM(16), 'PACIENTE');
SET IDENTITY_INSERT dbo.USUARIO OFF;

UPDATE dbo.USUARIO SET contrasena_hash = HASHBYTES('SHA2_256', sal + CAST(
    CASE rol WHEN 'PACIENTE' THEN N'Paciente123' WHEN 'DOCTOR' THEN N'Doctor123'
             WHEN 'RECEPCIONISTA' THEN N'Recep1234' ELSE N'Admin1234' END AS VARBINARY(200)));

-- EMPLEADO (51): 1 admin, 10 recepcionistas, 40 doctores
SET IDENTITY_INSERT dbo.EMPLEADO ON;
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (1, 1, 'ADM-001', N'Rosa', N'Villanueva', N'Carrillo', 'VICR800314MDFCFK13', '5500007919', 'ADMIN', 1, NULL);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (2, 2, 'REC-001', N'Carlos', N'Mendoza', N'Jiménez', 'MEJC880110HDFVPF00', '5500791900', 'RECEPCIONISTA', 1, 1);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (3, 3, 'REC-002', N'Claudia', N'Hernández', N'Salazar', 'HESC890211MDFZTN13', '5500799819', 'RECEPCIONISTA', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (4, 4, 'REC-003', N'Óscar', N'Morales', N'Gómez', 'MOGO900312HDFBBB26', '5500807738', 'RECEPCIONISTA', 2, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (5, 5, 'REC-004', N'Laura', N'Castillo', N'Romero', 'CARL910413MDFCFK39', '5500815657', 'RECEPCIONISTA', 2, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (6, 6, 'REC-005', N'Roberto', N'González', N'Sánchez', 'GOSR920514HDFDJT42', '5500823576', 'RECEPCIONISTA', 3, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (7, 7, 'REC-006', N'Rocío', N'Jiménez', N'Mendoza', 'JIMR930615MDFFMG55', '5500831495', 'RECEPCIONISTA', 4, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (8, 8, 'REC-007', N'Luis', N'Chávez', N'López', 'CALL940716HDFGRP68', '5500839414', 'RECEPCIONISTA', 5, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (9, 9, 'REC-008', N'Fernanda', N'Sánchez', N'Torres', 'SATF950817MDFHVC71', '5500847333', 'RECEPCIONISTA', 6, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (10, 10, 'REC-009', N'Andrés', N'Gutiérrez', N'Navarro', 'GUNA960918HDFJCL84', '5500855252', 'RECEPCIONISTA', 7, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (11, 11, 'REC-010', N'Patricia', N'Navarro', N'Morales', 'NAMP970110MDFKGV97', '5500863171', 'RECEPCIONISTA', 8, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (12, 12, 'DOC-001', N'Carlos', N'Flores', N'Medina', 'FOMC700110HDFSHJ00', '5501583800', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (13, 13, 'DOC-002', N'Claudia', N'Aguilar', N'Ramírez', 'AURC710211MDFTLS13', '5501591719', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (14, 14, 'DOC-003', N'Óscar', N'Martínez', N'Aguilar', 'MAAO720312HDFVPF26', '5501599638', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (15, 15, 'DOC-004', N'Laura', N'Vázquez', N'González', 'VAGL730413MDFZTN39', '5501607557', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (16, 16, 'DOC-005', N'Roberto', N'Romero', N'Díaz', 'RODR740514HDFBBB42', '5501615476', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (17, 17, 'DOC-006', N'Rocío', N'Pérez', N'García', 'PEGR750615MDFCFK55', '5501623395', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (18, 18, 'DOC-007', N'Luis', N'Torres', N'Vázquez', 'TOVL760716HDFDJT68', '5501631314', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (19, 19, 'DOC-008', N'Fernanda', N'Rojas', N'Chávez', 'ROCF770817MDFFMG71', '5501639233', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (20, 20, 'DOC-009', N'Andrés', N'Ramírez', N'Cruz', 'RACA780918HDFGRP84', '5501647152', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (21, 21, 'DOC-010', N'Patricia', N'Ruiz', N'Ortiz', 'RUOP791019MDFHVC97', '5501655071', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (22, 22, 'DOC-011', N'Arturo', N'García', N'Pérez', 'GAPA801120HDFJCL00', '5501662990', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (23, 23, 'DOC-012', N'Teresa', N'Gómez', N'Gutiérrez', 'GOGT811221MDFKGV13', '5501670909', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (24, 24, 'DOC-013', N'Ricardo', N'Ortiz', N'Hernández', 'OIHR820122HDFLKH26', '5501678828', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (25, 25, 'DOC-014', N'Paola', N'López', N'Reyes', 'LORP830223MDFMNR39', '5501686747', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (26, 26, 'DOC-015', N'Iván', N'Reyes', N'Rojas', 'RERI840324HDFNSD42', '5501694666', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (27, 27, 'DOC-016', N'Verónica', N'Medina', N'Flores', 'MEFV850425MDFPZM55', '5501702585', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (28, 28, 'DOC-017', N'Raúl', N'Rodríguez', N'Castillo', 'ROCR860526HDFRDZ68', '5501710504', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (29, 29, 'DOC-018', N'Valeria', N'Díaz', N'Rodríguez', 'DIRV870627MDFSHJ71', '5501718423', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (30, 30, 'DOC-019', N'Alejandro', N'Salazar', N'Ruiz', 'SARA880710HDFTLS84', '5501726342', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (31, 31, 'DOC-020', N'Andrea', N'Cruz', N'Martínez', 'CUMA890811MDFVPF97', '5501734261', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (32, 32, 'DOC-021', N'Carlos', N'Mendoza', N'Jiménez', 'MEJC700912HDFZTN00', '5501742180', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (33, 33, 'DOC-022', N'Claudia', N'Hernández', N'Salazar', 'HESC711013MDFBBB13', '5501750099', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (34, 34, 'DOC-023', N'Óscar', N'Morales', N'Gómez', 'MOGO721114HDFCFK26', '5501758018', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (35, 35, 'DOC-024', N'Laura', N'Castillo', N'Romero', 'CARL731215MDFDJT39', '5501765937', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (36, 36, 'DOC-025', N'Roberto', N'González', N'Sánchez', 'GOSR740116HDFFMG42', '5501773856', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (37, 37, 'DOC-026', N'Rocío', N'Jiménez', N'Mendoza', 'JIMR750217MDFGRP55', '5501781775', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (38, 38, 'DOC-027', N'Luis', N'Chávez', N'López', 'CALL760318HDFHVC68', '5501789694', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (39, 39, 'DOC-028', N'Fernanda', N'Sánchez', N'Torres', 'SATF770419MDFJCL71', '5501797613', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (40, 40, 'DOC-029', N'Andrés', N'Gutiérrez', N'Navarro', 'GUNA780520HDFKGV84', '5501805532', 'DOCTOR', 1, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (41, 41, 'DOC-030', N'Patricia', N'Navarro', N'Morales', 'NAMP790621MDFLKH97', '5501813451', 'DOCTOR', 1, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (42, 42, 'DOC-031', N'Arturo', N'Flores', N'Medina', 'FOMA800722HDFMNR00', '5501821370', 'DOCTOR', 2, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (43, 43, 'DOC-032', N'Teresa', N'Aguilar', N'Ramírez', 'AURT810823MDFNSD13', '5501829289', 'DOCTOR', 2, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (44, 44, 'DOC-033', N'Ricardo', N'Martínez', N'Aguilar', 'MAAR820924HDFPZM26', '5501837208', 'DOCTOR', 2, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (45, 45, 'DOC-034', N'Paola', N'Vázquez', N'González', 'VAGP831025MDFRDZ39', '5501845127', 'DOCTOR', 2, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (46, 46, 'DOC-035', N'Iván', N'Romero', N'Díaz', 'RODI841126HDFSHJ42', '5501853046', 'DOCTOR', 2, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (47, 47, 'DOC-036', N'Verónica', N'Pérez', N'García', 'PEGV851227MDFTLS55', '5501860965', 'DOCTOR', 2, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (48, 48, 'DOC-037', N'Raúl', N'Torres', N'Vázquez', 'TOVR860110HDFVPF68', '5501868884', 'DOCTOR', 2, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (49, 49, 'DOC-038', N'Valeria', N'Rojas', N'Chávez', 'ROCV870211MDFZTN71', '5501876803', 'DOCTOR', 2, 3);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (50, 50, 'DOC-039', N'Alejandro', N'Ramírez', N'Cruz', 'RACA880312HDFBBB84', '5501884722', 'DOCTOR', 2, 2);
INSERT INTO dbo.EMPLEADO (id_empleado, id_usuario, numero_empleado, nombre, apellido_paterno, apellido_materno, curp, telefono, puesto, id_sucursal, id_registrado_por) VALUES (51, 51, 'DOC-040', N'Andrea', N'Ruiz', N'Ortiz', 'RUOA890413MDFCFK97', '5501892641', 'DOCTOR', 2, 3);
SET IDENTITY_INSERT dbo.EMPLEADO OFF;

-- DOCTOR (40): 4 por especialidad; turno matutino 08-14 y vespertino 14-20 comparten consultorio
INSERT INTO dbo.DOCTOR (id_empleado, cedula_profesional, id_especialidad, id_consultorio, hora_entrada, hora_salida) VALUES
  (12, '8000000', 1, 1, '08:00', '14:00'),
  (13, '8001373', 1, 1, '14:00', '20:00'),
  (14, '8002746', 1, 2, '08:00', '14:00'),
  (15, '8004119', 1, 2, '14:00', '20:00'),
  (16, '8005492', 2, 3, '08:00', '14:00'),
  (17, '8006865', 2, 3, '14:00', '20:00'),
  (18, '8008238', 2, 4, '08:00', '14:00'),
  (19, '8009611', 2, 4, '14:00', '20:00'),
  (20, '8010984', 3, 5, '08:00', '14:00'),
  (21, '8012357', 3, 5, '14:00', '20:00'),
  (22, '8013730', 3, 6, '08:00', '14:00'),
  (23, '8015103', 3, 6, '14:00', '20:00'),
  (24, '8016476', 4, 7, '08:00', '14:00'),
  (25, '8017849', 4, 7, '14:00', '20:00'),
  (26, '8019222', 4, 8, '08:00', '14:00'),
  (27, '8020595', 4, 8, '14:00', '20:00'),
  (28, '8021968', 5, 9, '08:00', '14:00'),
  (29, '8023341', 5, 9, '14:00', '20:00'),
  (30, '8024714', 5, 10, '08:00', '14:00'),
  (31, '8026087', 5, 10, '14:00', '20:00'),
  (32, '8027460', 6, 11, '08:00', '14:00'),
  (33, '8028833', 6, 11, '14:00', '20:00'),
  (34, '8030206', 6, 12, '08:00', '14:00'),
  (35, '8031579', 6, 12, '14:00', '20:00'),
  (36, '8032952', 7, 13, '08:00', '14:00'),
  (37, '8034325', 7, 13, '14:00', '20:00'),
  (38, '8035698', 7, 14, '08:00', '14:00'),
  (39, '8037071', 7, 14, '14:00', '20:00'),
  (40, '8038444', 8, 15, '08:00', '14:00'),
  (41, '8039817', 8, 15, '14:00', '20:00'),
  (42, '8041190', 8, 17, '08:00', '14:00'),
  (43, '8042563', 8, 17, '14:00', '20:00'),
  (44, '8043936', 9, 18, '08:00', '14:00'),
  (45, '8045309', 9, 18, '14:00', '20:00'),
  (46, '8046682', 9, 19, '08:00', '14:00'),
  (47, '8048055', 9, 19, '14:00', '20:00'),
  (48, '8049428', 10, 20, '08:00', '14:00'),
  (49, '8050801', 10, 20, '14:00', '20:00'),
  (50, '8052174', 10, 21, '08:00', '14:00'),
  (51, '8053547', 10, 21, '14:00', '20:00');

-- PACIENTE (12)
SET IDENTITY_INSERT dbo.PACIENTE ON;
INSERT INTO dbo.PACIENTE (id_paciente, id_usuario, nombre, apellido_paterno, apellido_materno, fecha_nacimiento, sexo, curp, telefono, contacto_emergencia_nombre, contacto_emergencia_tel) VALUES
  (1, 52, N'Ana Sofía', N'Ramírez', N'Torres', '1995-06-12', 'F', 'RATA950612MDFPZM00', '5502375700', N'Carlos Ramírez', '5503167600'),
  (2, 53, N'Diego', N'Hernández', N'Luna', '1988-11-02', 'M', 'HELD881102HDFRDZ13', '5502383619', N'Claudia Hernández', '5503175519'),
  (3, 54, N'Mariana', N'López', N'Fuentes', '2001-02-27', 'F', 'LOFM010227MDFSHJ26', '5502391538', N'Óscar López', '5503183438'),
  (4, 55, N'José Luis', N'Castro', N'Mejía', '1975-09-30', 'M', 'CAMJ750930HDFTLS39', '5502399457', N'Laura Castro', '5503191357'),
  (5, 56, N'Valeria', N'Mendoza', N'Ríos', '1999-04-18', 'F', 'MERV990418MDFVPF42', '5502407376', N'Roberto Mendoza', '5503199276'),
  (6, 57, N'Emiliano', N'Pérez', N'Solís', '2015-08-05', 'M', 'PESE150805HDFZTN55', '5502415295', N'Rocío Pérez', '5503207195'),
  (7, 58, N'Regina', N'Ortega', N'Vargas', '1968-12-21', 'F', 'OEVR681221MDFBBB68', '5502423214', N'Luis Ortega', '5503215114'),
  (8, 59, N'Santiago', N'Navarro', N'Ibarra', '1992-07-09', 'M', 'NAIS920709HDFCFK71', '5502431133', N'Fernanda Navarro', '5503223033'),
  (9, 60, N'Camila', N'Guerrero', NULL, '1983-03-03', 'F', 'GUXC830303MDFDJT84', '5502439052', N'Andrés Guerrero', '5503230952'),
  (10, 61, N'Mateo', N'Domínguez', N'Cano', '2010-10-14', 'M', 'DOCM101014HDFFMG97', '5502446971', N'Patricia Domínguez', '5503238871'),
  (11, 62, N'Ximena', N'Salinas', N'Bravo', '1979-01-25', 'F', 'SABX790125MDFGRP00', '5502454890', N'Arturo Salinas', '5503246790'),
  (12, 63, N'Leonardo', N'Aguirre', N'Peña', '1990-05-16', 'M', 'AUPL900516HDFHVC13', '5502462809', N'Teresa Aguirre', '5503254709');
SET IDENTITY_INSERT dbo.PACIENTE OFF;

-- HISTORIAL_MEDICO (12), ALERGIA (12), PADECIMIENTO (12)
SET IDENTITY_INSERT dbo.HISTORIAL_MEDICO ON;
INSERT INTO dbo.HISTORIAL_MEDICO (id_historial, id_paciente, tipo_sangre, peso, estatura) VALUES
  (1, 1, 'O+', 62.50, 1.63),
  (2, 2, 'A+', 81.00, 1.78),
  (3, 3, 'O-', 55.20, 1.60),
  (4, 4, 'B+', 88.40, 1.72),
  (5, 5, 'A-', 58.00, 1.65),
  (6, 6, 'O+', 28.30, 1.30),
  (7, 7, 'AB+', 70.10, 1.58),
  (8, 8, 'O+', 77.60, 1.80),
  (9, 9, 'A+', 64.00, 1.62),
  (10, 10, 'B-', 39.50, 1.45),
  (11, 11, 'O+', 69.90, 1.66),
  (12, 12, 'A+', 84.20, 1.75);
SET IDENTITY_INSERT dbo.HISTORIAL_MEDICO OFF;

INSERT INTO dbo.ALERGIA (id_historial, descripcion) VALUES
  (1, N'Penicilina'),
  (2, N'Sulfas'),
  (3, N'Polen'),
  (4, N'Ácido acetilsalicílico'),
  (5, N'Mariscos'),
  (6, N'Ácaros del polvo'),
  (7, N'Látex'),
  (8, N'Ibuprofeno'),
  (9, N'Nuez'),
  (10, N'Polen'),
  (11, N'Picadura de abeja'),
  (1, N'Mariscos');
INSERT INTO dbo.PADECIMIENTO (id_historial, descripcion) VALUES
  (1, N'Hipertensión arterial'),
  (2, N'Gastritis crónica'),
  (4, N'Diabetes mellitus tipo 2'),
  (5, N'Enfermedad renal crónica'),
  (6, N'Asma'),
  (7, N'Hipotiroidismo'),
  (8, N'Cáncer de colon en remisión'),
  (9, N'Migraña'),
  (10, N'Asma infantil'),
  (11, N'Artritis reumatoide'),
  (12, N'Colesterol alto'),
  (4, N'Hipertensión arterial');

-- MEDICAMENTO (12)
SET IDENTITY_INSERT dbo.MEDICAMENTO ON;
INSERT INTO dbo.MEDICAMENTO (id_medicamento, nombre, sustancia_activa, presentacion, precio, requiere_receta) VALUES
  (1, N'Paracetamol', N'Paracetamol', N'Tabletas 500 mg', 35.00, 0),
  (2, N'Ibuprofeno', N'Ibuprofeno', N'Tabletas 400 mg', 48.00, 0),
  (3, N'Amoxicilina', N'Amoxicilina', N'Cápsulas 500 mg', 120.00, 1),
  (4, N'Loratadina', N'Loratadina', N'Tabletas 10 mg', 55.00, 0),
  (5, N'Omeprazol', N'Omeprazol', N'Cápsulas 20 mg', 65.00, 0),
  (6, N'Metformina', N'Metformina', N'Tabletas 850 mg', 90.00, 1),
  (7, N'Losartán', N'Losartán potásico', N'Tabletas 50 mg', 140.00, 1),
  (8, N'Salbutamol', N'Salbutamol', N'Inhalador 100 mcg', 160.00, 1),
  (9, N'Ciprofloxacino', N'Ciprofloxacino', N'Tabletas 500 mg', 135.00, 1),
  (10, N'Naproxeno', N'Naproxeno sódico', N'Tabletas 250 mg', 60.00, 0),
  (11, N'Diclofenaco', N'Diclofenaco dietilamina', N'Gel 1 %', 85.00, 0),
  (12, N'Atorvastatina', N'Atorvastatina cálcica', N'Tabletas 20 mg', 210.00, 1);
SET IDENTITY_INSERT dbo.MEDICAMENTO OFF;

-- INVENTARIO (18)
INSERT INTO dbo.INVENTARIO (id_sucursal, id_medicamento, stock, stock_minimo) VALUES
  (1, 1, 120, 10),
  (1, 2, 95, 10),
  (1, 3, 40, 10),
  (1, 4, 60, 10),
  (1, 5, 80, 10),
  (1, 6, 35, 10),
  (1, 7, 50, 10),
  (1, 8, 8, 10),
  (1, 9, 30, 10),
  (1, 10, 70, 10),
  (1, 11, 25, 10),
  (1, 12, 45, 10),
  (2, 1, 60, 10),
  (2, 2, 50, 10),
  (2, 3, 20, 10),
  (2, 4, 30, 10),
  (2, 5, 0, 10),
  (2, 7, 15, 10);

-- CITAS ------------------------------------------------------------------
-- @lunes = lunes siguiente a hoy. Pasado: @lunes - 21 .. - 10. Futuro: @lunes + 7 .. + 16 (más de 48 h).
DECLARE @hoy DATE = CAST(SYSDATETIME() AS DATE);
DECLARE @lunes DATE = DATEADD(DAY, 7 - DATEDIFF(DAY, CAST('19000101' AS DATE), @hoy) % 7, @hoy);
DECLARE @ahora DATETIME2(0) = SYSDATETIME();

-- CITA (18): se insertan como 'Agendada pendiente de pago' y luego avanzan de estatus,
-- así el trigger trg_CITA_Estatus registra cada movimiento en la bitácora.
SET IDENTITY_INSERT dbo.CITA ON;
INSERT INTO dbo.CITA (folio_cita, id_paciente, id_doctor, id_consultorio, fecha_cita, hora_cita, id_estatus, costo, linea_pago, fecha_registro) VALUES
  (1, 1, 12, 1, DATEADD(DAY, -14, @lunes), '09:00', 1, 900.00, 'LP-DEMO-0001', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -19, @lunes) AS DATETIME2(0)))),
  (2, 2, 16, 3, DATEADD(DAY, -14, @lunes), '10:00', 1, 750.00, 'LP-DEMO-0002', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -19, @lunes) AS DATETIME2(0)))),
  (3, 3, 20, 5, DATEADD(DAY, -13, @lunes), '09:30', 1, 800.00, 'LP-DEMO-0003', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -18, @lunes) AS DATETIME2(0)))),
  (4, 4, 24, 7, DATEADD(DAY, -13, @lunes), '11:00', 1, 450.00, 'LP-DEMO-0004', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -18, @lunes) AS DATETIME2(0)))),
  (5, 5, 28, 9, DATEADD(DAY, -12, @lunes), '08:30', 1, 950.00, 'LP-DEMO-0005', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -17, @lunes) AS DATETIME2(0)))),
  (6, 6, 32, 11, DATEADD(DAY, -12, @lunes), '12:00', 1, 600.00, 'LP-DEMO-0006', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -17, @lunes) AS DATETIME2(0)))),
  (7, 7, 36, 13, DATEADD(DAY, -11, @lunes), '10:30', 1, 700.00, 'LP-DEMO-0007', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -16, @lunes) AS DATETIME2(0)))),
  (8, 8, 40, 15, DATEADD(DAY, -11, @lunes), '09:00', 1, 1200.00, 'LP-DEMO-0008', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -16, @lunes) AS DATETIME2(0)))),
  (9, 9, 44, 18, DATEADD(DAY, -10, @lunes), '11:30', 1, 850.00, 'LP-DEMO-0009', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -15, @lunes) AS DATETIME2(0)))),
  (10, 10, 48, 20, DATEADD(DAY, -10, @lunes), '08:00', 1, 650.00, 'LP-DEMO-0010', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -15, @lunes) AS DATETIME2(0)))),
  (11, 11, 14, 2, DATEADD(DAY, -21, @lunes), '10:00', 1, 900.00, 'LP-DEMO-0011', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -26, @lunes) AS DATETIME2(0)))),
  (12, 12, 18, 4, DATEADD(DAY, -20, @lunes), '12:30', 1, 750.00, 'LP-DEMO-0012', DATEADD(HOUR, 10, CAST(DATEADD(DAY, -25, @lunes) AS DATETIME2(0)))),
  (13, 1, 13, 1, DATEADD(DAY, 8, @lunes), '15:00', 1, 900.00, 'LP-DEMO-0013', DATEADD(DAY, -1, @ahora)),
  (14, 2, 17, 3, DATEADD(DAY, 9, @lunes), '16:00', 1, 750.00, 'LP-DEMO-0014', DATEADD(DAY, -1, @ahora)),
  (15, 1, 21, 5, DATEADD(DAY, 7, @lunes), '15:30', 1, 800.00, 'LP-DEMO-0015', DATEADD(DAY, -1, @ahora)),
  (16, 3, 25, 7, DATEADD(DAY, 10, @lunes), '17:00', 1, 450.00, 'LP-DEMO-0016', DATEADD(DAY, -1, @ahora)),
  (17, 1, 29, 9, DATEADD(DAY, 15, @lunes), '14:30', 1, 950.00, 'LP-DEMO-0017', @ahora),
  (18, 4, 33, 11, DATEADD(DAY, 16, @lunes), '18:00', 1, 600.00, 'LP-DEMO-0018', @ahora);
SET IDENTITY_INSERT dbo.CITA OFF;

-- PAGO (15): una hora después de agendar
INSERT INTO dbo.PAGO (folio_cita, monto, fecha_pago)
SELECT folio_cita, costo, DATEADD(HOUR, 1, fecha_registro) FROM dbo.CITA WHERE folio_cita IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16);
UPDATE dbo.CITA SET id_estatus = 2 WHERE folio_cita IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 14, 15, 16);

-- Devoluciones del 100 %: cancelación del paciente con más de 48 h y cancelación del doctor
UPDATE dbo.PAGO SET porcentaje_devuelto = 100, monto_devuelto = monto, fecha_devolucion = @ahora WHERE folio_cita IN (13, 14);
UPDATE dbo.CITA SET id_estatus = 6 WHERE folio_cita IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10);
UPDATE dbo.CITA SET id_estatus = 7 WHERE folio_cita IN (11);
UPDATE dbo.CITA SET id_estatus = 3, fecha_cancelacion = DATEADD(HOUR, 8, fecha_registro) WHERE folio_cita IN (12);
UPDATE dbo.CITA SET id_estatus = 4, fecha_cancelacion = @ahora, motivo_cancelacion = N'El paciente ya no puede asistir.' WHERE folio_cita IN (13);
UPDATE dbo.CITA SET id_estatus = 5, fecha_cancelacion = @ahora, solicita_cancelacion = 1, motivo_cancelacion = N'El doctor asistirá a un congreso (aprobado por recepción).' WHERE folio_cita IN (14);

-- RECETA (10) y RECETA_DETALLE (14)
SET IDENTITY_INSERT dbo.RECETA ON;
INSERT INTO dbo.RECETA (folio_receta, folio_cita, fecha_emision, diagnostico, tratamiento, observaciones)
SELECT v.folio_receta, v.folio_cita,
       DATEADD(MINUTE, 25, DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), c.hora_cita), CAST(c.fecha_cita AS DATETIME2(0)))),
       v.diagnostico, v.tratamiento, v.observaciones
FROM (VALUES
  (1, 1, N'Hipertensión arterial sistémica estadio 1', N'Control de presión, dieta baja en sodio y actividad física.', N'Revisión en 4 semanas.'),
  (2, 2, N'Dermatitis atópica leve', N'Hidratación de piel y evitar irritantes.', NULL),
  (3, 3, N'Infección de vías urinarias no complicada', N'Antibiótico y abundantes líquidos.', N'Acudir si hay fiebre.'),
  (4, 4, N'Faringitis aguda', N'Reposo y líquidos.', NULL),
  (5, 5, N'Enfermedad renal crónica en vigilancia', N'Control de presión y dieta baja en proteínas.', N'Estudios de laboratorio en 3 meses.'),
  (6, 6, N'Sobrepeso', N'Plan de alimentación y actividad física.', NULL),
  (7, 7, N'Conjuntivitis alérgica', N'Compresas frías y antihistamínico.', NULL),
  (8, 8, N'Seguimiento postquimioterapia', N'Vigilancia y manejo de síntomas.', N'Cita de control en 2 semanas.'),
  (9, 9, N'Esguince de tobillo grado I', N'Reposo, hielo, compresión y elevación.', NULL),
  (10, 10, N'Asma infantil intermitente', N'Evitar desencadenantes.', N'Enseñar técnica de inhalación.')
) AS v(folio_receta, folio_cita, diagnostico, tratamiento, observaciones)
JOIN dbo.CITA c ON c.folio_cita = v.folio_cita;
SET IDENTITY_INSERT dbo.RECETA OFF;
INSERT INTO dbo.RECETA_DETALLE (folio_receta, numero_linea, id_medicamento, dosis, frecuencia, duracion, cantidad) VALUES
  (1, 1, 7, N'50 mg', N'Cada 24 h', N'30 días', 2),
  (2, 1, 4, N'10 mg', N'Cada 24 h', N'10 días', 1),
  (3, 1, 9, N'500 mg', N'Cada 12 h', N'7 días', 1),
  (3, 2, 1, N'500 mg', N'Cada 8 h si hay dolor', N'3 días', 1),
  (4, 1, 3, N'500 mg', N'Cada 8 h', N'7 días', 2),
  (4, 2, 1, N'500 mg', N'Cada 8 h', N'3 días', 1),
  (5, 1, 7, N'50 mg', N'Cada 24 h', N'30 días', 2),
  (6, 1, 6, N'850 mg', N'Cada 24 h', N'30 días', 2),
  (7, 1, 4, N'10 mg', N'Cada 24 h', N'7 días', 1),
  (8, 1, 5, N'20 mg', N'Cada 24 h', N'14 días', 1),
  (8, 2, 1, N'500 mg', N'Cada 8 h si hay dolor', N'5 días', 1),
  (9, 1, 10, N'250 mg', N'Cada 12 h', N'5 días', 1),
  (9, 2, 11, N'Aplicación local', N'Cada 8 h', N'7 días', 1),
  (10, 1, 8, N'2 disparos', N'Cada 6 h si hay tos', N'10 días', 1);

-- TICKET (10) y TICKET_DETALLE (15)
SET IDENTITY_INSERT dbo.TICKET ON;
INSERT INTO dbo.TICKET (folio_ticket, id_sucursal, nombre_cliente, fecha, estado, fecha_pago) VALUES
  (1, 1, N'Ana Sofía Ramírez Torres', DATEADD(HOUR, -200, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -200, @ahora))),
  (2, 1, N'Juan Carlos Ibarra', DATEADD(HOUR, -180, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -180, @ahora))),
  (3, 1, N'Diego Hernández Luna', DATEADD(HOUR, -160, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -160, @ahora))),
  (4, 2, N'Lucía Fernández', DATEADD(HOUR, -140, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -140, @ahora))),
  (5, 1, N'Mariana López Fuentes', DATEADD(HOUR, -120, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -120, @ahora))),
  (6, 1, N'Pedro Salas', DATEADD(HOUR, -100, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -100, @ahora))),
  (7, 2, N'José Luis Castro Mejía', DATEADD(HOUR, -80, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -80, @ahora))),
  (8, 1, N'Carmen Ruiz', DATEADD(HOUR, -60, @ahora), 'CANCELADO', NULL),
  (9, 1, N'Santiago Navarro Ibarra', DATEADD(HOUR, -40, @ahora), 'PAGADO', DATEADD(MINUTE, 10, DATEADD(HOUR, -40, @ahora))),
  (10, 1, N'Mateo Domínguez Cano', DATEADD(HOUR, -20, @ahora), 'ABIERTO', NULL);
SET IDENTITY_INSERT dbo.TICKET OFF;
INSERT INTO dbo.TICKET_DETALLE (folio_ticket, numero_linea, id_medicamento, id_servicio, folio_receta, cantidad, precio_unitario) VALUES
  (1, 1, 7, NULL, 1, 2, 140.00),
  (2, 1, NULL, 1, NULL, 1, 80.00),
  (2, 2, 1, NULL, NULL, 1, 35.00),
  (3, 1, 4, NULL, NULL, 1, 55.00),
  (4, 1, NULL, 2, NULL, 1, 150.00),
  (5, 1, 9, NULL, 3, 1, 135.00),
  (5, 2, 1, NULL, NULL, 1, 35.00),
  (6, 1, NULL, 4, NULL, 1, 350.00),
  (6, 2, NULL, 6, NULL, 1, 70.00),
  (7, 1, 3, NULL, 4, 2, 120.00),
  (8, 1, 2, NULL, NULL, 1, 48.00),
  (9, 1, 10, NULL, NULL, 1, 60.00),
  (9, 2, 11, NULL, NULL, 1, 85.00),
  (10, 1, 8, NULL, 10, 1, 160.00),
  (10, 2, NULL, 7, NULL, 1, 180.00);
UPDATE t SET total = x.suma FROM dbo.TICKET t JOIN (SELECT folio_ticket, SUM(subtotal) AS suma FROM dbo.TICKET_DETALLE GROUP BY folio_ticket) x ON x.folio_ticket = t.folio_ticket;

-- BITACORA_HISTORIAL_CITA: movimientos de usuarios sobre las citas de prueba
INSERT INTO dbo.BITACORA_HISTORIAL_CITA (usuario, perfil, maquina_ip, movimiento, folio_cita, fecha_cita, hora_cita, id_paciente, folio_receta, id_doctor, estatus_consulta, especialidad, consultorio, fecha_mov)
SELECT x.usuario, x.perfil, '127.0.0.1', x.movimiento, c.folio_cita, c.fecha_cita, c.hora_cita, c.id_paciente, x.folio_receta, c.id_doctor, x.estatus, es.nombre, co.numero, x.fecha_mov
FROM dbo.CITA c
JOIN dbo.DOCTOR d ON d.id_empleado = c.id_doctor
JOIN dbo.ESPECIALIDAD es ON es.id_especialidad = d.id_especialidad
JOIN dbo.CONSULTORIO co ON co.id_consultorio = c.id_consultorio
JOIN dbo.PACIENTE p ON p.id_paciente = c.id_paciente
JOIN dbo.USUARIO up ON up.id_usuario = p.id_usuario
JOIN dbo.EMPLEADO e ON e.id_empleado = c.id_doctor
JOIN dbo.USUARIO ud ON ud.id_usuario = e.id_usuario
LEFT JOIN dbo.PAGO pg ON pg.folio_cita = c.folio_cita
LEFT JOIN dbo.RECETA r ON r.folio_cita = c.folio_cita
CROSS APPLY (VALUES
   (up.correo, 'PACIENTE', 'AGENDAR', CAST(NULL AS INT), N'Agendada pendiente de pago', c.fecha_registro, 1),
   (up.correo, 'PACIENTE', 'PAGAR', NULL, N'Pagada pendiente por atender', pg.fecha_pago, CASE WHEN pg.id_pago IS NULL THEN 0 ELSE 1 END),
   (ud.correo, 'DOCTOR', 'ATENDER', NULL, N'Atendida', DATEADD(MINUTE, 20, DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), c.hora_cita), CAST(c.fecha_cita AS DATETIME2(0)))), CASE WHEN c.id_estatus = 6 THEN 1 ELSE 0 END),
   (ud.correo, 'DOCTOR', 'RECETA', r.folio_receta, N'Atendida', r.fecha_emision, CASE WHEN r.folio_receta IS NULL THEN 0 ELSE 1 END),
   ('recepcion01@lindavista.mx', 'RECEPCIONISTA', 'NO_ACUDIO', NULL, N'No acudió', DATEADD(MINUTE, 20, DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), c.hora_cita), CAST(c.fecha_cita AS DATETIME2(0)))), CASE WHEN c.id_estatus = 7 THEN 1 ELSE 0 END),
   (up.correo, 'PACIENTE', 'CANCELAR', NULL, N'Cancelada por paciente', c.fecha_cancelacion, CASE WHEN c.id_estatus = 4 THEN 1 ELSE 0 END),
   ('recepcion01@lindavista.mx', 'RECEPCIONISTA', 'CANCELAR', NULL, N'Cancelada por doctor', c.fecha_cancelacion, CASE WHEN c.id_estatus = 5 THEN 1 ELSE 0 END)
) AS x(usuario, perfil, movimiento, folio_receta, estatus, fecha_mov, aplica)
WHERE x.aplica = 1;

COMMIT TRANSACTION;
GO

-- Comprobación: registros por tabla
SELECT 'USUARIO' AS tabla, COUNT(*) AS registros FROM dbo.USUARIO
UNION ALL SELECT 'PACIENTE' AS tabla, COUNT(*) AS registros FROM dbo.PACIENTE
UNION ALL SELECT 'EMPLEADO' AS tabla, COUNT(*) AS registros FROM dbo.EMPLEADO
UNION ALL SELECT 'DOCTOR' AS tabla, COUNT(*) AS registros FROM dbo.DOCTOR
UNION ALL SELECT 'SUCURSAL' AS tabla, COUNT(*) AS registros FROM dbo.SUCURSAL
UNION ALL SELECT 'EDIFICIO' AS tabla, COUNT(*) AS registros FROM dbo.EDIFICIO
UNION ALL SELECT 'PISO' AS tabla, COUNT(*) AS registros FROM dbo.PISO
UNION ALL SELECT 'CONSULTORIO' AS tabla, COUNT(*) AS registros FROM dbo.CONSULTORIO
UNION ALL SELECT 'ESPECIALIDAD' AS tabla, COUNT(*) AS registros FROM dbo.ESPECIALIDAD
UNION ALL SELECT 'SERVICIO' AS tabla, COUNT(*) AS registros FROM dbo.SERVICIO
UNION ALL SELECT 'ESTATUS_CITA' AS tabla, COUNT(*) AS registros FROM dbo.ESTATUS_CITA
UNION ALL SELECT 'CITA' AS tabla, COUNT(*) AS registros FROM dbo.CITA
UNION ALL SELECT 'PAGO' AS tabla, COUNT(*) AS registros FROM dbo.PAGO
UNION ALL SELECT 'HISTORIAL_MEDICO' AS tabla, COUNT(*) AS registros FROM dbo.HISTORIAL_MEDICO
UNION ALL SELECT 'ALERGIA' AS tabla, COUNT(*) AS registros FROM dbo.ALERGIA
UNION ALL SELECT 'PADECIMIENTO' AS tabla, COUNT(*) AS registros FROM dbo.PADECIMIENTO
UNION ALL SELECT 'RECETA' AS tabla, COUNT(*) AS registros FROM dbo.RECETA
UNION ALL SELECT 'RECETA_DETALLE' AS tabla, COUNT(*) AS registros FROM dbo.RECETA_DETALLE
UNION ALL SELECT 'MEDICAMENTO' AS tabla, COUNT(*) AS registros FROM dbo.MEDICAMENTO
UNION ALL SELECT 'INVENTARIO' AS tabla, COUNT(*) AS registros FROM dbo.INVENTARIO
UNION ALL SELECT 'TICKET' AS tabla, COUNT(*) AS registros FROM dbo.TICKET
UNION ALL SELECT 'TICKET_DETALLE' AS tabla, COUNT(*) AS registros FROM dbo.TICKET_DETALLE
UNION ALL SELECT 'BITACORA_ESTATUS_CITA' AS tabla, COUNT(*) AS registros FROM dbo.BITACORA_ESTATUS_CITA
UNION ALL SELECT 'BITACORA_HISTORIAL_CITA' AS tabla, COUNT(*) AS registros FROM dbo.BITACORA_HISTORIAL_CITA
ORDER BY tabla;
GO
PRINT N'03_datos.sql terminado.';
GO
