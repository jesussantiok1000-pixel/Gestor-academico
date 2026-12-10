// Acceso genérico a los procedimientos CRUD. La convención de nombres
// sp_<accion>_<entidad|tabla> permite reutilizar la misma lógica en todos los módulos.
const db = require('../../../database/client');
const { AppError } = require('./errores');

function requireRecord(record, message = 'No se encontró el registro.') {
  if (!record) throw new AppError(404, 'NO_ENCONTRADO', message);
  return record;
}

async function list(model, query) {
  const filters = model.filters.map((name) => query[name]);
  const [records, [{ total }]] = await db.call(`sp_listar_${model.table}`, [
    query.q, ...filters, query.limite, (query.pagina - 1) * query.limite,
  ]);
  return { datos: records, paginacion: { total, pagina: query.pagina, limite: query.limite } };
}

async function get(model, id) {
  const [[record]] = await db.call(`sp_consultar_${model.entity}`, [id]);
  return requireRecord(record);
}

async function save(model, data, { id, actor, extra = [] }) {
  const values = model.fields.map((name) => data[name] ?? null);
  const [[record]] = id
    ? await db.call(`sp_actualizar_${model.entity}`, [actor, id, ...values])
    : await db.call(`sp_registrar_${model.entity}`, [actor, ...values, ...extra]);
  return requireRecord(record);
}

async function remove(model, id, actor) {
  const [[{ eliminados }]] = await db.call(`sp_eliminar_${model.entity}`, [actor, id]);
  if (!eliminados) requireRecord();
}

async function options(model, args = []) {
  const [records] = await db.call(`sp_opciones_${model.table}`, args);
  return records;
}

module.exports = { get, list, options, remove, requireRecord, save };
