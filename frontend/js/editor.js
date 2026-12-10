// Diálogo de formulario reutilizable: lo usan los CRUD y los formularios especiales
// (contraseñas, evaluaciones). También expone un diálogo de confirmación.
import { api } from './api.js';
import { validate } from './validaciones.js';
import { $, escape, fillOptions, notify } from './vista.js';

const dialog = $('#editor');
const form = $('#record-form');
const fieldsElement = $('#form-fields');
const generalError = $('#form-error');
const save = $('#save');
let current;

function fieldMarkup(field) {
  const id = `field-${field.name}`;
  const required = field.optional ? '' : 'required';
  const help = field.help ? `<div class="form-text" id="${id}-help">${escape(field.help)}</div>` : '';
  const describedBy = `${id}-error${field.help ? ` ${id}-help` : ''}`;
  const wide = field.wide ? 'col-12' : 'col-12 col-sm-6';
  if (field.type === 'checkbox') {
    return `<div class="${wide}"><div class="form-check form-switch mt-sm-4">
      <input class="form-check-input" type="checkbox" role="switch" id="${id}" name="${field.name}" disabled>
      <label class="form-check-label" for="${id}">${escape(field.label)}</label>
      <div class="invalid-feedback" id="${id}-error"></div></div></div>`;
  }
  const attributes = `id="${id}" name="${field.name}" aria-describedby="${describedBy}" ${required} disabled`;
  let input;
  if (field.options || field.choices) {
    const choices = (field.choices || []).map(([value, label]) => `<option value="${escape(value)}">${escape(label)}</option>`).join('');
    const empty = field.optional ? field.emptyLabel || 'Ninguno' : 'Selecciona una opción';
    input = `<select class="form-select" ${attributes}><option value="">${field.options ? 'Cargando opciones…' : empty}</option>${choices}</select>`;
  } else {
    const type = field.type || 'text';
    const limits = type === 'number' ? `min="${field.min}" max="${field.max}" step="${field.step}" inputmode="decimal"`
      : ['date', 'time'].includes(type) ? '' : `maxlength="${field.max}"`;
    const autocomplete = type === 'password' ? 'new-password' : 'off';
    input = `<input class="form-control" type="${type}" ${attributes} ${limits} autocomplete="${autocomplete}" ${field.digits ? 'inputmode="numeric"' : ''}>`;
  }
  return `<div class="${wide}">
    <label class="form-label" for="${id}">${escape(field.label)}${field.optional ? ' <span class="optional">(opcional)</span>' : ''}</label>${input}
    ${help}<div class="invalid-feedback" id="${id}-error"></div>
  </div>`;
}

function showError(message) {
  generalError.textContent = message || '';
  generalError.hidden = !message;
}

function setErrors(errors = {}) {
  for (const input of fieldsElement.querySelectorAll('input, select')) {
    const message = errors[input.name] || '';
    input.classList.toggle('is-invalid', Boolean(message));
    input.setAttribute('aria-invalid', String(Boolean(message)));
    $(`#${input.id}-error`).textContent = message;
  }
}

/**
 * Abre un formulario.
 * config = { title, submitLabel, fields, rules, values, load(signal) → { values }, submit(values), success }
 */
export async function openForm(config) {
  if (dialog.open) return;
  const controller = new AbortController();
  current = { ...config, controller, saving: false };
  $('#editor-title').textContent = config.title;
  save.textContent = config.submitLabel || 'Guardar';
  fieldsElement.innerHTML = config.fields.map(fieldMarkup).join('');
  showError();
  save.disabled = true;
  dialog.showModal();

  try {
    const { signal } = controller;
    const [loaded, ...options] = await Promise.all([
      config.load ? config.load(signal) : { values: config.values || {} },
      ...config.fields.filter((field) => field.options).map(async (field) => ({
        field, ...await api(`/opciones/${field.options}${field.optionsQuery || ''}`, { signal }),
      })),
    ]);
    if (signal.aborted) return;
    const missing = options.filter(({ field, datos }) => !datos.length && !field.optional);
    for (const { field, datos } of options) {
      fillOptions(form.elements.namedItem(field.name), datos,
        datos.length ? (field.optional ? field.emptyLabel || 'Ninguno' : 'Selecciona una opción') : 'Sin registros disponibles');
    }
    for (const field of config.fields) {
      const input = form.elements.namedItem(field.name);
      const value = loaded.values?.[field.name];
      if (field.type === 'checkbox') input.checked = value === undefined ? Boolean(field.default) : Boolean(value);
      else if (value !== undefined && value !== null) input.value = value;
      else if (field.default !== undefined) input.value = field.default;
    }
    if (missing.length) {
      showError(`Primero registra: ${missing.map(({ field }) => field.label.toLowerCase()).join(', ')}.`);
      return;
    }
    for (const input of fieldsElement.querySelectorAll('input, select')) input.disabled = false;
    save.disabled = false;
    $('input, select', fieldsElement)?.focus();
  } catch (error) {
    if (!controller.signal.aborted) showError(error.message);
  }
}

export function openEditor(key, module, id, reload) {
  const fields = module.fields.filter((field) => !(id && field.createOnly));
  return openForm({
    title: `${id ? 'Editar' : 'Registrar'} ${module.singular}`,
    submitLabel: id ? 'Guardar cambios' : 'Registrar',
    fields,
    rules: module.rules,
    load: id ? async (signal) => ({ values: (await api(`/${key}/${id}`, { signal })).datos }) : undefined,
    submit: (values) => api(id ? `/${key}/${id}` : `/${key}`, { method: id ? 'PUT' : 'POST', data: values }),
    success: id ? 'Cambios guardados.' : 'Registro creado.',
    done: reload,
  });
}

for (const button of dialog.querySelectorAll('[data-close]')) {
  button.addEventListener('click', () => { if (!current?.saving) dialog.close(); });
}
dialog.addEventListener('cancel', (event) => { if (current?.saving) event.preventDefault(); });
dialog.addEventListener('close', () => { if (!dialog.open) current?.controller.abort(); });
form.addEventListener('input', (event) => {
  if (event.target.classList.contains('is-invalid')) {
    event.target.classList.remove('is-invalid');
    event.target.removeAttribute('aria-invalid');
  }
});
form.addEventListener('submit', async (event) => {
  event.preventDefault();
  if (save.disabled || !current) return;
  showError();
  const { values, errors } = validate(form, current.fields, current.rules);
  setErrors(errors);
  if (Object.keys(errors).length) {
    $('.is-invalid', form)?.focus();
    return;
  }

  const active = current;
  active.saving = true;
  save.disabled = true;
  try {
    await active.submit(values);
    dialog.close();
    if (active.success) notify(active.success);
    active.done?.();
  } catch (error) {
    setErrors(error.fields);
    showError(error.message);
    $('.is-invalid', form)?.focus();
  } finally {
    active.saving = false;
    save.disabled = false;
  }
});

const confirmation = $('#confirm');

/** Pide confirmación. Devuelve true si la persona acepta. */
export function confirmar({ titulo, mensaje, boton = 'Eliminar', peligro = true }) {
  if (confirmation.open) return Promise.resolve(false);
  $('#confirm-title').textContent = titulo;
  $('#confirm-description').textContent = mensaje;
  const accept = $('#confirm-accept');
  accept.textContent = boton;
  accept.className = `btn ${peligro ? 'btn-danger' : 'btn-primary'}`;
  confirmation.returnValue = '';
  confirmation.showModal();
  return new Promise((resolve) => {
    confirmation.addEventListener('close', () => resolve(confirmation.returnValue === 'aceptar'), { once: true });
  });
}

export async function confirmRemoval(key, module, record, reload) {
  const ok = await confirmar({
    titulo: `Eliminar ${module.singular}`,
    mensaje: `¿Eliminar ${module.label(record)}? Esta acción es permanente y quedará registrada en la auditoría.`,
  });
  if (!ok) return;
  try {
    await api(`/${key}/${record.id}`, { method: 'DELETE' });
    notify('Registro eliminado.');
    reload();
  } catch (error) {
    notify(error.message, true);
  }
}
