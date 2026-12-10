// Servidor web del Centro Médico Lindavista (Node.js, sin frameworks).
// Sirve las páginas de /public y una API JSON en /api que llama a SQL Server mediante db.js.
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const db = require('./db');

const PUBLIC = path.join(__dirname, 'public');
const PORT = Number(process.env.PORT) || 3000;
const SESSION_MINUTES = 60;
const sessions = new Map(); // sid -> { user, expires }

// ------------------------------------------------------------------ utilidades HTTP
function send(res, status, body, headers = {}) {
  const data = typeof body === 'string' ? body : JSON.stringify(body);
  res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8', ...headers });
  res.end(data);
}
function readJson(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', c => { raw += c; if (raw.length > 1e5) reject(new Error('Cuerpo demasiado grande')); });
    req.on('end', () => { try { resolve(raw ? JSON.parse(raw) : {}); } catch { reject(new Error('JSON inválido')); } });
    req.on('error', reject);
  });
}
function cookies(req) {
  return Object.fromEntries((req.headers.cookie || '').split(';').map(c => c.trim().split('=')).filter(p => p[0]));
}
function sessionOf(req) {
  const sid = cookies(req).sid;
  const s = sid && sessions.get(sid);
  if (!s) return null;
  if (s.expires < Date.now()) { sessions.delete(sid); return null; }
  s.expires = Date.now() + SESSION_MINUTES * 60000;
  return s;
}
function clientIp(req) {
  return (req.socket.remoteAddress || '').replace('::ffff:', '').slice(0, 45) || null;
}
class HttpError extends Error { constructor(status, message) { super(message); this.status = status; } }
const isDate = s => typeof s === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(s);
const isHour = s => typeof s === 'string' && /^\d{2}:\d{2}$/.test(s);
const toInt = v => { const n = Number(v); if (!Number.isInteger(n) || n <= 0) throw new HttpError(400, 'Dato inválido.'); return n; };

// Solo pacientes en esta entrega (los demás perfiles ven un panel informativo)
function paciente(s) {
  if (!s) throw new HttpError(401, 'Tu sesión terminó. Inicia sesión de nuevo.');
  if (s.user.rol !== 'PACIENTE') throw new HttpError(403, 'Esta función es solo para pacientes.');
  return s.user;
}

// ------------------------------------------------------------------ API
const routes = [];
const route = (method, pattern, handler) => routes.push({ method, pattern, handler });

route('GET', '/api/salud', async () => ({ ok: true, ...(await db.probarConexion()) }));

route('POST', '/api/login', async ({ body, res }) => {
  const { correo, contrasena } = body;
  if (!correo || !contrasena) throw new HttpError(400, 'Escribe tu correo y tu contraseña.');
  const u = await db.login(String(correo), String(contrasena));
  if (!u) throw new HttpError(401, 'Correo o contraseña incorrectos.'); // mensaje genérico (RNF05)
  const sid = crypto.randomBytes(24).toString('hex');
  sessions.set(sid, { user: u, expires: Date.now() + SESSION_MINUTES * 60000 });
  res.setHeader('Set-Cookie', `sid=${sid}; HttpOnly; SameSite=Lax; Path=/; Max-Age=${SESSION_MINUTES * 60}`);
  return { rol: u.rol, nombre: u.nombre };
});

route('POST', '/api/logout', async ({ req, res }) => {
  const sid = cookies(req).sid; if (sid) sessions.delete(sid);
  res.setHeader('Set-Cookie', 'sid=; HttpOnly; SameSite=Lax; Path=/; Max-Age=0');
  return { ok: true };
});

route('POST', '/api/registro', async ({ body }) => {
  const campos = ['correo', 'contrasena', 'nombre', 'apellido_paterno', 'fecha_nacimiento', 'sexo', 'curp', 'telefono',
    'contacto_emergencia_nombre', 'contacto_emergencia_tel'];
  for (const c of campos) if (!body[c] || !String(body[c]).trim()) throw new HttpError(400, 'Completa todos los campos obligatorios.');
  if (!isDate(body.fecha_nacimiento)) throw new HttpError(400, 'La fecha de nacimiento no es válida.');
  const id = await db.registrarPaciente({ ...body, curp: String(body.curp).toUpperCase() });
  return { ok: true, id_paciente: id };
});

route('GET', '/api/me', async ({ session }) => {
  if (!session) throw new HttpError(401, 'Sin sesión.');
  const u = session.user;
  const datos = u.rol === 'PACIENTE' ? await db.datosPaciente(u.id_paciente) : null;
  return { rol: u.rol, nombre: u.nombre, correo: u.correo, datos };
});

route('GET', '/api/estatus', async () => db.estatusCita());

route('GET', '/api/especialidades', async ({ session }) => { paciente(session); return db.especialidades(); });

route('GET', '/api/doctores', async ({ session, query }) => {
  paciente(session); return db.doctores(toInt(query.get('especialidad')));
});

route('GET', '/api/fechas', async ({ session, query }) => {
  const u = paciente(session); const idDoctor = toInt(query.get('doctor'));
  // RN-05: se avisa desde que elige al doctor (sp_AgendarCita lo vuelve a validar)
  if (await db.tieneCitaPendienteConDoctor(u.id_paciente, idDoctor))
    throw new HttpError(400, 'Ya tienes una cita pendiente con este doctor.');
  const [ventana, fechas] = await Promise.all([db.ventanaAgenda(), db.fechasDisponibles(idDoctor, u.id_paciente)]);
  return { ...ventana, fechas };
});

route('GET', '/api/horarios', async ({ session, query }) => {
  const u = paciente(session); const fecha = query.get('fecha');
  if (!isDate(fecha)) throw new HttpError(400, 'Fecha inválida.');
  return db.horariosDisponibles(toInt(query.get('doctor')), fecha, u.id_paciente);
});

route('POST', '/api/citas', async ({ session, body, req }) => {
  const u = paciente(session);
  if (!isDate(body.fecha) || !isHour(body.hora)) throw new HttpError(400, 'Debes elegir una fecha y un horario.');
  const folio = await db.agendarCita({ idPaciente: u.id_paciente, idDoctor: toInt(body.id_doctor), fecha: body.fecha,
    hora: body.hora, usuario: u.correo, ip: clientIp(req) });
  return { folio_cita: folio };
});

route('GET', '/api/citas', async ({ session, query }) => {
  const u = paciente(session);
  const desde = query.get('desde') || null, hasta = query.get('hasta') || null, est = query.get('estatus') || null;
  if ((desde && !isDate(desde)) || (hasta && !isDate(hasta))) throw new HttpError(400, 'Fechas de filtro inválidas.');
  return db.historialCitas(u.id_paciente, { desde, hasta, estatus: est ? toInt(est) : null });
});

route('GET', /^\/api\/citas\/(\d+)$/, async ({ session, params }) => {
  const u = paciente(session);
  const c = await db.comprobante(toInt(params[0]), u.id_paciente);
  if (!c) throw new HttpError(404, 'La cita no existe.');
  return c;
});

route('POST', /^\/api\/citas\/(\d+)\/pagar$/, async ({ session, params, req }) => {
  const u = paciente(session);
  await db.pagarCita(toInt(params[0]), u.id_paciente, u.correo, clientIp(req));
  return { ok: true };
});

route('GET', /^\/api\/citas\/(\d+)\/cancelacion$/, async ({ session, params }) => {
  const u = paciente(session);
  const v = await db.vistaPreviaCancelacion(toInt(params[0]), u.id_paciente);
  if (!v) throw new HttpError(404, 'La cita no existe.');
  return v;
});

route('POST', /^\/api\/citas\/(\d+)\/cancelar$/, async ({ session, params, req }) => {
  const u = paciente(session);
  return db.cancelarCita(toInt(params[0]), u.id_paciente, u.correo, clientIp(req));
});

// Ampliación: autorización basada en la sesión, nunca en el rol enviado por el navegador.
function empleado(session, roles) {
  if (!session) throw new HttpError(401, 'Sin sesión.');
  if (!roles.includes(session.user.rol) || !session.user.id_empleado) throw new HttpError(403, 'Operación no autorizada.');
  return session.user;
}
const gestores=['ADMIN','RECEPCIONISTA'];
route('GET','/api/personal/catalogos',async ({session})=>{empleado(session,gestores);return db.catalogos();});
route('GET','/api/personal',async ({session})=>{empleado(session,gestores);return db.personal();});
route('POST','/api/personal',async ({session,body})=>{
 const u=empleado(session,gestores);
 const limits={correo:100,contrasena:100,numero:10,nombre:60,apellido:50,curp:18,telefono:10};
 for(const [k,n] of Object.entries(limits))if(typeof body[k]!=='string'||!body[k].trim()||body[k].length>n)throw new HttpError(400,'Campo inválido: '+k);
 if(!gestores.includes(u.rol)||!['DOCTOR','RECEPCIONISTA'].includes(body.rol)||!/^\d{10}$/.test(body.telefono)||body.curp.length!==18)throw new HttpError(400,'Datos inválidos.');
 toInt(body.sucursal);
 if(body.materno && (typeof body.materno!=='string'||body.materno.length>50))throw new HttpError(400,'Apellido inválido.');
 if(body.rol==='DOCTOR'){toInt(body.especialidad);toInt(body.consultorio);if(typeof body.cedula!=='string'||!body.cedula.trim()||body.cedula.length>10||!isHour(body.entrada)||!isHour(body.salida))throw new HttpError(400,'Datos médicos inválidos.');}
 else {for(const k of ['cedula','especialidad','consultorio','entrada','salida'])delete body[k];}
 return db.altaPersonal(u.id_empleado,body);
});
route('POST',/^\/api\/personal\/(\d+)\/estado$/,async ({session,params,body})=>{const u=empleado(session,['ADMIN']);if(typeof body.activo!=='boolean')throw new HttpError(400,'Estado inválido.');return db.estadoPersonal(u.id_empleado,toInt(params[0]),body.activo);});
route('GET','/api/agenda',async ({session})=>{const u=empleado(session,['ADMIN','RECEPCIONISTA','DOCTOR']);return db.agendaPersonal(u.rol==='DOCTOR'?u.id_empleado:undefined);});
route('POST',/^\/api\/agenda\/(\d+)\/(cancelar|atender)$/,async ({session,params,req})=>{const u=empleado(session,['DOCTOR']);return db.accionDoctor(u.id_empleado,toInt(params[0]),params[1].toUpperCase(),clientIp(req));});

// ------------------------------------------------------------------ archivos estáticos
const MIME = { '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.png': 'image/png', '.svg': 'image/svg+xml', '.ico': 'image/x-icon' };
function serveStatic(req, res, pathname) {
  const rel = pathname === '/' ? 'index.html' : decodeURIComponent(pathname).replace(/^\/+/, '');
  const file = path.normalize(path.join(PUBLIC, rel));
  if (!file.startsWith(PUBLIC)) return send(res, 403, { error: 'Prohibido' });
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' }); return res.end('No encontrado'); }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(file)] || 'application/octet-stream' });
    res.end(data);
  });
}

// ------------------------------------------------------------------ manejo de errores
// Los THROW 50000-50099 de los procedimientos son mensajes de negocio para el usuario.
function sqlErrorNumber(err) {
  return err.number ?? err.originalError?.number ?? err.originalError?.info?.number ?? err.precedingErrors?.[0]?.number;
}

async function handle(req, res) {
  const url = new URL(req.url, 'http://localhost');
  if (!url.pathname.startsWith('/api/')) return serveStatic(req, res, url.pathname);

  const r = routes.find(x => x.method === req.method &&
    (typeof x.pattern === 'string' ? x.pattern === url.pathname : x.pattern.test(url.pathname)));
  if (!r) return send(res, 404, { error: 'Ruta no encontrada.' });
  try {
    const params = typeof r.pattern === 'string' ? [] : url.pathname.match(r.pattern).slice(1);
    const body = req.method === 'POST' ? await readJson(req) : {};
    let session = sessionOf(req);
    if(session && !await db.cuentaActiva(session.user.id_usuario)){sessions.delete(cookies(req).sid);session=null;}
    const result = await r.handler({ req, res, body, params, query: url.searchParams, session });
    send(res, 200, result);
  } catch (err) {
    const num = sqlErrorNumber(err);
    if (err instanceof HttpError) return send(res, err.status, { error: err.message });
    if (num >= 50000 && num < 50100) return send(res, 400, { error: err.message, codigo: num });
    if (err.code === 'ESOCKET' || err.code === 'ELOGIN' || err.code === 'ETIMEOUT')
      { console.error('[BD]', err.message); return send(res, 503, { error: 'No hay conexión con la base de datos.' }); }
    console.error('[ERROR]', err);
    send(res, 500, { error: 'Ocurrió un error inesperado. Intenta de nuevo.' });
  }
}

function start(port = PORT) {
  const server = http.createServer((req, res) => { handle(req, res).catch(e => { console.error(e); send(res, 500, { error: 'Error interno' }); }); });
  return new Promise(resolve => server.listen(port, async () => {
    console.log(`Centro Médico Lindavista en http://localhost:${port}`);
    try { const s = await db.probarConexion(); console.log(`Conectado a SQL Server: ${s.servidor} · base ${s.base}`); }
    catch (e) { console.error('No se pudo conectar a SQL Server:', e.message, '\nRevisa config.json y el README.'); }
    resolve(server);
  }));
}

if (require.main === module) start();
module.exports = { start };
