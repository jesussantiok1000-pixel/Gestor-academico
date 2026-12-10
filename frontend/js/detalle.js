import { api } from './api.js';
import { formatCell } from './registros.js';
import { $, escape, skeleton } from './vista.js';

const dialog = $('#details');
const title = $('#details-title');
const content = $('#details-content');
let request;

$('[data-close]', dialog).addEventListener('click', () => dialog.close());
dialog.addEventListener('close', () => { if (!dialog.open) request?.abort(); });

export async function openDetails(resource, module, id, loaded) {
  if (dialog.open) return;
  request?.abort();
  request = new AbortController();
  const { signal } = request;
  title.textContent = `Consultar ${module.singular}`;
  content.innerHTML = skeleton('lines');
  dialog.showModal();
  try {
    // La auditoría no tiene consulta individual: se muestra la fila ya cargada.
    const { datos } = module.readonly ? { datos: loaded } : await api(`/${resource}/${id}`, { signal });
    if (signal.aborted) return;
    content.innerHTML = `<dl class="record-details">${module.columns.map((column) => (
      `<div><dt>${column[0]}</dt><dd>${formatCell(datos, column)}</dd></div>`
    )).join('')}</dl>${module.detailLink ? `<a class="btn btn-primary mt-3" href="${escape(module.detailLink.href(datos))}">${escape(module.detailLink.label)}</a>` : ''}`;
    $('a', content)?.addEventListener('click', () => dialog.close());
  } catch (error) {
    if (!signal.aborted) content.textContent = error.message;
  }
}
