// Fábrica de acciones REST (listar, consultar, registrar, actualizar, eliminar, opciones)
// sobre un recurso. Cada módulo puede añadir reglas con los ganchos:
//   scope(req, query)        limita el listado (por ejemplo, un docente ve solo lo suyo)
//   canRead(req, record)     valida el acceso a un registro concreto
//   beforeWrite(req, data, id) comprueba permisos antes de escribir
const { idParam, listQuery } = require('../api/models/recursos');
const { parse, sendError } = require('../api/services/errores');
const records = require('../api/services/registros');

function handle(model, handler) {
  return async (req, res) => {
    try {
      await handler(req, res);
    } catch (error) {
      sendError(res, error, model);
    }
  };
}

const readId = (req) => parse(idParam, req.params.id, 'id');

function crud(model, hooks = {}) {
  return {
    list: handle(model, async (req, res) => {
      const query = parse(listQuery, req.query);
      await hooks.scope?.(req, query);
      res.json(await records.list(model, query));
    }),
    get: handle(model, async (req, res) => {
      const record = await records.get(model, readId(req));
      await hooks.canRead?.(req, record);
      res.json({ datos: record });
    }),
    create: handle(model, async (req, res) => {
      const data = parse(model.schema, req.body);
      await hooks.beforeWrite?.(req, data);
      const record = await records.save(model, data, { actor: req.usuario.id });
      res.location(`/api/${model.table}/${record.id}`).status(201).json({ datos: record });
    }),
    update: handle(model, async (req, res) => {
      const id = readId(req);
      const data = parse(model.schema, req.body);
      await hooks.beforeWrite?.(req, data, id);
      res.json({ datos: await records.save(model, data, { id, actor: req.usuario.id }) });
    }),
    remove: handle(model, async (req, res) => {
      const id = readId(req);
      await hooks.beforeWrite?.(req, null, id);
      await records.remove(model, id, req.usuario.id);
      res.status(204).end();
    }),
    options: handle(model, async (_req, res) => res.json({ datos: await records.options(model) })),
  };
}

module.exports = { crud, handle, readId };
