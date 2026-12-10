// Bitácora de auditoría (solo lectura, administradores).
const db = require('../../../database/client');
const { listQuery } = require('../models/recursos');
const { parse } = require('../services/errores');
const { handle } = require('../../lib/controlador-crud');

module.exports = {
  list: handle(null, async (req, res) => {
    const { q, entidad, pagina, limite } = parse(listQuery, req.query);
    const [datos, [{ total }]] = await db.call('sp_listar_auditoria', [q, entidad, limite, (pagina - 1) * limite]);
    res.json({ datos, paginacion: { total, pagina, limite } });
  }),
};
