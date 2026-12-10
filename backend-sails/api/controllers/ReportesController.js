const { idParam } = require('../models/recursos');
const { handle } = require('../../lib/controlador-crud');
const { parse } = require('../services/errores');
const reports = require('../services/reportes');

module.exports = {
  summary: handle(null, async (_req, res) => res.json(await reports.request('/reportes/resumen'))),
  averages: handle(null, async (req, res) => {
    const id = parse(idParam, req.params.id, 'id');
    res.json(await reports.request(`/reportes/promedios/${id}`));
  }),
};
