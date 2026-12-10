const { documento, escape, grade } = require('./documento');

const estados = { MATRICULADO: 'En curso', APROBADO: 'Aprobado', DESAPROBADO: 'Desaprobado' };

module.exports = function boleta({ periodo, estudiante, cursos, resumen }, institucion) {
  const filas = cursos.map((curso) => `
    <tr>
      <td>${escape(curso.curso_codigo)}</td>
      <td>${escape(curso.curso)}<div class="muted">${escape(curso.docente)} · ${escape(curso.horario)}</div></td>
      <td class="num">${curso.creditos}</td>
      <td>${curso.evaluaciones.map((item) => `${escape(item.evaluacion)} (${item.peso} %): <b>${grade(item.calificacion)}</b>`).join('<br>') || '<span class="muted">Sin notas</span>'}</td>
      <td class="num">${grade(curso.promedio_final ?? curso.promedio_parcial)}</td>
      <td class="${curso.estado === 'APROBADO' ? 'ok' : curso.estado === 'DESAPROBADO' ? 'bad' : ''}">${escape(estados[curso.estado] || curso.estado)}</td>
    </tr>`).join('');

  return documento({
    institucion,
    titulo: 'Boleta de notas',
    subtitulo: periodo ? `${periodo.nombre} (${periodo.codigo})` : 'Sin periodo',
    contenido: `
      <dl>
        <div><dt>Estudiante</dt><dd>${escape(`${estudiante.apellidos}, ${estudiante.nombres}`)}</dd></div>
        <div><dt>DNI</dt><dd>${escape(estudiante.dni)}</dd></div>
        <div><dt>Correo</dt><dd>${escape(estudiante.correo)}</dd></div>
        <div><dt>Estado del periodo</dt><dd>${escape(periodo?.estado ?? '—')}</dd></div>
      </dl>
      <h2>Cursos matriculados</h2>
      ${cursos.length ? `<table>
        <thead><tr><th>Código</th><th>Curso</th><th class="num">Créd.</th><th>Evaluaciones</th><th class="num">Promedio</th><th>Condición</th></tr></thead>
        <tbody>${filas}</tbody>
      </table>` : '<p class="muted">El estudiante no tiene cursos matriculados en este periodo.</p>'}
      <div class="totals">
        <div><span class="muted">Cursos</span><b>${resumen.cursos}</b></div>
        <div><span class="muted">Créditos matriculados</span><b>${resumen.creditos}</b></div>
        <div><span class="muted">Créditos aprobados</span><b>${resumen.creditos_aprobados}</b></div>
        <div><span class="muted">Promedio ponderado</span><b>${grade(resumen.promedio_ponderado)}</b></div>
      </div>
      <p class="muted">Promedio por curso: suma de nota × peso. Con el acta abierta se muestra el promedio parcial de las evaluaciones registradas. Nota mínima aprobatoria: 11.</p>`,
  });
};
