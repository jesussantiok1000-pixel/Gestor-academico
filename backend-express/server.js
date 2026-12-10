const { timingSafeEqual, createHash } = require('node:crypto');
const express = require('express');
const db = require('../database/client');
const reports = require('./routes/reportes');

function createServer(token) {
  if (!token || token.length < 24) throw new Error('REPORT_TOKEN debe tener al menos 24 caracteres.');
  const expected = createHash('sha256').update(`Bearer ${token}`).digest();
  const app = express();
  app.disable('x-powered-by');
  app.set('query parser', 'simple');
  app.use((req, res, next) => {
    res.set('Cache-Control', 'no-store');
    const supplied = createHash('sha256').update(req.get('Authorization') || '').digest();
    if (timingSafeEqual(supplied, expected)) return next();
    return res.status(401).json({ error: { codigo: 'NO_AUTORIZADO', mensaje: 'Acceso interno.' } });
  });
  app.use('/reportes', reports);
  app.use((_req, res) => res.status(404).json({ error: { codigo: 'NO_ENCONTRADO', mensaje: 'Ruta inexistente.' } }));
  app.use((error, _req, res, _next) => {
    console.error('Error en reportes:', error.code || error.name);
    res.status(500).json({ error: { codigo: 'ERROR_INTERNO', mensaje: 'No se pudo generar el reporte.' } });
  });
  return app;
}

if (require.main === module) {
  const app = createServer(process.env.REPORT_TOKEN);
  const port = Number(process.env.REPORT_PORT || 3001);
  const server = app.listen(port, '127.0.0.1', () => console.info(`Reportes Express en 127.0.0.1:${port}`));
  for (const signal of ['SIGTERM', 'SIGINT']) {
    process.once(signal, () => server.close(() => db.close().catch(console.error)));
  }
}

module.exports = { createServer };
