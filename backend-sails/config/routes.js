const db = require('../../database/client');
const reports = require('../api/services/reportes');
const { resources } = require('../api/models/recursos');

const routes = {
  'GET /salud': async (_req, res) => {
    try {
      await reports.request('/reportes/resumen');
      res.json({ estado: 'ok' });
    } catch {
      res.status(503).json({ estado: 'pendiente' });
    }
  },
  'GET /api/salud': async (_req, res) => {
    try {
      await db.call('sp_resumen_academico');
      res.json({ estado: 'ok', baseDatos: 'conectada' });
    } catch {
      res.status(503).json({ estado: 'pendiente', baseDatos: 'no disponible' });
    }
  },
  'GET /api/dashboard': { action: 'reportes/summary' },
  'GET /api/notas/promedios/:id': { action: 'reportes/averages' },
};

for (const name of Object.keys(resources)) {
  routes[`GET /api/${name}`] = { action: `${name}/list` };
  routes[`GET /api/${name}/:id`] = { action: `${name}/get` };
  routes[`POST /api/${name}`] = { action: `${name}/create` };
  routes[`PUT /api/${name}/:id`] = { action: `${name}/update` };
  routes[`DELETE /api/${name}/:id`] = { action: `${name}/remove` };
  if (name !== 'notas') routes[`GET /api/opciones/${name}`] = { action: `${name}/options` };
}

module.exports.routes = routes;
