// Notas individuales (REST). El registro masivo por sección está en SeccionesController.
const db = require('../../../database/client');
const { resources } = require('../models/recursos');
const access = require('../services/acceso');
const records = require('../services/registros');
const { crud } = require('../../lib/controlador-crud');

const model = resources.notas;

async function sectionOfEnrollment(matriculaId) {
  const [[matricula]] = await db.call('sp_consultar_matricula', [matriculaId]);
  return records.requireRecord(matricula, 'No se encontró la matrícula.').seccion_id;
}

module.exports = crud(model, {
  scope: (req, query) => {
    if (req.usuario.rol === 'DOCENTE') query.docente_id = req.usuario.docente_id;
  },
  canRead: (req, record) => access.seccionVisible(req.usuario, record.seccion_id),
  beforeWrite: async (req, data, id) => {
    if (id) await access.seccionEditable(req.usuario, (await records.get(model, id)).seccion_id);
    if (data) await access.seccionEditable(req.usuario, await sectionOfEnrollment(data.matricula_id));
  },
});
