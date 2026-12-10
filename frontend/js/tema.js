import { api } from './api.js';

const systemTheme = matchMedia('(prefers-color-scheme: dark)');
let preferences = { tema: 'oscuro', densidad: 'comoda' };
let writes = Promise.resolve();

export const currentPreferences = () => preferences;

export function applyPreferences(next = preferences) {
  preferences = next;
  const dark = next.tema === 'oscuro' || (next.tema === 'sistema' && systemTheme.matches);
  document.documentElement.dataset.bsTheme = dark ? 'dark' : 'light';
  document.documentElement.dataset.tableDensity = next.densidad;
  document.querySelector('meta[name="theme-color"]').content = dark ? '#161c2c' : '#f4f7ff';
}

export function savePreferences(next) {
  applyPreferences(next);
  writes = writes.catch(() => {}).then(() => api('/configuracion/preferencias', { method: 'PUT', data: next }));
  return writes;
}

systemTheme.addEventListener('change', () => {
  if (preferences.tema === 'sistema') applyPreferences();
});
