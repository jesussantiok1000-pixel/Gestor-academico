// Rutas internas del servicio de reportes (solo accesibles con REPORT_TOKEN).
const { Router } = require('express');
const reports = require('../controllers/reportes');

const router = Router();
router.get('/salud', reports.health);
router.get('/resumen', reports.summary);
router.get('/ranking', reports.ranking);
router.get('/docentes/:id/resumen', reports.teacher);
router.get('/estudiantes/:id/boleta', reports.report);
router.get('/estudiantes/:id/historial', reports.history);
router.get('/secciones/:id/acta', reports.record);

module.exports = router;
