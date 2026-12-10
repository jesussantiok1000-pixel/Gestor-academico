import { api } from './api.js';
import { $, escape, formatGrade } from './vista.js';

const dialog = $('#details');
const title = $('#details-title');
const content = $('#details-content');
let request;

$('[data-close]', dialog).addEventListener('click', () => dialog.close());
dialog.addEventListener('close', () => { if (!dialog.open) request?.abort(); });

export async function openDetails(resource, module, id) {
  if (dialog.open) return;
  request?.abort();
  request = new AbortController();
  const { signal } = request;
  title.textContent = `Consultar ${module.singular}`;
  content.textContent = 'Cargando registro…';
  dialog.showModal();
  try {
    const { datos } = await api(`/${resource}/${id}`, { signal });
    if (signal.aborted) return;
    content.innerHTML = `<dl class="record-details">${module.columns.map(([label, field]) => {
      const value = typeof field === 'function' ? field(datos) : datos[field];
      return `<div><dt>${label}</dt><dd>${escape(field === 'calificacion' ? formatGrade.format(value) : value)}</dd></div>`;
    }).join('')}</dl>`;
  } catch (error) {
    if (!signal.aborted) content.textContent = error.message;
  }
}
