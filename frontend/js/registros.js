import { api } from './api.js';
import { openDetails } from './detalle.js';
import { confirmRemoval, openEditor } from './editor.js';
import { openAverages } from './promedios.js';
import { $, escape, formatGrade, formatNumber, icon } from './vista.js';

function cells(record, columns) {
  return columns.map(([, field]) => {
    if (field === 'calificacion') {
      return `<td><span class="note ${record.calificacion < 11 ? 'is-low' : ''}">${formatGrade.format(record.calificacion)}</span></td>`;
    }
    return `<td>${escape(typeof field === 'function' ? field(record) : record[field])}</td>`;
  }).join('');
}

export function showRecords(main, key, module, signal) {
  main.innerHTML = `
    <div class="heading page-heading">
      <div><h1>${module.title}</h1><p>${module.description}</p></div>
      <div class="page-actions">
        ${key === 'notas' ? `<button class="btn btn-secondary" type="button" id="show-averages">${icon('bar-chart')} Promedios</button>` : ''}
        <button class="btn btn-primary" type="button" id="new-record">${icon('plus-lg')} Registrar ${module.singular}</button>
      </div>
    </div>
    <section class="table-panel" aria-label="Registro de ${module.title.toLowerCase()}">
      <div class="table-tools">
        <form class="search" role="search">
          <label class="visually-hidden" for="search-query">${module.search}</label>
          <input class="form-control" id="search-query" type="search" maxlength="100" placeholder="${module.search}">
          <button class="btn btn-secondary" type="submit">Buscar</button>
        </form>
        <p class="table-status" role="status" id="table-status"></p>
      </div>
      <div id="table-content"></div>
    </section>`;
  const status = $('#table-status', main);
  const content = $('#table-content', main);
  const input = $('#search-query', main);
  let query = '';
  let page = 1;
  let activeRequest;
  let records = [];
  signal.addEventListener('abort', () => activeRequest?.abort(), { once: true });

  async function load() {
    if (signal.aborted) return;
    activeRequest?.abort();
    activeRequest = new AbortController();
    const active = activeRequest.signal;
    status.textContent = 'Cargando…';
    content.setAttribute('aria-busy', 'true');
    try {
      const params = new URLSearchParams({ q: query, pagina: page });
      const { datos, paginacion: { total, limite } } = await api(`/${key}?${params}`, { signal: active });
      if (active.aborted) return;
      const pages = Math.max(1, Math.ceil(total / limite));
      if (page > pages) {
        page = pages;
        return load();
      }

      records = datos;
      status.textContent = `${formatNumber.format(total)} ${total === 1 ? 'registro' : 'registros'}`;
      if (!datos.length) {
        content.innerHTML = `<p class="empty">${query ? 'No hay resultados para esta búsqueda.' : `Aún no hay registros. Selecciona «Registrar ${module.singular}» para empezar.`}</p>`;
        return;
      }

      content.innerHTML = `
        <div class="table-responsive" tabindex="0" role="region" aria-label="Tabla de ${module.title.toLowerCase()}">
          <table class="table">
            <thead><tr>${module.columns.map(([title]) => `<th scope="col">${title}</th>`).join('')}<th scope="col">Acciones</th></tr></thead>
            <tbody>${datos.map((record) => `<tr>
              ${cells(record, module.columns)}
              <td>
                <button class="icon-button" type="button" data-action="view" data-id="${record.id}" title="Consultar" aria-label="Consultar ${escape(module.label(record))}">${icon('eye')}</button>
                <button class="icon-button" type="button" data-action="edit" data-id="${record.id}" title="Editar" aria-label="Editar ${escape(module.label(record))}">${icon('pencil')}</button>
                <button class="icon-button delete" type="button" data-action="delete" data-id="${record.id}" title="Eliminar" aria-label="Eliminar ${escape(module.label(record))}">${icon('trash3')}</button>
              </td>
            </tr>`).join('')}</tbody>
          </table>
        </div>
        ${pages > 1 ? `<nav class="pagination-bar" aria-label="Páginas de resultados">
          <button class="btn btn-secondary" data-page="${page - 1}" ${page === 1 ? 'disabled' : ''}>Anterior</button>
          <span class="table-status">Página ${page} de ${pages}</span>
          <button class="btn btn-secondary" data-page="${page + 1}" ${page === pages ? 'disabled' : ''}>Siguiente</button>
        </nav>` : ''}`;
    } catch (error) {
      if (!active.aborted) {
        records = [];
        status.textContent = '';
        content.innerHTML = `<p class="empty" role="alert">${escape(error.message)} <button type="button" class="btn btn-secondary" data-retry>Reintentar</button></p>`;
      }
    } finally {
      if (!active.aborted) content.setAttribute('aria-busy', 'false');
    }
  }

  $('.search', main).addEventListener('submit', (event) => {
    event.preventDefault();
    query = input.value.trim();
    page = 1;
    load();
  });
  $('#new-record', main).addEventListener('click', () => openEditor(key, module, undefined, load));
  $('#show-averages', main)?.addEventListener('click', openAverages);
  content.addEventListener('click', (event) => {
    const button = event.target.closest('button');
    if (!button) return;
    if (button.dataset.page) {
      page = Number(button.dataset.page);
      return load();
    }
    if (Object.hasOwn(button.dataset, 'retry')) return load();

    const record = records.find(({ id }) => id === Number(button.dataset.id));
    if (!record) return;
    if (button.dataset.action === 'view') openDetails(key, module, record.id);
    if (button.dataset.action === 'edit') openEditor(key, module, record.id, load);
    if (button.dataset.action === 'delete') confirmRemoval(key, module, record, load);
  });
  load();
}
