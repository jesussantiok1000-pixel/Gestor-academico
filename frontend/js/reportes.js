// Reportes institucionales: ranking del periodo, boletas y actas (servicio Express).
import { api } from './api.js';
import { academicFilters, bindAcademicFilters } from './filtros-academicos.js';
import { $, escape, fillOptions, grade, icon, loadingError, skeleton } from './vista.js';

export function showReports(main, _user, signal) {
  main.innerHTML = `
    <div class="heading"><h1>Reportes</h1><p>Documentos y estadísticas generados por el servicio de reportes (Express.js).</p></div>
    <div class="dashboard-sections">
      <section class="panel" aria-labelledby="ranking-title">
        <div class="d-flex justify-content-between align-items-center gap-2 flex-wrap">
          <h2 id="ranking-title" class="m-0">Ranking del periodo</h2>
          <label class="visually-hidden" for="ranking-period">Periodo</label>
          <select class="form-select w-auto" id="ranking-period"><option value="">Periodo vigente</option></select>
          ${academicFilters('ranking')}
        </div>
        <p class="section-caption">Diez mejores promedios ponderados por créditos.</p>
        <div id="ranking" aria-live="polite"></div>
      </section>
      <div class="d-grid gap-3 align-content-start">
        <form class="panel" id="report-form" novalidate aria-labelledby="report-title">
          <h2 id="report-title">Boleta de notas</h2>
          <label class="form-label" for="report-student">Estudiante</label>
          <select class="form-select mb-2" id="report-student" required><option value="">Cargando…</option></select>
          <label class="form-label" for="report-period">Periodo</label>
          <select class="form-select mb-3" id="report-period"><option value="">Periodo vigente</option></select>
          <p class="form-error" id="report-error" hidden></p>
          <button class="btn btn-primary" type="submit">${icon('printer')} Abrir boleta</button>
        </form>
        <form class="panel" id="record-form-report" novalidate aria-labelledby="record-title">
          <h2 id="record-title">Acta de sección</h2>
          <label class="form-label" for="record-section">Sección</label>
          <select class="form-select mb-3" id="record-section" required><option value="">Cargando…</option></select>
          <p class="form-error" id="record-error" hidden></p>
          <div class="d-flex gap-2 flex-wrap">
            <button class="btn btn-primary" type="submit" value="html">${icon('printer')} Ver acta</button>
            <button class="btn btn-secondary" type="submit" value="csv">${icon('filetype-csv')} Descargar CSV</button>
          </div>
        </form>
      </div>
    </div>`;

  const rankingPeriod = $('#ranking-period', main);
  const ranking = $('#ranking', main);
  const scope = bindAcademicFilters(main, 'ranking', signal, loadRanking);
  let request;
  Promise.all([
    api('/opciones/periodos', { signal }), api('/opciones/estudiantes', { signal }), api('/opciones/secciones', { signal }),
  ]).then(([periodos, estudiantes, secciones]) => {
    fillOptions(rankingPeriod, periodos.datos, 'Periodo vigente');
    fillOptions($('#report-period', main), periodos.datos, 'Periodo vigente');
    fillOptions($('#report-student', main), estudiantes.datos, 'Selecciona un estudiante');
    fillOptions($('#record-section', main), secciones.datos, 'Selecciona una sección');
  }).catch(() => {});

  async function loadRanking() {
    request?.abort();
    request = new AbortController();
    const active = AbortSignal.any([signal, request.signal]);
    ranking.innerHTML = skeleton('table', 4);
    try {
      const query = new URLSearchParams({ periodo_id: rankingPeriod.value || '0', ...scope() });
      const { datos } = await api(`/reportes/ranking?${query}`, { signal: active });
      if (active.aborted) return;
      ranking.innerHTML = datos.ranking.length ? `<div class="table-responsive"><table class="table">
        <thead><tr><th>#</th><th>Estudiante</th><th>Cursos</th><th>Créditos</th><th>Promedio</th></tr></thead>
        <tbody>${datos.ranking.map((r) => `<tr><td>${r.puesto}</td><td>${escape(r.estudiante)}<br><small class="text-secondary">${escape(r.dni)} · ${escape(r.carrera)}</small></td>
          <td>${r.cursos}</td><td>${r.creditos}</td><td><b>${grade(r.promedio)}</b></td></tr>`).join('')}</tbody></table></div>`
        : '<p class="empty">Aún no hay notas en este periodo.</p>';
    } catch (error) {
      if (!active.aborted) loadingError(ranking, error.message, loadRanking);
    }
  }
  rankingPeriod.addEventListener('change', loadRanking);
  loadRanking();

  $('#report-form', main).addEventListener('submit', (event) => {
    event.preventDefault();
    const student = $('#report-student', main).value;
    const error = $('#report-error', main);
    error.hidden = Boolean(student);
    error.textContent = 'Selecciona un estudiante.';
    if (!student) return;
    const period = $('#report-period', main).value || 0;
    window.open(`/api/estudiantes/${student}/boleta?formato=html&periodo_id=${period}`, '_blank', 'noopener');
  });

  $('#record-form-report', main).addEventListener('submit', (event) => {
    event.preventDefault();
    const section = $('#record-section', main).value;
    const error = $('#record-error', main);
    error.hidden = Boolean(section);
    error.textContent = 'Selecciona una sección.';
    if (!section) return;
    const format = event.submitter?.value === 'csv' ? 'csv' : 'html';
    if (format === 'csv') location.href = `/api/secciones/${section}/acta?formato=csv`;
    else window.open(`/api/secciones/${section}/acta?formato=html`, '_blank', 'noopener');
  });
}
