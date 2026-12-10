// Arranque de la aplicación: valida la sesión, arma el menú según el rol y enruta por hash.
import { api } from './api.js';
import { hasUnsavedGrades, showGrades } from './calificaciones.js';
import { showDashboard } from './dashboard.js';
import { openForm } from './editor.js';
import { curriculumModule, modules, navigation, views } from './modulos.js';
import { showRecords } from './registros.js';
import { showReports } from './reportes.js';
import { $, escape, icon, loadingError, notify } from './vista.js';

const main = $('#contenido');
const menu = $('#menu');
const toggle = $('#menu-toggle');
const now = new Date();
$('#today').textContent = new Intl.DateTimeFormat('es', { day: 'numeric', month: 'long', year: 'numeric' }).format(now);
$('#today').dateTime = new Intl.DateTimeFormat('fr-CA', { year: 'numeric', month: '2-digit', day: '2-digit' }).format(now);

const { datos: user } = await api('/auth/sesion');
const allowed = navigation.filter(([, item]) => item.roles.includes(user.rol));
const studentTitle = user.rol === 'ESTUDIANTE' ? 'Mi avance' : user.rol === 'DOCENTE' ? 'Mis secciones' : null;

menu.innerHTML = allowed.map(([key, item]) => (
  `<a href="#${key}">${icon(item.icon)}${escape(key === 'dashboard' && studentTitle ? studentTitle : item.title)}</a>`
)).join('');
$('#user-name').textContent = user.nombre;
$('#user-role').textContent = user.rol_nombre;
document.body.hidden = false;

function mobileMenu(open) {
  menu.classList.toggle('is-open', open);
  toggle.setAttribute('aria-expanded', String(open));
}
toggle.addEventListener('click', () => mobileMenu(!menu.classList.contains('is-open')));
$('.skip-link').addEventListener('click', (event) => {
  event.preventDefault();
  main.focus();
  main.scrollIntoView();
});

$('#logout').addEventListener('click', async () => {
  if (hasUnsavedGrades() && !window.confirm('Hay notas sin guardar. ¿Salir de todos modos?')) return;
  await api('/auth/logout', { method: 'POST' }).catch(() => {});
  location.replace('/login.html');
});

$('#change-password').addEventListener('click', () => openForm({
  title: 'Cambiar mi contraseña', submitLabel: 'Actualizar',
  fields: [
    { name: 'actual', label: 'Contraseña actual', type: 'password', wide: true },
    { name: 'nueva', label: 'Nueva contraseña', type: 'password', policy: true, wide: true, help: 'De 10 a 72 caracteres, con letras y números.' },
    { name: 'confirmacion', label: 'Repite la nueva contraseña', type: 'password', wide: true },
  ],
  rules: [(v) => v.nueva && v.confirmacion !== v.nueva && ['confirmacion', 'Las contraseñas no coinciden.']],
  submit: ({ actual, nueva }) => api('/auth/clave', { method: 'PUT', data: { actual, nueva } }),
  success: 'Contraseña actualizada. Las demás sesiones se cerraron.',
}));

let route;
let lastHash = location.hash;
async function showCurriculum(id, signal) {
  main.innerHTML = '<p role="status">Cargando plan de estudios…</p>';
  try {
    const { datos } = await api(`/carreras/${id}`, { signal });
    if (!signal.aborted) showRecords(main, 'plan-estudios', curriculumModule(datos), user, signal);
  } catch (error) {
    if (!signal.aborted) loadingError(main, error.message, () => showCurriculum(id, signal));
  }
}
function render(focus = false) {
  lastHash = location.hash;
  const [hash, param] = location.hash.slice(1).split('/');
  const entry = allowed.find(([key]) => key === hash) || allowed[0];
  const [key, item] = entry;
  const label = key === 'dashboard' && studentTitle ? studentTitle : item.title;
  route?.abort();
  route = new AbortController();
  $('#location-label').textContent = label;
  document.title = `${label} · Aula`;
  for (const link of menu.querySelectorAll('a')) {
    if (link.hash === `#${key}`) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  mobileMenu(false);

  if (key === 'carreras' && /^[1-9]\d{0,9}$/.test(param || '')) showCurriculum(param, route.signal);
  else if (Object.hasOwn(modules, key)) showRecords(main, key, modules[key], user, route.signal);
  else if (item === views.notas) showGrades(main, user, route.signal, /^\d+$/.test(param || '') ? param : '');
  else if (item === views.reportes) showReports(main, user, route.signal);
  else showDashboard(main, user, route.signal);

  if (focus) {
    main.focus();
    window.scrollTo(0, 0);
  }
}

window.addEventListener('hashchange', () => {
  if (hasUnsavedGrades() && !window.confirm('Hay notas sin guardar. ¿Salir de todos modos?')) {
    history.replaceState(null, '', lastHash || '#');
    notify('Guarda las notas antes de cambiar de pantalla.', true);
    return;
  }
  render(true);
});
render();
