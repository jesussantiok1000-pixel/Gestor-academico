export const $ = (selector, scope = document) => scope.querySelector(selector);
const entities = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };
export const escape = (value) => String(value ?? '').replace(/[&<>"']/g, (char) => entities[char]);
export const icon = (name) => `<i class="bi bi-${name}" aria-hidden="true"></i>`;
export const formatNumber = new Intl.NumberFormat('es', { maximumFractionDigits: 2 });
export const formatGrade = new Intl.NumberFormat('es', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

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
