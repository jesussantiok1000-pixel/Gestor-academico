// Vista genérica de un módulo: búsqueda, filtros, tabla paginada y acciones por fila.
import { api } from './api.js';
import { openDetails } from './detalle.js';
import { confirmRemoval, openEditor } from './editor.js';
import { $, badge, escape, fillOptions, formatDate, formatDateTime, formatNumber, grade, icon } from './vista.js';

export function formatCell(record, [, field, format]) {
  const value = typeof field === 'function' ? field(record) : record[field];
  if (format === 'badge') return badge(value);
  if (format === 'grade') return `<span class="note ${value !== null && value !== undefined && value < 11 ? 'is-low' : ''}">${grade(value)}</span>`;
  if (format === 'date') return escape(formatDate(value));
  if (format === 'datetime') return escape(formatDateTime(value));
  if (format === 'code') return `<code class="detail-code">${escape(value)}</code>`;
  return escape(value ?? '—');
}

export function showRecords(main, key, module, user, signal) {
  const can = (roles) => !roles || roles.includes(user.rol);
  const canCreate = !module.readonly && can(module.writeRoles || module.roles);
  const canEdit = canCreate && module.editable !== false;
  const canDelete = !module.readonly && can(module.deleteRoles || module.writeRoles || module.roles);
  const filters = module.filters || [];

  main.innerHTML = `
    <div class="heading page-heading">
      <div><h1>${escape(module.title)}</h1><p>${escape(module.description)}</p></div>
      <div class="page-actions">
        ${module.back ? `<a class="btn btn-secondary" href="${escape(module.back.href)}">${escape(module.back.label)}</a>` : ''}
        ${canCreate ? `<button class="btn btn-primary" type="button" id="new-record">${icon('plus-lg')} Registrar ${module.singular}</button>` : ''}
      </div>
    </div>
    <section class="table-panel" aria-label="Registro de ${module.title.toLowerCase()}">
      <div class="table-tools">
        <form class="search" role="search">
          ${filters.map((filter) => `
            <label class="visually-hidden" for="filter-${filter.name}">${filter.label}</label>
            <select class="form-select" id="filter-${filter.name}" name="${filter.name}">
              <option value="">${filter.label}: todos</option>
              ${(filter.choices || []).map(([value, label]) => `<option value="${escape(value)}">${escape(label)}</option>`).join('')}
            </select>`).join('')}
          <label class="visually-hidden" for="search-query">${module.search}</label>
          <input class="form-control" id="search-query" type="search" maxlength="100" placeholder="${module.search}">
          <button class="btn btn-secondary" type="submit">${icon('search')} Buscar</button>
        </form>
        <p class="table-status" role="status" id="table-status"></p>
      </div>
      <div id="table-content"></div>
    </section>`;
  const status = $('#table-status', main);
  const content = $('#table-content', main);
  const form = $('.search', main);
  let params = { q: '' };
  let page = 1;
  let activeRequest;
  let records = [];
  signal.addEventListener('abort', () => activeRequest?.abort(), { once: true });

  for (const filter of filters.filter((item) => item.options)) {
    api(`/opciones/${filter.options}`, { signal }).then(({ datos }) => {
      const select = form.elements.namedItem(filter.name);
      fillOptions(select, datos, `${filter.label}: todos`);
    }).catch(() => {});
  }

  function actionsFor(record) {
    const buttons = [`<button class="icon-button" type="button" data-action="view" data-id="${record.id}" title="Consultar" aria-label="Consultar ${escape(module.label(record))}">${icon('eye')}</button>`];
    for (const extra of module.rowActions || []) {
      if (extra.when && !extra.when(record)) continue;
      if (extra.href) {
        buttons.push(`<a class="icon-button" href="${extra.href(record)}" title="${extra.label}" aria-label="${extra.label}: ${escape(module.label(record))}">${icon(extra.icon)}</a>`);
      } else if (canCreate) {
        buttons.push(`<button class="icon-button" type="button" data-action="${extra.action}" data-id="${record.id}" title="${extra.label}" aria-label="${extra.label}: ${escape(module.label(record))}">${icon(extra.icon)}</button>`);
      }
    }
    if (canEdit) buttons.push(`<button class="icon-button" type="button" data-action="edit" data-id="${record.id}" title="Editar" aria-label="Editar ${escape(module.label(record))}">${icon('pencil')}</button>`);
    if (canDelete) buttons.push(`<button class="icon-button delete" type="button" data-action="delete" data-id="${record.id}" title="Eliminar" aria-label="Eliminar ${escape(module.label(record))}">${icon('trash3')}</button>`);
    return buttons.join('');
  }

  async function load() {
    if (signal.aborted) return;
    activeRequest?.abort();
    activeRequest = new AbortController();
    const active = activeRequest.signal;
    status.textContent = 'Cargando…';
    content.setAttribute('aria-busy', 'true');
    try {
      const query = new URLSearchParams({ ...Object.fromEntries(Object.entries(params).filter(([, value]) => value !== '')), ...module.fixedFilters, pagina: page });
      const { datos, paginacion: { total, limite } } = await api(`/${key}?${query}`, { signal: active });
      if (active.aborted) return;
      const pages = Math.max(1, Math.ceil(total / limite));
      if (page > pages) {
        page = pages;
        return load();
      }

      records = datos;
      status.textContent = `${formatNumber.format(total)} ${total === 1 ? 'registro' : 'registros'}`;
      if (!datos.length) {
        const filtered = Object.values(params).some(Boolean);
        content.innerHTML = `<p class="empty">${filtered ? 'No hay resultados para esta búsqueda.' : canCreate ? `Aún no hay registros. Selecciona «Registrar ${module.singular}» para empezar.` : 'Aún no hay registros.'}</p>`;
        return;
      }

      content.innerHTML = `
        <div class="table-responsive" tabindex="0" role="region" aria-label="Tabla de ${module.title.toLowerCase()}">
          <table class="table">
            <thead><tr>${module.columns.map(([title]) => `<th scope="col">${title}</th>`).join('')}<th scope="col">Acciones</th></tr></thead>
            <tbody>${datos.map((record) => `<tr>
              ${module.columns.map((column) => `<td>${formatCell(record, column)}</td>`).join('')}
              <td>${actionsFor(record)}</td>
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
        content.innerHTML = `<p class="empty" role="alert">${escape(error.message)} <button type="button" class="btn btn-secondary btn-sm" data-retry>Reintentar</button></p>`;
      }
    } finally {
      if (!active.aborted) content.setAttribute('aria-busy', 'false');
    }
  }

  form.addEventListener('submit', (event) => {
    event.preventDefault();
    params = { q: $('#search-query', main).value.trim() };
    for (const filter of filters) params[filter.name] = form.elements.namedItem(filter.name).value;
    page = 1;
    load();
  });
  form.addEventListener('change', (event) => {
    if (event.target.tagName === 'SELECT') form.requestSubmit();
  });
  $('#new-record', main)?.addEventListener('click', () => openEditor(key, module, undefined, load));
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
    const { action } = button.dataset;
    if (action === 'view') return openDetails(key, module, record.id, record);
    if (action === 'edit') return openEditor(key, module, record.id, load);
    if (action === 'delete') return confirmRemoval(key, module, record, load);
    return module.rowActions?.find((item) => item.action === action)?.run(record, load);
  });
  load();
}
