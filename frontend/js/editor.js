import { api } from './api.js';
import { validate } from './validaciones.js';
import { $, fillOptions, notify } from './vista.js';

const dialog = $('#editor');
const form = $('#record-form');
const fieldsElement = $('#form-fields');
const generalError = $('#form-error');
const save = $('#save');
let current;

function fieldMarkup(field) {
  const id = `field-${field.name}`;
  const cssClass = field.options ? 'form-select' : 'form-control';
  const attributes = `id="${id}" name="${field.name}" class="${cssClass}" aria-describedby="${id}-error" required disabled`;
  const number = field.type === 'number';
  const input = field.options
    ? `<select ${attributes}><option value="">Cargando opciones…</option></select>`
    : `<input ${attributes} type="${field.type || 'text'}" autocomplete="off"
        ${number ? `min="${field.min}" max="${field.max}" step="${field.step}"` : `maxlength="${field.max}"`}
        ${field.digits ? 'inputmode="numeric"' : ''}>`;
  return `<div class="col-12 col-sm-6">
    <label class="form-label" for="${id}">${field.label}</label>${input}
    <div class="invalid-feedback" id="${id}-error"></div>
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
    input.setAttribute('aria-invalid', Boolean(message));
    $(`#${input.id}-error`).textContent = message;
  }
}

export async function openEditor(key, module, id, reload) {
  if (dialog.open) return;
  const controller = new AbortController();
  current = { key, module, id, reload, controller, saving: false };
  $('#editor-title').textContent = `${id ? 'Editar' : 'Registrar'} ${module.singular}`;
  save.textContent = id ? 'Guardar cambios' : 'Registrar';
  fieldsElement.innerHTML = module.fields.map(fieldMarkup).join('');
  showError();
  save.disabled = true;
  dialog.showModal();

  try {
    const { signal } = controller;
    const [record, ...options] = await Promise.all([
      id ? api(`/${key}/${id}`, { signal }) : { datos: {} },
      ...module.fields.filter((field) => field.options).map(async (field) => ({
        field,
        ...await api(`/opciones/${field.options}`, { signal }),
      })),
    ]);
    if (signal.aborted) return;
    const missing = options.filter(({ datos }) => !datos.length);
    for (const { field, datos } of options) {
      fillOptions(form.elements.namedItem(field.name), datos, datos.length ? 'Selecciona una opción' : 'Sin registros disponibles');
    }
    for (const [name, value] of Object.entries(record.datos)) {
      const input = form.elements.namedItem(name);
      if (input) input.value = value;
    }
    if (missing.length) {
      showError(`Registra primero en: ${missing.map(({ field }) => field.options).join(', ')}.`);
      return;
    }
    for (const input of fieldsElement.querySelectorAll('input, select')) input.disabled = false;
    save.disabled = false;
    $('input, select', fieldsElement)?.focus();
  } catch (error) {
    if (!controller.signal.aborted) showError(error.message);
  }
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
  const { key, module, id, reload } = current;
  showError();
  const { values, errors } = validate(form, module.fields);
  setErrors(errors);
  if (Object.keys(errors).length) {
    $('.is-invalid', form)?.focus();
    return;
  }

  current.saving = true;
  save.disabled = true;
  try {
    await api(id ? `/${key}/${id}` : `/${key}`, { method: id ? 'PUT' : 'POST', data: values });
    dialog.close();
    notify(id ? 'Cambios guardados.' : 'Registro creado.');
    reload();
  } catch (error) {
    setErrors(error.fields);
    showError(error.message);
    $('.is-invalid', form)?.focus();
  } finally {
    current.saving = false;
    save.disabled = false;
  }
});

const confirmation = $('#confirm');

export function confirmRemoval(key, module, record, reload) {
  if (confirmation.open) return;
  $('#confirm-description').textContent = `¿Eliminar ${module.label(record)}? Esta acción es permanente.`;
  confirmation.returnValue = '';
  confirmation.showModal();
  confirmation.addEventListener('close', async () => {
    if (confirmation.returnValue !== 'eliminar') return;
    try {
      await api(`/${key}/${record.id}`, { method: 'DELETE' });
      notify('Registro eliminado.');
      reload();
    } catch (error) {
      notify(error.message, true);
    }
  }, { once: true });
}
