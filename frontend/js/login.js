import { api } from './api.js';
import { loadInstitution } from './identidad.js';
import { $ } from './vista.js';

const form = $('#login-form');
const submit = $('#login-submit');
const general = $('#login-error');
const toggle = $('#toggle-password');
const password = $('#clave');

loadInstitution().then(({ nombre }) => {
  document.title = `Iniciar sesión · ${nombre}`;
}).catch(() => {});

// Si ya hay una sesión activa, entra directamente al panel.
api('/auth/sesion', { redirect: false }).then(() => location.replace('/')).catch(() => {});

toggle.addEventListener('click', () => {
  const visible = password.type === 'text';
  password.type = visible ? 'password' : 'text';
  toggle.setAttribute('aria-pressed', String(!visible));
  toggle.setAttribute('aria-label', visible ? 'Mostrar contraseña' : 'Ocultar contraseña');
  toggle.innerHTML = `<svg class="aula-icon" aria-hidden="true" focusable="false"><use href="/iconos-aula.svg#${visible ? 'eye' : 'eye-off'}"/></svg>`;
});

function setError(input, message) {
  input.classList.toggle('is-invalid', Boolean(message));
  input.setAttribute('aria-invalid', String(Boolean(message)));
  $(`#${input.id}-error`).textContent = message || '';
}

form.addEventListener('input', (event) => setError(event.target, ''));
form.addEventListener('submit', async (event) => {
  event.preventDefault();
  general.hidden = true;
  const usuario = form.usuario.value.trim();
  const clave = form.clave.value;
  setError(form.usuario, usuario ? '' : 'Escribe tu usuario, DNI o correo.');
  setError(form.clave, clave ? '' : 'Escribe tu contraseña.');
  if (!usuario || !clave) {
    $('.is-invalid', form).focus();
    return;
  }

  submit.disabled = true;
  submit.textContent = 'Verificando…';
  try {
    await api('/auth/login', { method: 'POST', data: { usuario, clave }, redirect: false });
    location.replace('/');
  } catch (error) {
    general.textContent = error.message;
    general.hidden = false;
    form.clave.value = '';
    form.clave.focus();
  } finally {
    submit.disabled = false;
    submit.textContent = 'Ingresar';
  }
});
