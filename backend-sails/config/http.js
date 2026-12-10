const path = require('node:path');
const express = require('express');
const helmet = require('helmet');
const sessions = require('../api/services/sesiones');

const production = process.env.NODE_ENV === 'production';

// Carga el usuario de la sesión (si la hay) en req.usuario. No rechaza: eso lo hacen
// las políticas de cada acción. Solo consulta la base para rutas de la API.
async function cargarSesion(req, res, next) {
  res.set('Cache-Control', 'no-store');
  if (!req.path.startsWith('/api/')) return next();
  try {
    req.usuario = await sessions.load(req);
    return next();
  } catch (error) {
    console.error('Error al validar la sesión:', error.code || error.name);
    return res.status(503).json({ error: { codigo: 'SERVICIO_NO_DISPONIBLE', mensaje: 'No se pudo validar la sesión. Intenta de nuevo.' } });
  }
}

const readJson = express.json({ limit: '256kb', inflate: false });
const readInstitutionJson = express.json({ limit: '720kb', inflate: false });
function bodyParser(req, res, next) {
  const writesJson = ['POST', 'PUT'].includes(req.method);
  // Defensa CSRF: además de la cookie SameSite=Strict, se rechazan escrituras de otros sitios.
  if (['POST', 'PUT', 'DELETE'].includes(req.method) && req.get('Sec-Fetch-Site') === 'cross-site') {
    return res.status(403).json({ error: { codigo: 'ORIGEN_INVALIDO', mensaje: 'Origen de la solicitud inválido.' } });
  }
  // Segunda barrera: si el navegador declara un Origin, debe ser este mismo sitio.
  if (['POST', 'PUT', 'DELETE'].includes(req.method) && req.get('Origin')) {
    let sameSite = false;
    try { sameSite = new URL(req.get('Origin')).host === req.get('Host'); } catch { /* origen ilegible: se rechaza */ }
    if (!sameSite) {
      return res.status(403).json({ error: { codigo: 'ORIGEN_INVALIDO', mensaje: 'Origen de la solicitud inválido.' } });
    }
  }
  if (!writesJson) return next();
  // Acciones sin cuerpo (cerrar sesión, cerrar acta, retirar): se aceptan vacías.
  if (!req.get('Transfer-Encoding') && Number(req.get('Content-Length') || 0) === 0) {
    req.body = {};
    return next();
  }
  if (!req.is('application/json')) {
    return res.status(415).json({ error: { codigo: 'FORMATO_INVALIDO', mensaje: 'Envía el formulario como JSON.' } });
  }

  const reader = req.method === 'PUT' && req.path === '/api/institucion' ? readInstitutionJson : readJson;
  return reader(req, res, (error) => {
    if (!error) return next();
    const status = [400, 413, 415].includes(error.status) ? error.status : 400;
    const mensaje = status === 413 ? 'La solicitud supera el tamaño máximo.' : 'El cuerpo de la solicitud no es válido.';
    return res.status(status).json({ error: { codigo: 'SOLICITUD_INVALIDA', mensaje } });
  });
}

function notFound(req, res) {
  if (req.path.startsWith('/api/') || req.path === '/api') {
    return res.status(404).json({ error: { codigo: 'NO_ENCONTRADO', mensaje: 'La ruta solicitada no existe.' } });
  }
  return res.status(404).type('text').send('Página no encontrada');
}

module.exports.http = {
  cache: 0,
  trustProxy: production,
  serverOptions: { requestTimeout: 15000, headersTimeout: 10000 },
  middleware: {
    order: ['security', 'cargarSesion', 'bodyParser', 'vendor', 'router', 'www'],
    security: helmet({
      contentSecurityPolicy: {
        directives: { upgradeInsecureRequests: production ? [] : null },
      },
      strictTransportSecurity: production ? undefined : false,
    }),
    cargarSesion,
    bodyParser,
    vendor(req, res, next) {
      const files = {
        '/vendor/bootstrap.css': require.resolve('bootstrap/dist/css/bootstrap.min.css'),
        '/vendor/icons.css': require.resolve('bootstrap-icons/font/bootstrap-icons.min.css'),
        '/vendor/fonts/bootstrap-icons.woff2': require.resolve('bootstrap-icons/font/fonts/bootstrap-icons.woff2'),
        '/vendor/fonts/bootstrap-icons.woff': require.resolve('bootstrap-icons/font/fonts/bootstrap-icons.woff'),
        '/vendor/jakarta.woff2': require.resolve('@fontsource-variable/plus-jakarta-sans/files/plus-jakarta-sans-latin-wght-normal.woff2'),
        '/vendor/dm-sans.woff2': require.resolve('@fontsource-variable/dm-sans/files/dm-sans-latin-wght-normal.woff2'),
      };
      if (Object.hasOwn(files, req.path) && ['GET', 'HEAD'].includes(req.method)) {
        return res.sendFile(path.resolve(files[req.path]));
      }
      return next();
    },
    404: notFound,
  },
};
