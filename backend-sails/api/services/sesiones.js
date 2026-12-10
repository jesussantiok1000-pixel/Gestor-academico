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

// Bloqueo por pareja IP + cuenta: 5 fallos seguidos contra la misma cuenta desde la misma IP
// bloquean solo a esa IP durante 15 minutos. La cuenta sigue disponible para su dueño desde otro
// equipo, así que un tercero no puede dejarla fuera con intentos repetidos.
const PAIR_LIMIT = 5;
const pairFailures = new Map();
const pairKey = (req, user) => `${clientIp(req)}|${String(user).toLowerCase().slice(0, 150)}`;

function pairBlocked(req, user) {
  const entry = pairFailures.get(pairKey(req, user));
  return Boolean(entry && entry.reset >= Date.now() && entry.count >= PAIR_LIMIT);
}

function pairFailed(req, user) {
  const now = Date.now();
  const key = pairKey(req, user);
  const entry = pairFailures.get(key);
  if (entry && entry.reset >= now) {
    entry.count += 1;
    return;
  }
  if (pairFailures.size > 5000) {
    for (const [item, value] of pairFailures) if (value.reset < now) pairFailures.delete(item);
    if (pairFailures.size > 5000) pairFailures.clear();
  }
  pairFailures.set(key, { count: 1, reset: now + WINDOW });
}

function pairCleared(req, user) {
  pairFailures.delete(pairKey(req, user));
}

module.exports = { allowLogin, clientIp, end, load, loginFailed, pairBlocked, pairCleared, pairFailed, start };
