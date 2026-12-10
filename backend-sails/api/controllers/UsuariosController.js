// Cuentas de usuario (solo administradores). La contraseña se recibe una vez,
// se transforma con scrypt y nunca se devuelve ni se guarda en texto plano.
const db = require('../../../database/client');
const { nuevaClave, nuevaCuenta, resources } = require('../models/recursos');
const { parse } = require('../services/errores');
const { hashPassword } = require('../services/claves');
const records = require('../services/registros');
const { crud, handle, readId } = require('../../lib/controlador-crud');

const model = resources.usuarios;
const { list, get, update, remove } = crud(model);

module.exports = {
  list,
  get,
  update,
  remove,
  create: handle(model, async (req, res) => {
    const { clave, ...data } = parse(nuevaCuenta, req.body);
    const record = await records.save(model, data, { actor: req.usuario.id, extra: [await hashPassword(clave)] });
    res.location(`/api/usuarios/${record.id}`).status(201).json({ datos: record });
  }),
  resetPassword: handle(model, async (req, res) => {
    const id = readId(req);
    const { clave } = parse(nuevaClave, req.body);
    const [[{ actualizados }]] = await db.call('sp_cambiar_clave', [req.usuario.id, id, await hashPassword(clave), null]);
    if (!actualizados) records.requireRecord(null);
    res.status(204).end();
  }),
};
