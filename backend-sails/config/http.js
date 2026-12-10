const path = require('node:path');
const { createHash, timingSafeEqual } = require('node:crypto');
const express = require('express');
const helmet = require('helmet');

const production = process.env.NODE_ENV === 'production';
const username = process.env.ADMIN_USER;
const password = process.env.ADMIN_PASSWORD;
const digest = (value) => createHash('sha256').update(value).digest();
const credentials = username && password
  ? digest(`Basic ${Buffer.from(`${username}:${password}`).toString('base64')}`)
  : null;

function authorize(req, res, next) {
  res.set('Cache-Control', 'no-store');
  if (req.path === '/salud' || !credentials) return next();
  if (timingSafeEqual(digest(req.get('Authorization') || ''), credentials)) return next();

  res.set('WWW-Authenticate', 'Basic realm="Aula", charset="UTF-8"');
  return res.status(401).json({ error: { codigo: 'NO_AUTORIZADO', mensaje: 'Ingresa las credenciales de Aula.' } });
}

const readJson = express.json({ limit: '16kb', inflate: false });
function bodyParser(req, res, next) {
  const writesJson = ['POST', 'PUT'].includes(req.method);
  if (['POST', 'PUT', 'DELETE'].includes(req.method) && req.get('Sec-Fetch-Site') === 'cross-site') {
    return res.status(403).json({ error: { codigo: 'ORIGEN_INVALIDO', mensaje: 'Origen de la solicitud inválido.' } });
  }
  if (!writesJson) return next();
  if (!req.is('application/json')) {
    return res.status(415).json({ error: { codigo: 'FORMATO_INVALIDO', mensaje: 'Envía el formulario como JSON.' } });
  }

  return readJson(req, res, (error) => {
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
  serverOptions: { requestTimeout: 15000, headersTimeout: 10000 },
  middleware: {
    order: ['security', 'authorize', 'bodyParser', 'vendor', 'router', 'www'],
    security: helmet({
      contentSecurityPolicy: {
        directives: { upgradeInsecureRequests: production ? [] : null },
      },
      strictTransportSecurity: production ? undefined : false,
    }),
    authorize,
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
