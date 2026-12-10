const reports = require('../services/reportes');

async function summary(_req, res) {
  res.json({ datos: await reports.summary() });
}

async function averages(req, res) {
  const id = Number(req.params.id);
  if (!/^[1-9]\d{0,9}$/.test(req.params.id) || id > 4294967295) {
    return res.status(400).json({ error: { codigo: 'VALIDACION', mensaje: 'Identificador inválido.' } });
  }
  const data = await reports.averages(id);
  if (!data) {
    return res.status(404).json({ error: { codigo: 'NO_ENCONTRADO', mensaje: 'Estudiante no encontrado.' } });
  }
  return res.json({ datos: data });
}

module.exports = { averages, summary };
