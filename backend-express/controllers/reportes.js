const reports = require('../services/reportes');
const acta = require('../views/acta');
const boleta = require('../views/boleta');
const db = require('../../database/client');

async function institution() {
  const [[identity]] = await db.call('sp_consultar_institucion');
  return identity;
}

const ID = /^[1-9]\d{0,9}$/;
const notFound = (res, mensaje) => res.status(404).json({ error: { codigo: 'NO_ENCONTRADO', mensaje } });
const invalid = (res) => res.status(400).json({ error: { codigo: 'VALIDACION', mensaje: 'Identificador inválido.' } });

function readId(value) {
  const id = Number(value);
  return ID.test(value) && id <= 4294967295 ? id : null;
}
// periodo_id opcional: 0 significa «periodo vigente».
const readFilter = (req, key) => {
  const value = req.query[key];
  return value === undefined || value === '0' ? 0 : typeof value === 'string' ? readId(value) : null;
};
const readPeriod = (req) => readFilter(req, 'periodo_id');
const readAcademic = (req) => [readPeriod(req), readFilter(req, 'facultad_id'), readFilter(req, 'carrera_id')];

async function health(_req, res) {
  res.json({ estado: 'ok' });
}

async function summary(req, res) {
  const filters = readAcademic(req);
  if (filters.includes(null)) return invalid(res);
  return res.json({ datos: { tipo: 'institucional', ...await reports.summary(...filters) } });
}

async function teacher(req, res) {
  const id = readId(req.params.id);
  const periodo = readPeriod(req);
  if (!id || periodo === null) return invalid(res);
  return res.json({ datos: { tipo: 'docente', ...await reports.teacher(id, periodo) } });
}

async function report(req, res) {
  const id = readId(req.params.id);
  const periodo = readPeriod(req);
  if (!id || periodo === null) return invalid(res);
  const data = await reports.report(id, periodo);
  if (!data) return notFound(res, 'No se encontró el estudiante.');
  if (req.query.formato === 'html') return res.type('html').send(boleta(data, await institution()));
  return res.json({ datos: { tipo: 'estudiante', ...data } });
}

async function history(req, res) {
  const id = readId(req.params.id);
  if (!id) return invalid(res);
  const data = await reports.history(id);
  return data ? res.json({ datos: data }) : notFound(res, 'No se encontró el estudiante.');
}

async function ranking(req, res) {
  const filters = readAcademic(req);
  if (filters.includes(null)) return invalid(res);
  return res.json({ datos: await reports.ranking(...filters) });
}

async function record(req, res) {
  const id = readId(req.params.id);
  if (!id) return invalid(res);
  const data = await reports.record(id);
  if (!data) return notFound(res, 'No se encontró la sección.');
  if (req.query.formato === 'html') return res.type('html').send(acta.html(data, await institution()));
  if (req.query.formato === 'csv') {
    const name = `acta-${data.seccion.curso_codigo}-${data.seccion.codigo}-${data.seccion.periodo}.csv`.replace(/[^A-Za-z0-9._-]/g, '_');
    res.attachment(name);
    return res.type('text/csv; charset=utf-8').send(acta.csv(data));
  }
  return res.json({ datos: data });
}

module.exports = { health, history, ranking, record, report, summary, teacher };
