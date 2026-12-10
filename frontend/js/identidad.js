import { api } from './api.js';
import { $ } from './vista.js';

const defaultName = 'ERP Académico';
let currentName = defaultName;

export const institutionName = () => currentName;
export const institutionLogo = (identity) => identity.logo_personalizado
  ? `/api/institucion/logo?v=${identity.revision}`
  : '/media/logo-erp.webp';

export function applyInstitution(identity) {
  currentName = identity.nombre;
  const brand = $('.brand');
  const mark = $('.brand-mark', brand);
  const smallMark = $('source', brand);
  const tabIcon = $('link[rel="icon"]');
  const branded = identity.logo_personalizado || currentName !== defaultName;
  const favicon = identity.logo_personalizado ? institutionLogo(identity) : '/favicon.png';
  const name = $('.brand-name', brand);

  mark.src = branded && !identity.logo_personalizado ? '/favicon.png' : institutionLogo(identity);
  if (smallMark) smallMark.srcset = favicon;
  tabIcon.href = favicon;
  if (identity.logo_personalizado) tabIcon.removeAttribute('sizes');
  else tabIcon.sizes.value = '64x64';
  brand.classList.toggle('has-institution-name', branded);
  name.textContent = currentName;
  name.hidden = !branded;
  brand.setAttribute('aria-label', `${currentName}, ${smallMark ? 'inicio' : 'acceso'}`);
}

export async function loadInstitution() {
  const { datos } = await api('/institucion', { redirect: false });
  applyInstitution(datos);
  return datos;
}
