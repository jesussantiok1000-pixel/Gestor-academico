const db = require('../../../database/client');
const { AppError } = require('./errores');

function requireRecord(record) {
  if (!record) throw new AppError(404, 'NO_ENCONTRADO', 'No se encontró el registro.');
  return record;
}

async function list(model, { q, pagina, limite }) {
  const [records, [{ total }]] = await db.call(`sp_listar_${model.table}`, [q, limite, (pagina - 1) * limite]);
  return { datos: records, paginacion: { total, pagina, limite } };
}

async function get(model, id) {
  const [[record]] = await db.call(`sp_consultar_${model.entity}`, [id]);
  return requireRecord(record);
}

async function save(model, data, id) {
  const fields = model.fields.map((name) => data[name]);
  const [[record]] = id
    ? await db.call(`sp_actualizar_${model.entity}`, [id, ...fields])
    : await db.call(`sp_registrar_${model.entity}`, fields);
  return requireRecord(record);
}

async function remove(model, id) {
  const [[{ eliminados }]] = await db.call(`sp_eliminar_${model.entity}`, [id]);
  if (!eliminados) requireRecord();
}

async function options(model) {
  const [records] = await db.call(`sp_opciones_${model.table}`);
  return records;
}

module.exports = { get, list, options, remove, save };
