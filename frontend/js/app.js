import { showDashboard } from './dashboard.js';
import { modules } from './modulos.js';
import { showRecords } from './registros.js';
import { $ } from './vista.js';

const main = $('#contenido');
const menu = $('#menu');
const toggle = $('#menu-toggle');
const today = $('#today');
const now = new Date();
today.textContent = new Intl.DateTimeFormat('es', { day: 'numeric', month: 'long', year: 'numeric' }).format(now);
today.dateTime = new Intl.DateTimeFormat('fr-CA', { year: 'numeric', month: '2-digit', day: '2-digit' }).format(now);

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

let route;
function render(focus = false) {
  const hash = location.hash.slice(1);
  const key = Object.hasOwn(modules, hash) ? hash : 'dashboard';
  const module = modules[key];
  const locationLabel = module?.title || 'Panel de control';
  route?.abort();
  route = new AbortController();
  $('#location-label').textContent = locationLabel;
  document.title = `${locationLabel} · Aula`;
  for (const link of menu.querySelectorAll('a')) {
    if (link.hash === `#${key}`) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  mobileMenu(false);
  if (module) showRecords(main, key, module, route.signal);
  else showDashboard(main, route.signal);
  if (focus) {
    main.focus();
    window.scrollTo(0, 0);
  }
}

window.addEventListener('hashchange', () => render(true));
render();
