const { date, documento, escape, grade } = require('./documento');

function html({ seccion, evaluaciones, estudiantes }, institucion) {
  const cerrada = Boolean(seccion.acta_cerrada);
  const final = (fila) => (cerrada ? fila.promedio_final : fila.promedio_acumulado);
  const filas = estudiantes.map((fila, index) => `
    <tr>
      <td class="num">${index + 1}</td>
      <td>${escape(fila.dni)}</td>
      <td>${escape(`${fila.apellidos}, ${fila.nombres}`)}</td>
      ${fila.notas.map((nota) => `<td class="num">${grade(nota)}</td>`).join('')}
      <td class="num"><b>${grade(final(fila))}</b></td>
      <td class="${fila.estado === 'APROBADO' ? 'ok' : fila.estado === 'DESAPROBADO' ? 'bad' : ''}">${cerrada ? escape(fila.estado) : 'En curso'}</td>
    </tr>`).join('');
  const aprobados = estudiantes.filter((fila) => fila.estado === 'APROBADO').length;

  return documento({
    institucion,
    titulo: cerrada ? 'Acta de notas' : 'Registro de notas (borrador)',
    subtitulo: `${seccion.curso_codigo} · ${seccion.curso} · Sección ${seccion.codigo}`,
    contenido: `
      <dl>
        <div><dt>Periodo</dt><dd>${escape(seccion.periodo)}</dd></div>
        <div><dt>Docente</dt><dd>${escape(seccion.docente)}</dd></div>
        <div><dt>Horario</dt><dd>${escape(`${seccion.dia_nombre} ${seccion.hora_inicio}–${seccion.hora_fin} · ${seccion.aula}`)}</dd></div>
        <div><dt>Estado del acta</dt><dd>${cerrada ? `Cerrada el ${escape(date(seccion.acta_cerrada_en))}` : 'Abierta'}</dd></div>
      </dl>
      <h2>Calificaciones</h2>
      ${estudiantes.length ? `<table>
        <thead><tr><th class="num">N.º</th><th>DNI</th><th>Apellidos y nombres</th>
          ${evaluaciones.map((item) => `<th class="num">${escape(item.nombre)}<br><span class="muted">${item.peso} %</span></th>`).join('')}
          <th class="num">Final</th><th>Condición</th></tr></thead>
        <tbody>${filas}</tbody>
      </table>` : '<p class="muted">La sección no tiene estudiantes matriculados.</p>'}
      ${cerrada ? `<div class="totals">
        <div><span class="muted">Estudiantes</span><b>${estudiantes.length}</b></div>
        <div><span class="muted">Aprobados</span><b>${aprobados}</b></div>
        <div><span class="muted">Desaprobados</span><b>${estudiantes.length - aprobados}</b></div>
      </div>` : '<p class="muted">Borrador: el promedio final cuenta como 0 las evaluaciones sin nota. El acta oficial se emite al cerrarla.</p>'}
      <div class="signatures"><div>${escape(seccion.docente)}<br>Docente</div><div>Secretaría académica</div></div>`,
  });
}

// CSV para Excel: separador «;», BOM UTF-8 y neutralización de fórmulas.
function csv({ seccion, evaluaciones, estudiantes }) {
  const cell = (value) => {
    let text = value === null || value === undefined ? '' : String(value);
    if (/^[=+\-@\t\r]/.test(text)) text = `'${text}`;
    return /[";\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
  };
  const number = (value) => (value === null || value === undefined ? '' : Number(value).toFixed(2).replace('.', ','));
  const rows = [
    ['DNI', 'Apellidos', 'Nombres', ...evaluaciones.map((item) => `${item.nombre} (${item.peso} %)`), 'Promedio', 'Condición'],
    ...estudiantes.map((fila) => [
      fila.dni, fila.apellidos, fila.nombres, ...fila.notas.map(number),
      number(seccion.acta_cerrada ? fila.promedio_final : fila.promedio_acumulado), fila.estado,
    ]),
  ];
  return `﻿${rows.map((row) => row.map(cell).join(';')).join('\r\n')}\r\n`;
}

module.exports = { csv, html };
