const { academicQuery, resources } = require('../models/recursos');
const { parse } = require('../services/errores');
const records = require('../services/registros');
const { crud, handle } = require('../../lib/controlador-crud');

const model = resources.carreras;
module.exports = {
  ...crud(model),
  options: handle(model, async (req, res) => {
    const { facultad_id: faculty } = parse(academicQuery, req.query);
    res.json({ datos: await records.options(model, [faculty]) });
  }),
};
