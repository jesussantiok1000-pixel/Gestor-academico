// Sesiones del lado del servidor: el navegador guarda un token aleatorio en una cookie
// HttpOnly y la base solo conoce su SHA-256. Cerrar sesión o desactivar la cuenta
// invalida el acceso de inmediato.
const { createHash, randomBytes } = require('node:crypto');
const db = require('../../../database/client');

const production = process.env.NODE_ENV === 'production';
const COOKIE = production ? '__Host-aula' : 'aula_sesion';
const HOURS = 8;

const hashToken = (token) => createHash('sha256').update(token).digest('hex');

function readToken(req) {
  for (const part of String(req.get('Cookie') || '').split(';')) {
    const [name, ...value] = part.trim().split('=');
    if (name === COOKIE) return value.join('=');
  }
  return null;
}

function clientIp(req) {
  return String(req.ip || req.socket?.remoteAddress || '').slice(0, 45);
}

async function start(req, res, userId) {
  const token = randomBytes(32).toString('base64url');
  await db.call('sp_crear_sesion', [userId, hashToken(token), HOURS, clientIp(req), String(req.get('User-Agent') || '')]);
  res.cookie(COOKIE, token, {
    httpOnly: true, sameSite: 'strict', secure: production, path: '/', maxAge: HOURS * 3600 * 1000,
  });
  return token;
}

async function load(req) {
  const token = readToken(req);
  if (!token || token.length > 100) return null;
  const [[user]] = await db.call('sp_validar_sesion', [hashToken(token)]);
  return user ? { ...user, sesion: hashToken(token) } : null;
}

async function end(req, res) {
  const token = readToken(req);
  if (token && token.length <= 100) await db.call('sp_cerrar_sesion', [hashToken(token)]);
  res.clearCookie(COOKIE, { httpOnly: true, sameSite: 'strict', secure: production, path: '/' });
}

// Limitador en memoria por IP para el inicio de sesión: 20 intentos FALLIDOS cada 15 minutos.
// Los accesos correctos no consumen cupo (un aula detrás de una misma IP puede ingresar a la vez)
// ni lo reinician (una cuenta válida propia no sirve para seguir probando claves ajenas).
const LIMIT = 20;
const WINDOW = 15 * 60 * 1000;
const failures = new Map();

function allowLogin(req) {
  const entry = failures.get(clientIp(req));
  return !entry || entry.reset < Date.now() || entry.count < LIMIT;
}

function loginFailed(req) {
  const now = Date.now();
  const key = clientIp(req);
  const entry = failures.get(key);
  if (entry && entry.reset >= now) {
    entry.count += 1;
    return;
  }
  if (failures.size > 5000) {
    for (const [ip, item] of failures) if (item.reset < now) failures.delete(ip);
    if (failures.size > 5000) failures.clear();
  }
  failures.set(key, { count: 1, reset: now + WINDOW });
}

module.exports = { allowLogin, clientIp, end, load, loginFailed, start };
