// Arranque de la aplicación: valida la sesión, arma el menú según el rol y enruta por hash.
import { api } from './api.js';
import { bindModuleSearch } from './buscar-modulos.js';
import { hasUnsavedGrades, showGrades } from './calificaciones.js';
import { showDashboard } from './dashboard.js';
import { openForm } from './editor.js';
import { curriculumModule, modules, navigation, views } from './modulos.js';
import { showRecords } from './registros.js';
import { showReports } from './reportes.js';
import { $, escape, icon, loadingError, notify } from './vista.js';

const main = $('#contenido');
const menu = $('#menu');
const sidebar = $('#sidebar');
const toggle = $('#menu-toggle');
const account = $('#account');
const now = new Date();
$('#today').textContent = new Intl.DateTimeFormat('es', { day: 'numeric', month: 'long', year: 'numeric' }).format(now);
$('#today').dateTime = new Intl.DateTimeFormat('fr-CA', { year: 'numeric', month: '2-digit', day: '2-digit' }).format(now);

const { datos: user } = await api('/auth/sesion');
const allowed = navigation.filter(([, item]) => item.roles.includes(user.rol));
const studentTitle = user.rol === 'ESTUDIANTE' ? 'Mi avance' : user.rol === 'DOCENTE' ? 'Mis secciones' : null;
const groups = [
  ['', ['dashboard']],
  ['Universidad', ['facultades', 'carreras', 'estudiantes', 'docentes', 'cursos']],
  ['Gestión académica', ['periodos', 'secciones', 'matriculas', 'notas', 'reportes']],
  ['Administración', ['usuarios', 'auditoria']],
].map(([name, keys]) => ({
  name,
  modules: allowed.filter(([key]) => keys.includes(key)).map(([key, item]) => ({
    key, item, group: name, label: key === 'dashboard' && studentTitle ? studentTitle : item.title,
  })),
})).filter(({ modules }) => modules.length);

menu.innerHTML = groups.map(({ name, modules }) => `
  <div class="navigation-group" ${name ? `role="group" aria-label="${escape(name)}"` : ''}>
    ${name ? `<span class="navigation-label" aria-hidden="true">${escape(name)}</span>` : ''}
    ${modules.map(({ key, item, label }) => `<a href="#${key}">${icon(item.icon)}<span>${escape(label)}</span></a>`).join('')}
  </div>`).join('');
$('#user-name').textContent = user.nombre;
$('#user-role').textContent = user.rol_nombre;
$('#avatar-initials').textContent = user.nombre.trim().split(/\s+/).slice(0, 2).map((word) => word[0]).join('').toUpperCase() || 'A';
if (/Mac|iPhone|iPad/.test(navigator.platform)) $('#search-shortcut').textContent = '⌘ K';
bindModuleSearch(groups.flatMap(({ modules }) => modules));
document.body.hidden = false;

function mobileMenu(open) {
  sidebar.classList.toggle('is-open', open);
  toggle.setAttribute('aria-expanded', String(open));
  toggle.setAttribute('aria-label', open ? 'Cerrar navegación' : 'Abrir navegación');
}
toggle.addEventListener('click', () => mobileMenu(!sidebar.classList.contains('is-open')));
document.addEventListener('click', (event) => {
  if (account.open && !account.contains(event.target)) account.open = false;
  if (sidebar.classList.contains('is-open') && !toggle.contains(event.target)) {
    if (!sidebar.contains(event.target) || event.target.closest('a[aria-current="page"]')) {
      mobileMenu(false);
    }
  }
});
document.addEventListener('keydown', (event) => {
  if (event.key !== 'Escape' || event.defaultPrevented || $('dialog[open]')) return;
  if (account.open) {
    account.open = false;
    $('summary', account).focus();
  } else if (sidebar.classList.contains('is-open')) {
    mobileMenu(false);
    toggle.focus();
  }
});
$('.skip-link').addEventListener('click', (event) => {
  event.preventDefault();
  main.focus();
  main.scrollIntoView();
});

$('#logout').addEventListener('click', async () => {
  account.open = false;
  if (hasUnsavedGrades() && !window.confirm('Hay notas sin guardar. ¿Salir de todos modos?')) return;
  await api('/auth/logout', { method: 'POST' }).catch(() => {});
  location.replace('/login.html');
});

$('#change-password').addEventListener('click', () => {
  account.open = false;
  $('summary', account).focus();
  openForm({
    title: 'Cambiar mi contraseña', submitLabel: 'Actualizar',
    fields: [
      { name: 'actual', label: 'Contraseña actual', type: 'password', wide: true },
      { name: 'nueva', label: 'Nueva contraseña', type: 'password', policy: true, wide: true, help: 'De 10 a 72 caracteres, con letras y números.' },
      { name: 'confirmacion', label: 'Repite la nueva contraseña', type: 'password', wide: true },
    ],
    rules: [(v) => v.nueva && v.confirmacion !== v.nueva && ['confirmacion', 'Las contraseñas no coinciden.']],
    submit: ({ actual, nueva }) => api('/auth/clave', { method: 'PUT', data: { actual, nueva } }),
    success: 'Contraseña actualizada. Las demás sesiones se cerraron.',
  });
});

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
  main.dataset.view = key;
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
