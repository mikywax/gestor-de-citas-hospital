// Capa de acceso a datos: única parte de la aplicación que habla con SQL Server.
// Todas las consultas usan parámetros (nunca se concatena texto del usuario en el SQL).
const sql = require('mssql');
const config = require('./config.json');

const dbConfig = {
  server: config.server,
  port: config.port,
  database: config.database,
  user: config.user,
  password: config.password,
  options: {
    encrypt: config.encrypt ?? false,
    trustServerCertificate: true,
    instanceName: config.instanceName || undefined,
  },
  pool: { max: 10, min: 0, idleTimeoutMillis: 30000 },
};
if (dbConfig.options.instanceName) delete dbConfig.port; // con instancia con nombre, el puerto lo resuelve SQL Server Browser

let poolPromise = null;
function getPool() {
  if (!poolPromise) {
    poolPromise = new sql.ConnectionPool(dbConfig).connect().catch(err => { poolPromise = null; throw err; });
  }
  return poolPromise;
}
async function request() { return (await getPool()).request(); }

// Prueba de conexión: se usa al arrancar el servidor y en /api/salud
async function probarConexion() {
  const r = await (await request()).query('SELECT @@SERVERNAME AS servidor, DB_NAME() AS base, SYSDATETIME() AS hora');
  return r.recordset[0];
}

// ----------------------------------------------------------------- acceso
async function login(correo, contrasena) {
  const r = await (await request())
    .input('correo', sql.VarChar(100), correo)
    .input('contrasena', sql.NVarChar(100), contrasena)
    .execute('dbo.sp_Login');
  return r.recordset[0] || null;
}

async function registrarPaciente(d) {
  const r = await (await request())
    .input('correo', sql.VarChar(100), d.correo)
    .input('contrasena', sql.NVarChar(100), d.contrasena)
    .input('nombre', sql.NVarChar(60), d.nombre)
    .input('apellido_paterno', sql.NVarChar(50), d.apellido_paterno)
    .input('apellido_materno', sql.NVarChar(50), d.apellido_materno || null)
    .input('fecha_nacimiento', sql.VarChar(10), d.fecha_nacimiento)
    .input('sexo', sql.Char(1), d.sexo)
    .input('curp', sql.Char(18), d.curp)
    .input('telefono', sql.VarChar(10), d.telefono)
    .input('contacto_emergencia_nombre', sql.NVarChar(100), d.contacto_emergencia_nombre)
    .input('contacto_emergencia_tel', sql.VarChar(10), d.contacto_emergencia_tel)
    .execute('dbo.sp_RegistrarPaciente');
  return r.recordset[0].id_paciente;
}

async function datosPaciente(idPaciente) {
  const r = await (await request())
    .input('id', sql.Int, idPaciente)
    .query(`SELECT p.id_paciente, p.nombre, p.apellido_paterno, p.apellido_materno,
                   CONVERT(CHAR(10), p.fecha_nacimiento, 23) AS fecha_nacimiento,
                   dbo.fn_Edad(p.fecha_nacimiento) AS edad, p.sexo, p.curp, p.telefono,
                   p.contacto_emergencia_nombre, p.contacto_emergencia_tel, u.correo
            FROM dbo.PACIENTE p JOIN dbo.USUARIO u ON u.id_usuario = p.id_usuario
            WHERE p.id_paciente = @id`);
  return r.recordset[0] || null;
}

// ----------------------------------------------------------------- agendar
async function especialidades() {
  const r = await (await request()).query(
    `SELECT id_especialidad, especialidad AS nombre, costo, COUNT(*) AS doctores
     FROM dbo.vw_DoctoresActivos
     GROUP BY id_especialidad, especialidad, costo
     ORDER BY especialidad`);
  return r.recordset;
}

async function doctores(idEspecialidad) {
  const r = await (await request())
    .input('esp', sql.Int, idEspecialidad)
    .query(`SELECT id_doctor, doctor, especialidad, costo, sucursal, consultorio,
                   CONVERT(CHAR(5), hora_entrada, 108) AS hora_entrada,
                   CONVERT(CHAR(5), hora_salida, 108) AS hora_salida
            FROM dbo.vw_DoctoresActivos
            WHERE id_especialidad = @esp
            ORDER BY doctor`);
  return r.recordset;
}

async function tieneCitaPendienteConDoctor(idPaciente, idDoctor) {
  const r = await (await request())
    .input('p', sql.Int, idPaciente)
    .input('d', sql.Int, idDoctor)
    .query(`EXEC dbo.sp_ExpirarCitas;
            SELECT COUNT(*) AS n FROM dbo.CITA
            WHERE id_paciente = @p AND id_doctor = @d AND id_estatus IN (1, 2)`);
  return r.recordset[0].n > 0;
}

async function fechasDisponibles(idDoctor, idPaciente) {
  const r = await (await request())
    .input('id_doctor', sql.Int, idDoctor)
    .input('id_paciente', sql.Int, idPaciente)
    .execute('dbo.sp_FechasDisponibles');
  return r.recordset.map(x => ({ fecha: toISODate(x.fecha), horarios_libres: x.horarios_libres }));
}

// Ventana de agendamiento (RN-01) con la hora de SQL Server: desde ahora + 48 h hasta ahora + 3 meses
async function ventanaAgenda() {
  const r = await (await request()).query(
    `SELECT CONVERT(CHAR(16), DATEADD(HOUR, 48, SYSDATETIME()), 120) AS desde,
            CONVERT(CHAR(16), DATEADD(MONTH, 3, SYSDATETIME()), 120) AS hasta`);
  return r.recordset[0];
}

async function horariosDisponibles(idDoctor, fecha, idPaciente) {
  const r = await (await request())
    .input('d', sql.Int, idDoctor)
    .input('f', sql.VarChar(10), fecha)
    .input('p', sql.Int, idPaciente)
    .query(`SELECT CONVERT(CHAR(5), hora, 108) AS hora
            FROM dbo.fn_HorariosDisponibles(@d, @f, @p)
            ORDER BY hora`);
  return r.recordset.map(x => x.hora);
}

async function agendarCita({ idPaciente, idDoctor, fecha, hora, usuario, ip }) {
  const r = await (await request())
    .input('id_paciente', sql.Int, idPaciente)
    .input('id_doctor', sql.Int, idDoctor)
    .input('fecha', sql.VarChar(10), fecha)
    .input('hora', sql.VarChar(8), hora)
    .input('usuario', sql.VarChar(100), usuario)
    .input('perfil', sql.VarChar(15), 'PACIENTE')
    .input('maquina_ip', sql.VarChar(45), ip)
    .execute('dbo.sp_AgendarCita');
  return r.recordset[0].folio_cita;
}

// ----------------------------------------------------------------- citas del paciente
const COLUMNAS_CITA = `
  folio_cita, paciente, CONVERT(CHAR(10), fecha_cita, 23) AS fecha,
  CONVERT(CHAR(5), hora_cita, 108) AS hora, CONVERT(CHAR(5), hora_fin, 108) AS hora_fin,
  doctor, especialidad, consultorio, piso, edificio, sucursal, ubicacion, costo, linea_pago,
  CONVERT(CHAR(16), limite_pago, 120) AS limite_pago, CONVERT(CHAR(16), fecha_pago, 120) AS fecha_pago,
  id_estatus, estatus, porcentaje_devuelto, monto_devuelto,
  CASE WHEN DATEADD(SECOND, DATEDIFF(SECOND, CAST('00:00:00' AS TIME(0)), hora_cita),
                    CAST(fecha_cita AS DATETIME2(0))) > SYSDATETIME() THEN 1 ELSE 0 END AS es_futura`;

async function historialCitas(idPaciente, { desde, hasta, estatus }) {
  const r = await (await request())
    .input('p', sql.Int, idPaciente)
    .input('desde', sql.VarChar(10), desde || null)
    .input('hasta', sql.VarChar(10), hasta || null)
    .input('estatus', sql.TinyInt, estatus || null)
    .query(`EXEC dbo.sp_ExpirarCitas;
            SELECT ${COLUMNAS_CITA}
            FROM dbo.vw_DetalleCita
            WHERE id_paciente = @p
              AND (@desde IS NULL OR fecha_cita >= @desde)
              AND (@hasta IS NULL OR fecha_cita <= @hasta)
              AND (@estatus IS NULL OR id_estatus = @estatus)
            ORDER BY fecha_cita DESC, hora_cita DESC`);
  return r.recordset;
}

async function comprobante(folio, idPaciente) {
  const r = await (await request())
    .input('f', sql.Int, folio)
    .input('p', sql.Int, idPaciente)
    .query(`EXEC dbo.sp_ExpirarCitas;
            SELECT ${COLUMNAS_CITA} FROM dbo.vw_DetalleCita WHERE folio_cita = @f AND id_paciente = @p`);
  return r.recordset[0] || null;
}

async function estatusCita() {
  const r = await (await request()).query('SELECT id_estatus, nombre FROM dbo.ESTATUS_CITA ORDER BY id_estatus');
  return r.recordset;
}

async function pagarCita(folio, idPaciente, usuario, ip) {
  await (await request())
    .input('folio_cita', sql.Int, folio)
    .input('id_paciente', sql.Int, idPaciente)
    .input('usuario', sql.VarChar(100), usuario)
    .input('perfil', sql.VarChar(15), 'PACIENTE')
    .input('maquina_ip', sql.VarChar(45), ip)
    .execute('dbo.sp_PagarCita');
}

async function vistaPreviaCancelacion(folio, idPaciente) {
  const r = await (await request())
    .input('folio_cita', sql.Int, folio)
    .input('id_paciente', sql.Int, idPaciente)
    .execute('dbo.sp_VistaPreviaCancelacion');
  return r.recordset[0] || null;
}

async function cancelarCita(folio, idPaciente, usuario, ip) {
  const r = await (await request())
    .input('folio_cita', sql.Int, folio)
    .input('id_paciente', sql.Int, idPaciente)
    .input('usuario', sql.VarChar(100), usuario)
    .input('perfil', sql.VarChar(15), 'PACIENTE')
    .input('maquina_ip', sql.VarChar(45), ip)
    .execute('dbo.sp_CancelarCitaPaciente');
  return r.recordset[0];
}

// El driver devuelve las columnas DATE como objetos Date en UTC: se pasan a 'aaaa-mm-dd'.
function toISODate(v) {
  if (typeof v === 'string') return v.slice(0, 10);
  return v.toISOString().slice(0, 10);
}

module.exports = {
  probarConexion, login, registrarPaciente, datosPaciente, especialidades, doctores,
  tieneCitaPendienteConDoctor, fechasDisponibles, ventanaAgenda, horariosDisponibles, agendarCita,
  historialCitas, comprobante, estatusCita, pagarCita, vistaPreviaCancelacion, cancelarCita,
};

// Ampliación de perfiles: escrituras mediante procedimientos almacenados.
async function consultaPersonal(q, id) { const r=await request(); if(id!==undefined)r.input('id',sql.Int,id); return (await r.query(q)).recordset; }
async function ejecutarPersonal(proc, datos) { const r=await request(); for(const [k,v] of Object.entries(datos)){if(["actor","empleado","folio","sucursal","especialidad","consultorio"].includes(k))r.input(k,sql.Int,v);else if(k==="activo")r.input(k,sql.Bit,v);else r.input(k,sql.NVarChar(200),v);} return (await r.execute('dbo.'+proc)).recordset?.[0] || {ok:true}; }
Object.assign(module.exports,{
 cuentaActiva:async id=>Boolean((await consultaPersonal('SELECT id_usuario FROM dbo.USUARIO WHERE activo=1 AND id_usuario=@id',id)).length),
 catalogos:async()=>({sucursales:await consultaPersonal('SELECT id_sucursal,nombre FROM dbo.SUCURSAL WHERE activa=1'),especialidades:await consultaPersonal('SELECT id_especialidad,nombre FROM dbo.ESPECIALIDAD WHERE activa=1'),consultorios:await consultaPersonal('SELECT c.id_consultorio,c.numero,e.id_sucursal,e.nombre AS edificio,p.numero AS piso FROM dbo.CONSULTORIO c JOIN dbo.PISO p ON p.id_piso=c.id_piso JOIN dbo.EDIFICIO e ON e.id_edificio=p.id_edificio WHERE c.activo=1')}),
 personal:()=>consultaPersonal('SELECT e.id_empleado,e.numero_empleado,e.nombre,e.apellido_paterno,e.puesto,e.activo,s.nombre AS sucursal FROM dbo.EMPLEADO e JOIN dbo.SUCURSAL s ON s.id_sucursal=e.id_sucursal WHERE e.puesto IN (\'DOCTOR\',\'RECEPCIONISTA\') ORDER BY e.nombre'),
 altaPersonal:(actor,d)=>ejecutarPersonal('sp_AltaPersonal',{actor,rol:d.rol,correo:d.correo,contrasena:d.contrasena,numero:d.numero,nombre:d.nombre,apellido:d.apellido,materno:d.materno||null,curp:d.curp,telefono:d.telefono,sucursal:Number(d.sucursal),cedula:d.cedula||null,especialidad:Number(d.especialidad)||null,consultorio:Number(d.consultorio)||null,entrada:d.entrada||null,salida:d.salida||null}),
 estadoPersonal:(actor,empleado,activo)=>ejecutarPersonal('sp_EstadoPersonal',{actor,empleado,activo}),
 agendaPersonal:async id=>{await (await request()).execute('dbo.sp_ExpirarCitas');return consultaPersonal('SELECT '+COLUMNAS_CITA+' FROM dbo.vw_DetalleCita '+(id===undefined?'':'WHERE id_doctor=@id')+' ORDER BY fecha_cita DESC,hora_cita DESC',id);},
 accionDoctor:(actor,folio,accion,ip)=>ejecutarPersonal('sp_AccionDoctor',{actor,folio,accion,ip})
});
