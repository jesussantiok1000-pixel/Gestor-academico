// Reportes: Sails decide quién puede ver qué y delega el cálculo al servicio Express.
const { formatoQuery, idParam, periodoQuery } = require('../models/recursos');
const { AppError, parse } = require('../services/errores');
const access = require('../services/acceso');
const reports = require('../services/reportes');
const { handle } = require('../../lib/controlador-crud');

const periodParam = (req) => parse(periodoQuery, req.query).periodo_id;

module.exports = {
  // Panel de control: el contenido depende del rol de quien consulta.
  dashboard: handle(null, async (req, res) => {
    const periodo = periodParam(req);
    const { rol, docente_id: docente, estudiante_id: estudiante } = req.usuario;
    if (rol === 'DOCENTE') return res.json(await reports.request(`/reportes/docentes/${docente}/resumen?periodo_id=${periodo}`));
    if (rol === 'ESTUDIANTE') return res.json(await reports.request(`/reportes/estudiantes/${estudiante}/boleta?periodo_id=${periodo}`));
    return res.json(await reports.request(`/reportes/resumen?periodo_id=${periodo}`));
  }),

  ranking: handle(null, async (req, res) => {
    res.json(await reports.request(`/reportes/ranking?periodo_id=${periodParam(req)}`));
  }),

  report: handle(null, async (req, res) => {
    const id = parse(idParam, req.params.id, 'id');
    const { periodo_id: periodo, formato } = parse(formatoQuery, req.query);
    if (formato === 'csv') throw new AppError(400, 'VALIDACION', 'La boleta se ofrece en JSON o HTML.');
    access.estudiantePermitido(req.usuario, id);
    const path = `/reportes/estudiantes/${id}/boleta?periodo_id=${periodo}`;
    if (formato === 'json') return res.json(await reports.request(path));
    const document = await reports.request(`${path}&formato=html`, { raw: true });
    return res.type(document.type).send(document.body);
  }),

  history: handle(null, async (req, res) => {
    const id = parse(idParam, req.params.id, 'id');
    access.estudiantePermitido(req.usuario, id);
    res.json(await reports.request(`/reportes/estudiantes/${id}/historial`));
  }),
};
