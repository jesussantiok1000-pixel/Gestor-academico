// Cálculo de reportes a partir de los procedimientos almacenados.
const db = require('../../database/client');

const round = (value) => (value === null || value === undefined ? null : Math.round(value * 100) / 100);
const result = (row) => row.promedio_final ?? row.promedio_parcial;

async function period(id) {
  const [[periodo]] = await db.call('sp_periodo_vigente', [id]);
  return periodo || null;
}

async function summary(periodId, facultyId = 0, degreeId = 0) {
  const periodo = await period(periodId);
  if (!periodo) return { periodo: null };
  const [[totales], ocupacion] = await db.call('sp_resumen_academico', [periodo.id, facultyId, degreeId]);
  const { en_riesgo, suficiente, bueno, destacado, ...rest } = totales;
  return { periodo, ...rest, distribucion: [en_riesgo, suficiente, bueno, destacado], ocupacion };
}

async function teacher(docenteId, periodId) {
  const periodo = await period(periodId);
  if (!periodo) return { periodo: null, secciones: [] };
  const [secciones] = await db.call('sp_resumen_docente', [docenteId, periodo.id]);
  const estudiantes = secciones.reduce((sum, item) => sum + item.matriculados, 0);
  const esperadas = secciones.reduce((sum, item) => sum + item.matriculados * item.evaluaciones, 0);
  const registradas = secciones.reduce((sum, item) => sum + item.notas_registradas, 0);
  return {
    periodo,
    secciones,
    totales: {
      secciones: secciones.length,
      estudiantes,
      avance: esperadas ? Math.round((registradas / esperadas) * 100) : 0,
      actas_pendientes: secciones.filter((item) => !item.acta_cerrada).length,
    },
  };
}

async function report(estudianteId, periodId) {
  const periodo = await period(periodId);
  const [[estudiante], cursos, notas] = await db.call('sp_boleta_estudiante', [estudianteId, periodo?.id ?? 0]);
  if (!estudiante) return null;
  const detalle = cursos.map((curso) => ({
    ...curso,
    evaluaciones: notas.filter((nota) => nota.matricula_id === curso.matricula_id)
      .map(({ evaluacion, peso, calificacion }) => ({ evaluacion, peso, calificacion })),
  }));
  const conNota = cursos.filter((curso) => result(curso) !== null);
  const creditosConNota = conNota.reduce((sum, curso) => sum + curso.creditos, 0);
  return {
    periodo,
    estudiante,
    cursos: detalle,
    resumen: {
      cursos: cursos.length,
      creditos: cursos.reduce((sum, curso) => sum + curso.creditos, 0),
      creditos_aprobados: cursos.filter((curso) => curso.estado === 'APROBADO').reduce((sum, curso) => sum + curso.creditos, 0),
      promedio_ponderado: creditosConNota
        ? round(conNota.reduce((sum, curso) => sum + result(curso) * curso.creditos, 0) / creditosConNota)
        : null,
    },
  };
}

async function history(estudianteId) {
  const [[estudiante]] = await db.call('sp_consultar_estudiante', [estudianteId]);
  if (!estudiante) return null;
  const [cursos] = await db.call('sp_historial_estudiante', [estudianteId]);
  const aprobados = cursos.filter((curso) => curso.estado === 'APROBADO');
  return {
    estudiante: { id: estudiante.id, dni: estudiante.dni, nombres: estudiante.nombres, apellidos: estudiante.apellidos },
    cursos,
    resumen: {
      creditos_aprobados: aprobados.reduce((sum, curso) => sum + curso.creditos, 0),
      cursos_aprobados: aprobados.length,
      cursos_desaprobados: cursos.filter((curso) => curso.estado === 'DESAPROBADO').length,
    },
  };
}

async function ranking(periodId, facultyId = 0, degreeId = 0) {
  const periodo = await period(periodId);
  if (!periodo) return { periodo: null, ranking: [] };
  const [rows] = await db.call('sp_ranking_periodo', [periodo.id, 10, facultyId, degreeId]);
  return { periodo, ranking: rows };
}

async function record(seccionId) {
  const [[seccion], evaluaciones, estudiantes, notas] = await db.call('sp_registro_seccion', [seccionId]);
  if (!seccion) return null;
  const grades = new Map(notas.map((nota) => [`${nota.matricula_id}:${nota.evaluacion_id}`, nota.calificacion]));
  return {
    seccion,
    evaluaciones,
    estudiantes: estudiantes.map((estudiante) => ({
      ...estudiante,
      notas: evaluaciones.map((evaluacion) => grades.get(`${estudiante.matricula_id}:${evaluacion.id}`) ?? null),
    })),
  };
}

module.exports = { history, ranking, record, report, summary, teacher };
