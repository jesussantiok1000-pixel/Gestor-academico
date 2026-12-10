// Matrículas: las reglas (cupo, cruces, prerrequisitos y créditos) las valida
// sp_registrar_matricula dentro de una transacción.
const db = require('../../../database/client');
const { resources } = require('../models/recursos');
const { requireRecord } = require('../services/registros');
const { crud, handle, readId } = require('../../lib/controlador-crud');

const model = resources.matriculas;
const { list, get, create, remove } = crud(model);

module.exports = {
  list,
  get,
  create,
  remove,
  withdraw: handle(model, async (req, res) => {
    const [[matricula]] = await db.call('sp_retirar_matricula', [req.usuario.id, readId(req)]);
    res.json({ datos: requireRecord(matricula) });
  }),
};
