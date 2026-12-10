// Panel de control según el rol: institucional (administración), docente o estudiante.
import { api } from './api.js';
import { academicFilters, bindAcademicFilters } from './filtros-academicos.js';
import { $, badge, escape, fillOptions, formatNumber, grade, icon, loadingError } from './vista.js';

const gradingBands = [['En riesgo', '0 a 10,99'], ['Suficiente', '11 a 13,99'], ['Bueno', '14 a 16,99'], ['Destacado', '17 a 20']];

function hero(title, value, caption, max = 20, suffix = '/ 20') {
  return `<section class="summary" aria-labelledby="summary-title">
    <div>
      <h2 id="summary-title">${title}</h2>
      <div class="hero-score">${value} <small>${suffix}</small></div>
      <p>${caption}</p>
    </div>
    <div class="summary-visual" aria-hidden="true">
      <meter min="0" max="${max}" value="${Number.parseFloat(String(value).replace(',', '.')) || 0}"></meter>
      <div class="scale">${[0, 0.25, 0.5, 0.75, 1].map((step) => `<span>${Math.round(max * step)}</span>`).join('')}</div>
    </div>
  </section>`;
}

function metrics(items) {
  return `<div class="metrics" aria-label="Indicadores">${items.map(([label, value, symbol, href]) => `
    <${href ? `a href="${href}"` : 'div'} class="metric">
      <span class="metric-icon">${icon(symbol)}</span>
      <span><b>${value}</b><small>${label}</small></span>
    </${href ? 'a' : 'div'}>`).join('')}</div>`;
}

function institutional(d) {
  const caption = d.matriculas
    ? `Promedio de ${formatNumber.format(d.matriculas)} matrículas del periodo ${escape(d.periodo.codigo)}.`
    : 'Aún no hay matrículas en este periodo.';
  return `
    ${hero('Promedio del periodo', grade(d.promedio), caption)}
    ${metrics([
      ['Estudiantes', formatNumber.format(d.estudiantes), 'people', '#estudiantes'],
      ['Docentes', formatNumber.format(d.docentes), 'person-video3', '#docentes'],
      ['Secciones', formatNumber.format(d.secciones), 'grid-3x3-gap', '#secciones'],
      ['Matrículas', formatNumber.format(d.matriculas), 'person-check', '#matriculas'],
    ])}
    <div class="dashboard-sections">
      <section class="panel" aria-labelledby="chart-title">
        <h2 id="chart-title">Rendimiento por matrícula</h2>
        <p class="section-caption">Promedio final o parcial de cada estudiante por curso.</p>
        <div class="chart">${gradingBands.map(([name, range], index) => `
          <div class="chart-row">
            <span>${name}<small>${range}</small></span>
            <progress max="${Math.max(1, d.matriculas)}" value="${d.distribucion[index]}" aria-hidden="true"></progress>
            <strong>${formatNumber.format(d.distribucion[index])}</strong>
          </div>`).join('')}
        </div>
        <p class="section-caption mt-3">Actas cerradas: <b>${d.actas_cerradas}</b> de ${d.secciones} · Aprobados: <b>${d.aprobados}</b> · Desaprobados: <b>${d.desaprobados}</b></p>
      </section>
      <section class="panel" aria-labelledby="occupancy-title">
        <h2 id="occupancy-title">Ocupación de secciones</h2>
        <p class="section-caption">Las secciones con más demanda del periodo.</p>
        <div class="chart occupancy">${d.ocupacion.map((s) => `
          <a class="chart-row is-link ${s.matriculados >= s.cupo ? 'is-full' : ''}" href="#notas/${s.id}">
            <span>${escape(s.curso_codigo)} ${escape(s.codigo)}<small>${escape(s.docente)}</small></span>
            <progress max="${s.cupo}" value="${s.matriculados}" aria-hidden="true"></progress>
            <strong>${s.matriculados}/${s.cupo}</strong>
          </a>`).join('') || '<p class="section-caption">Sin secciones en el periodo.</p>'}
        </div>
      </section>
    </div>`;
}

function teacher(d) {
  const { totales: t } = d;
  return `
    ${hero('Avance del registro de notas', `${t.avance}`, `${t.secciones} sección(es) y ${t.estudiantes} estudiante(s) en ${escape(d.periodo.codigo)}. Actas pendientes: ${t.actas_pendientes}.`, 100, '%')}
    <h2 class="section-title">Mis secciones</h2>
    <div class="card-grid">${d.secciones.map((s) => `
      <article class="panel section-card">
        <header><h3>${escape(s.curso)}</h3>${badge(s.acta_cerrada ? 'CERRADO' : 'ABIERTO')}</header>
        <p class="section-caption">${escape(s.curso_codigo)} · Sección ${escape(s.codigo)} · ${escape(s.dia_nombre)} ${s.hora_inicio}–${s.hora_fin} · ${escape(s.aula)}</p>
        <dl class="mini-stats">
          <div><dt>Estudiantes</dt><dd>${s.matriculados}/${s.cupo}</dd></div>
          <div><dt>Pesos</dt><dd class="${s.pesos === 100 ? '' : 'text-warning-emphasis'}">${formatNumber.format(s.pesos)} %</dd></div>
          <div><dt>Promedio</dt><dd>${grade(s.promedio)}</dd></div>
        </dl>
        <a class="btn btn-primary btn-sm" href="#notas/${s.id}">${icon('clipboard-data')} Registrar notas</a>
      </article>`).join('') || '<p class="empty">No tienes secciones asignadas en este periodo.</p>'}
    </div>`;
}

function student(d, history) {
  const r = d.resumen;
  return `
    ${hero('Mi promedio ponderado', grade(r.promedio_ponderado), `${r.cursos} curso(s) y ${r.creditos} créditos en ${escape(d.periodo?.codigo ?? '—')}. Créditos aprobados en total: ${history.resumen.creditos_aprobados}.`)}
    <section class="table-panel mt-4" aria-labelledby="courses-title">
      <div class="table-tools">
        <h2 id="courses-title" class="m-0">Mis cursos del periodo</h2>
        <a class="btn btn-secondary btn-sm" target="_blank" rel="noopener" href="/api/estudiantes/${d.estudiante.id}/boleta?formato=html&periodo_id=${d.periodo?.id ?? 0}">${icon('printer')} Boleta imprimible</a>
      </div>
      ${d.cursos.length ? `<div class="table-responsive"><table class="table">
        <thead><tr><th>Curso</th><th>Horario</th><th>Evaluaciones</th><th>Promedio</th><th>Condición</th></tr></thead>
        <tbody>${d.cursos.map((c) => `<tr>
          <td><b>${escape(c.curso)}</b><br><small class="text-secondary">${escape(c.curso_codigo)} · ${escape(c.docente)}</small></td>
          <td>${escape(c.horario)}<br><small class="text-secondary">${escape(c.aula)}</small></td>
          <td>${c.evaluaciones.map((e) => `${escape(e.evaluacion)}: <b>${grade(e.calificacion)}</b>`).join('<br>') || '—'}</td>
          <td><span class="note ${(c.promedio_final ?? c.promedio_parcial) < 11 ? 'is-low' : ''}">${grade(c.promedio_final ?? c.promedio_parcial)}</span></td>
          <td>${badge(c.estado)}</td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">No tienes cursos matriculados en este periodo.</p>'}
    </section>
    <section class="table-panel mt-4" aria-labelledby="history-title">
      <div class="table-tools"><h2 id="history-title" class="m-0">Historial académico</h2></div>
      ${history.cursos.length ? `<div class="table-responsive"><table class="table">
        <thead><tr><th>Periodo</th><th>Curso</th><th>Créditos</th><th>Nota</th><th>Condición</th></tr></thead>
        <tbody>${history.cursos.map((c) => `<tr><td>${escape(c.periodo)}</td><td>${escape(c.curso_codigo)} · ${escape(c.curso)}</td>
          <td>${c.creditos}</td><td>${grade(c.promedio_final ?? c.promedio_parcial)}</td><td>${badge(c.estado)}</td></tr>`).join('')}</tbody>
      </table></div>` : '<p class="empty">Sin historial.</p>'}
    </section>`;
}

export function showDashboard(main, user, signal) {
  const titles = { DOCENTE: ['Mis secciones', 'Avance del registro de notas de tus secciones.'], ESTUDIANTE: ['Mi avance', 'Tus cursos, notas e historial académico.'] };
  const [title, caption] = titles[user.rol] || ['Panel de control', 'Indicadores académicos del periodo.'];
  const institutionalView = !Object.hasOwn(titles, user.rol);
  main.innerHTML = `
    <div class="heading page-heading">
      <div><h1>${title}</h1><p>${caption}</p></div>
      <div class="page-actions">
        <label class="visually-hidden" for="dashboard-period">Periodo</label>
        <select class="form-select" id="dashboard-period"><option value="">Periodo vigente</option></select>
        ${institutionalView ? academicFilters('dashboard') : ''}
      </div>
    </div>
    <div id="dashboard-data" aria-busy="true"><p role="status">Cargando indicadores…</p></div>`;
  const container = $('#dashboard-data', main);
  const period = $('#dashboard-period', main);
  const scope = bindAcademicFilters(main, 'dashboard', signal, load);
  let request;
  api('/opciones/periodos', { signal }).then(({ datos }) => fillOptions(period, datos, 'Periodo vigente')).catch(() => {});
  period.addEventListener('change', load);

  async function load() {
    request?.abort();
    request = new AbortController();
    const active = AbortSignal.any([signal, request.signal]);
    container.setAttribute('aria-busy', 'true');
    try {
      const query = new URLSearchParams({ periodo_id: period.value || '0', ...scope() });
      const { datos } = await api(`/dashboard?${query}`, { signal: active });
      if (active.aborted) return;
      if (!datos.periodo && datos.tipo !== 'estudiante') {
        container.innerHTML = '<p class="empty">Registra un periodo académico para ver indicadores.</p>';
        return;
      }
      if (datos.tipo === 'docente') container.innerHTML = teacher(datos);
      else if (datos.tipo === 'estudiante') {
        const history = (await api(`/estudiantes/${datos.estudiante.id}/historial`, { signal: active })).datos;
        if (active.aborted) return;
        container.innerHTML = student(datos, history);
      } else container.innerHTML = institutional(datos);
    } catch (error) {
      if (!active.aborted) loadingError(container, error.message, load);
    } finally {
      if (!active.aborted) container.setAttribute('aria-busy', 'false');
    }
  }
  load();
}
