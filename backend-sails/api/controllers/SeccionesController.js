// Secciones: CRUD, registro de notas (hoja de calificaciones), guardado por lote,
// evaluaciones ponderadas, cierre y reapertura del acta, y documentos del acta.
const db = require('../../../database/client');
const { formatoQuery, lote, resources } = require('../models/recursos');
const { parse } = require('../services/errores');
const access = require('../services/acceso');
const records = require('../services/registros');
const reports = require('../services/reportes');
const { crud, handle, readId } = require('../../lib/controlador-crud');

const model = resources.secciones;

module.exports = {
  ...crud(model, {
    scope: (req, query) => {
      if (req.usuario.rol === 'DOCENTE') query.docente_id = req.usuario.docente_id;
    },
    canRead: (req, record) => access.seccionVisible(req.usuario, record.id),
  }),

  options: handle(model, async (req, res) => {
    const docente = req.usuario.rol === 'DOCENTE' ? req.usuario.docente_id : 0;
    const forEnrollment = req.query.matricula === '1' && access.isGestion(req.usuario);
    res.json({ datos: await records.options(model, [docente, forEnrollment ? 1 : 0]) });
  }),

  sheet: handle(model, async (req, res) => {
    const id = readId(req);
    await access.seccionVisible(req.usuario, id);
    const [[seccion], evaluaciones, estudiantes, notas] = await db.call('sp_registro_seccion', [id]);
    const editable = req.usuario.rol === 'ADMIN' || (req.usuario.rol === 'DOCENTE' && seccion.docente_id === req.usuario.docente_id);
    res.json({ datos: { seccion, evaluaciones, estudiantes, notas, permisos: { editar: editable, reabrir: req.usuario.rol === 'ADMIN' } } });
  }),

  saveGrades: handle(resources.notas, async (req, res) => {
    const id = readId(req);
    const { notas } = parse(lote, req.body);
    await access.seccionEditable(req.usuario, id);
    const [[resultado]] = await db.call('sp_guardar_notas_seccion', [req.usuario.id, id, JSON.stringify(notas)]);
    res.json({ datos: resultado });
  }),

  addEvaluation: handle(resources.evaluaciones, async (req, res) => {
    const id = readId(req);
    const { nombre, peso } = parse(resources.evaluaciones.schema, req.body);
    await access.seccionEditable(req.usuario, id);
    const [[evaluacion]] = await db.call('sp_registrar_evaluacion', [req.usuario.id, id, nombre, peso]);
    res.status(201).json({ datos: evaluacion });
  }),

  closeRecord: handle(model, async (req, res) => {
    const id = readId(req);
    await access.seccionEditable(req.usuario, id);
    const [[seccion]] = await db.call('sp_cerrar_acta', [req.usuario.id, id]);
    res.json({ datos: seccion });
  }),

  reopenRecord: handle(model, async (req, res) => {
    const [[seccion]] = await db.call('sp_reabrir_acta', [req.usuario.id, readId(req)]);
    res.json({ datos: seccion });
  }),

  record: handle(model, async (req, res) => {
    const id = readId(req);
    const { formato } = parse(formatoQuery, req.query);
    await access.seccionVisible(req.usuario, id);
    if (formato === 'json') return res.json(await reports.request(`/reportes/secciones/${id}/acta`));
    const document = await reports.request(`/reportes/secciones/${id}/acta?formato=${formato}`, { raw: true });
    if (document.disposition) res.set('Content-Disposition', document.disposition);
    return res.type(document.type).send(document.body);
  }),
};
