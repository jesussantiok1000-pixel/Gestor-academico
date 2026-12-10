const { Router } = require('express');
const reports = require('../controllers/reportes');

const router = Router();
router.get('/resumen', reports.summary);
router.get('/promedios/:id', reports.averages);

module.exports = router;
