import { api } from './api.js';
import { $, escape, fillOptions, formatGrade } from './vista.js';

const dialog = $('#averages');
const select = $('#average-student');
const result = $('#average-result');
let request;

function newRequest() {
  request?.abort();
  request = new AbortController();
  return request.signal;
}

export async function openAverages() {
  const signal = newRequest();
  select.disabled = true;
  fillOptions(select, [], 'Cargando estudiantes…');
  result.replaceChildren();
  dialog.showModal();
  try {
    const { datos } = await api('/opciones/estudiantes', { signal });
    if (signal.aborted) return;
    fillOptions(select, datos, datos.length ? 'Selecciona un estudiante' : 'Sin estudiantes registrados');
    select.disabled = !datos.length;
  } catch (error) {
    if (!signal.aborted) result.textContent = error.message;
  }
}

$('[data-close]', dialog).addEventListener('click', () => dialog.close());
dialog.addEventListener('close', () => { if (!dialog.open) request?.abort(); });
select.addEventListener('change', async () => {
  const signal = newRequest();
  const id = select.value;
  if (!id) {
    result.replaceChildren();
    return;
  }
  result.textContent = 'Calculando promedios…';
  try {
    const { datos: { general, cursos } } = await api(`/notas/promedios/${id}`, { signal });
    if (signal.aborted) return;
    if (general.promedio === null) {
      result.textContent = 'Este estudiante aún no tiene calificaciones.';
      return;
    }
    result.innerHTML = `<p class="average-box"><strong>Promedio general:</strong> ${formatGrade.format(general.promedio)} / 20</p>
      <div class="table-responsive">
        <table class="table">
          <thead><tr><th scope="col">Curso</th><th scope="col">Evaluaciones</th><th scope="col">Promedio</th></tr></thead>
          <tbody>${cursos.map((course) => `<tr><td>${escape(course.curso)}</td><td>${course.evaluaciones}</td>
            <td>${formatGrade.format(course.promedio)}</td></tr>`).join('')}</tbody>
        </table>
      </div>`;
  } catch (error) {
    if (!signal.aborted) result.textContent = error.message;
  }
});
