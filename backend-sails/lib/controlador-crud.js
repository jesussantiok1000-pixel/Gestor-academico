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

function crud(model) {
  return {
    list: handle(model, async (req, res) => res.json(await records.list(model, parse(listQuery, req.query)))),
    get: handle(model, async (req, res) => {
      const id = parse(idParam, req.params.id, 'id');
      res.json({ datos: await records.get(model, id) });
    }),
    create: handle(model, async (req, res) => {
      const data = await records.save(model, parse(model.schema, req.body));
      res.location(`/api/${model.table}/${data.id}`).status(201).json({ datos: data });
    }),
    update: handle(model, async (req, res) => {
      const id = parse(idParam, req.params.id, 'id');
      res.json({ datos: await records.save(model, parse(model.schema, req.body), id) });
    }),
    remove: handle(model, async (req, res) => {
      await records.remove(model, parse(idParam, req.params.id, 'id'));
      res.status(204).end();
    }),
    options: handle(model, async (_req, res) => res.json({ datos: await records.options(model) })),
  };
}

module.exports = { crud, handle };
