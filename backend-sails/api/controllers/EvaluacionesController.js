// Evaluaciones (componentes ponderados). El alta se hace en /api/secciones/:id/evaluaciones.
const { resources } = require('../models/recursos');
const { parse } = require('../services/errores');
const access = require('../services/acceso');
const records = require('../services/registros');
const { handle, readId } = require('../../lib/controlador-crud');

const model = resources.evaluaciones;

async function editable(req) {
  const id = readId(req);
  const evaluacion = await records.get(model, id);
  await access.seccionEditable(req.usuario, evaluacion.seccion_id);
  return id;
}

module.exports = {
  update: handle(model, async (req, res) => {
    const data = parse(model.schema, req.body);
    const id = await editable(req);
    res.json({ datos: await records.save(model, data, { id, actor: req.usuario.id }) });
  }),
  remove: handle(model, async (req, res) => {
    const id = await editable(req);
    await records.remove(model, id, req.usuario.id);
    res.status(204).end();
  }),
};
