const { resources } = require('../models/recursos');
const { crud } = require('../../lib/controlador-crud');

module.exports = crud(resources.plan_estudios);
