const db = require('../../database/client');

async function summary() {
  const [[{ estudiantes, docentes, cursos, notas, promedio, en_riesgo, suficiente, bueno, destacado }]] =
    await db.call('sp_resumen_academico');

  return {
    estudiantes, docentes, cursos, notas, promedio,
    distribucion: [en_riesgo, suficiente, bueno, destacado],
  };
}

async function averages(id) {
  const [[student]] = await db.call('sp_consultar_estudiante', [id]);
  if (!student) return null;
  const [cursos, [general]] = await db.call('sp_promedios_notas', [id]);
  return { general, cursos };
}

module.exports = { averages, summary };
