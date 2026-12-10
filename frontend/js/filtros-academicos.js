import { api } from './api.js';
import { $, fillOptions } from './vista.js';

export const academicFilters = (name) => `
  <label class="visually-hidden" for="${name}-faculty">Facultad</label>
  <select class="form-select w-auto" id="${name}-faculty"><option value="">Todas las facultades</option></select>
  <label class="visually-hidden" for="${name}-career">Carrera</label>
  <select class="form-select w-auto" id="${name}-career"><option value="">Todas las carreras</option></select>`;

export function bindAcademicFilters(main, name, signal, reload) {
  const faculty = $(`#${name}-faculty`, main);
  const career = $(`#${name}-career`, main);
  if (!faculty || !career) return () => ({});
  let careersRequest;

  async function loadCareers() {
    careersRequest?.abort();
    careersRequest = new AbortController();
    const active = AbortSignal.any([signal, careersRequest.signal]);
    career.disabled = true;
    fillOptions(career, [], 'Todas las carreras');
    try {
      const query = new URLSearchParams({ facultad_id: faculty.value || '0' });
      const { datos } = await api(`/opciones/carreras?${query}`, { signal: active });
      if (!active.aborted) fillOptions(career, datos, 'Todas las carreras');
    } catch {
      if (!active.aborted) fillOptions(career, [], 'Carreras no disponibles');
    } finally {
      if (!active.aborted) career.disabled = false;
    }
  }

  api('/opciones/facultades', { signal }).then(({ datos }) => {
    fillOptions(faculty, datos, 'Todas las facultades');
  }).catch(() => {});
  faculty.addEventListener('change', () => {
    loadCareers();
    reload();
  });
  career.addEventListener('change', reload);
  loadCareers();
  return () => ({
    ...(faculty.value ? { facultad_id: faculty.value } : {}),
    ...(career.value ? { carrera_id: career.value } : {}),
  });
}
