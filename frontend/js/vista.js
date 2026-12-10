export const $ = (selector, scope = document) => scope.querySelector(selector);
const entities = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
export const escape = (value) => String(value ?? '').replace(/[&<>"']/g, (char) => entities[char]);
const aulaIcons = {
  'grid-1x2': 'panel', building: 'facultad', mortarboard: 'carrera', people: 'estudiantes',
  'person-video3': 'docentes', journals: 'cursos', calendar3: 'periodos',
  'grid-3x3-gap': 'secciones', 'person-check': 'matriculas', 'clipboard-check': 'notas',
  'clipboard-data': 'notas', 'bar-chart-line': 'reportes', 'person-gear': 'usuarios', 'shield-check': 'auditoria',
};
export function icon(name) {
  return Object.hasOwn(aulaIcons, name)
    ? `<svg class="aula-icon" aria-hidden="true" focusable="false"><use href="/iconos-aula.svg#${aulaIcons[name]}"/></svg>`
    : `<i class="bi bi-${escape(name)}" aria-hidden="true"></i>`;
}
export const formatNumber = new Intl.NumberFormat('es', { maximumFractionDigits: 2 });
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

export function loadingError(container, message, retry) {
  container.innerHTML = `<p class="empty" role="alert">${escape(message)} <button type="button" class="btn btn-secondary btn-sm">Reintentar</button></p>`;
  $('button', container).addEventListener('click', retry);
}
