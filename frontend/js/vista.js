export const $ = (selector, scope = document) => scope.querySelector(selector);
const entities = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
export const escape = (value) => String(value ?? '').replace(/[&<>"']/g, (char) => entities[char]);
const aulaIcons = {
  'grid-1x2': 'panel', building: 'facultad', mortarboard: 'carrera', people: 'estudiantes',
  'person-video3': 'docentes', journals: 'cursos', calendar3: 'periodos',
  'grid-3x3-gap': 'secciones', 'person-check': 'matriculas', 'clipboard-check': 'notas',
  'clipboard-data': 'notas', 'bar-chart-line': 'reportes', 'person-gear': 'usuarios', 'shield-check': 'auditoria',
  eye: 'eye', 'eye-slash': 'eye-off', 'arrow-up-right': 'arrow-up-right', 'plus-lg': 'plus', search: 'search', pencil: 'pencil',
  trash3: 'trash', printer: 'printer', save: 'save', lock: 'lock', unlock: 'unlock', 'filetype-csv': 'csv',
};
export function icon(name) {
  return Object.hasOwn(aulaIcons, name)
    ? `<svg class="aula-icon" aria-hidden="true" focusable="false"><use href="/iconos-aula.svg#${aulaIcons[name]}"/></svg>`
    : `<i class="bi bi-${escape(name)}" aria-hidden="true"></i>`;
}
export const formatNumber = new Intl.NumberFormat('es', { maximumFractionDigits: 2, useGrouping: 'always' });
export const formatGrade = new Intl.NumberFormat('es', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const dateFormat = new Intl.DateTimeFormat('es', { day: '2-digit', month: 'short', year: 'numeric', timeZone: 'UTC' });
const dateTimeFormat = new Intl.DateTimeFormat('es', { dateStyle: 'medium', timeStyle: 'short' });

export const grade = (value) => (value === null || value === undefined ? '—' : formatGrade.format(value));
export const formatDate = (value) => (value ? dateFormat.format(new Date(`${value}T00:00:00Z`)) : '—');
export const formatDateTime = (value) => (value ? dateTimeFormat.format(new Date(value)) : '—');

const estados = {
  MATRICULADO: ['En curso', 'info'], RETIRADO: ['Retirado', 'muted'], APROBADO: ['Aprobado', 'ok'], DESAPROBADO: ['Desaprobado', 'bad'],
  PLANIFICADO: ['Planificado', 'muted'], ABIERTO: ['Abierto', 'ok'], CERRADO: ['Cerrado', 'bad'],
};
export function badge(value) {
  const [label, tone] = estados[value] || [value, 'muted'];
  return `<span class="badge-state is-${tone}">${escape(label)}</span>`;
}

export function fillOptions(select, data, placeholder) {
  select.replaceChildren(new Option(placeholder, ''), ...data.map(({ id, etiqueta }) => new Option(etiqueta, id)));
}

let noticeTimer;
export function notify(message, isError = false) {
  const notice = $('#notification');
  clearTimeout(noticeTimer);
  notice.dataset.error = isError;
  notice.textContent = message;
  noticeTimer = setTimeout(() => { notice.textContent = ''; }, isError ? 8500 : 4000);
}

const bar = (width = 'wide') => `<span class="sk sk-${width}"></span>`;
const skeletonRows = (count) => Array.from({ length: count }, () =>
  `<div class="skeleton-row">${bar()}${bar()}${bar()}${bar()}</div>`).join('');

// Siluetas de carga: copian la forma del contenido real para que nada salte al llegar los datos.
export function skeleton(kind = 'table', rows = 6) {
  const status = '<p class="visually-hidden" role="status">Cargando…</p>';
  if (kind === 'dashboard') {
    return `${status}<div class="skeleton" aria-hidden="true">
      <span class="sk sk-block"></span>
      <div class="skeleton-metrics">${'<span class="sk sk-metric"></span>'.repeat(4)}</div>
      <span class="sk sk-chart"></span></div>`;
  }
  if (kind === 'lines') {
    return `${status}<div class="skeleton" aria-hidden="true">${bar('title')}${bar('wide')}${bar('mid')}${bar('short')}</div>`;
  }
  return `${status}<div class="skeleton-table" aria-hidden="true">${skeletonRows(rows)}</div>`;
}

const alertGlyph = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 6v7M12 17.5v.01"/></svg>';

// Error de carga: la silueta queda quieta y punteada, con el mensaje y el reintento encima.
export function loadingError(container, message, retry) {
  container.innerHTML = `<div class="load-error">
    <p class="load-error-message empty" role="alert"><span class="load-error-icon">${alertGlyph}</span>${escape(message)}
      <button type="button" class="btn btn-secondary btn-sm">Reintentar</button></p>
    <div class="skeleton-table" aria-hidden="true">${skeletonRows(3)}</div></div>`;
  $('button', container).addEventListener('click', retry);
}
