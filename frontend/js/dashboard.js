import { api } from './api.js';
import { modules } from './modulos.js';
import { $, escape, formatGrade, formatNumber, icon } from './vista.js';

const gradingBands = [
  ['En riesgo', '0 a 10,99'],
  ['Suficiente', '11 a 13,99'],
  ['Bueno', '14 a 16,99'],
  ['Destacado', '17 a 20'],
];

export function showDashboard(main, signal) {
  main.innerHTML = `
    <div class="heading"><h1>Panel de control</h1><p>Resumen de la actividad académica.</p></div>
    <div id="dashboard-data" aria-busy="true"><p role="status">Cargando indicadores…</p></div>`;
  const container = $('#dashboard-data', main);

  async function load() {
    try {
      const { datos } = await api('/dashboard', { signal });
      if (signal.aborted) return;
      const count = formatNumber.format(datos.notas);
      const grade = datos.promedio === null ? '—' : formatGrade.format(datos.promedio);
      container.innerHTML = `
        <section class="summary" aria-labelledby="summary-title">
          <div>
            <h2 id="summary-title">Promedio general</h2>
            <div class="hero-score">${grade} <small>/ 20</small></div>
            <p>${datos.notas ? `Calculado con ${count} ${datos.notas === 1 ? 'calificación' : 'calificaciones'}.` : 'Aún no hay calificaciones registradas.'}</p>
          </div>
          <div class="summary-visual" aria-hidden="true">
            <meter min="0" max="20" value="${datos.promedio ?? 0}"></meter>
            <div class="scale"><span>0</span><span>5</span><span>10</span><span>15</span><span>20</span></div>
          </div>
        </section>
        <div class="metrics" aria-label="Totales por módulo">
          ${Object.entries(modules).map(([key, module]) => `
            <a class="metric" href="#${key}">
              <span class="metric-icon">${icon(module.icon)}</span>
              <span><b>${formatNumber.format(datos[key])}</b><small>${module.title}</small></span>
            </a>`).join('')}
        </div>
        <div class="dashboard-sections">
          <section class="panel" aria-labelledby="chart-title">
            <h2 id="chart-title">Distribución de calificaciones</h2>
            <p class="section-caption">Cantidad de notas por rango.</p>
            <div class="chart">${gradingBands.map(([name, range], index) => `
              <div class="chart-row">
                <span>${name}<small>${range}</small></span>
                <progress max="${Math.max(1, datos.notas)}" value="${datos.distribucion[index]}" aria-hidden="true"></progress>
                <strong>${formatNumber.format(datos.distribucion[index])}</strong>
              </div>`).join('')}
            </div>
          </section>
          <section class="panel" aria-labelledby="modules-title">
            <h2 id="modules-title">Módulos</h2>
            <div class="module-links">
              ${Object.entries(modules).map(([key, module]) => `
                <a class="module-link" href="#${key}"><span class="module-icon">${icon(module.icon)}</span>${module.title}${icon('chevron-right')}</a>`).join('')}
            </div>
          </section>
        </div>`;
    } catch (error) {
      if (signal.aborted) return;
      container.innerHTML = `<p role="alert">${escape(error.message)}</p><button type="button" class="btn btn-secondary">Reintentar</button>`;
      $('button', container).addEventListener('click', () => {
        container.setAttribute('aria-busy', 'true');
        container.innerHTML = '<p role="status">Cargando indicadores…</p>';
        load();
      });
    } finally {
      if (!signal.aborted) container.setAttribute('aria-busy', 'false');
    }
  }

  load();
}
