// Registro de notas de una sección: evaluaciones ponderadas, cuadrícula editable con
// promedio en vivo, guardado por lote y cierre del acta.
import { api } from './api.js';
import { confirmar, openForm } from './editor.js';
import { notaValida } from './validaciones.js';
import { $, badge, escape, fillOptions, formatNumber, grade, icon, loadingError, notify } from './vista.js';

const evaluationFields = [
  { name: 'nombre', label: 'Nombre de la evaluación', min: 2, max: 80, wide: true },
  { name: 'peso', label: 'Peso (%)', type: 'number', min: 0.01, max: 100, step: 0.01 },
];

let dirty = false;
window.addEventListener('beforeunload', (event) => {
  if (dirty) event.preventDefault();
});

function sheetMarkup({ seccion: s, evaluaciones, estudiantes, notas, permisos }) {
  const open = !s.acta_cerrada && s.periodo_estado !== 'CERRADO';
  const editable = permisos.editar && open;
  const pesos = evaluaciones.reduce((sum, e) => sum + e.peso, 0);
  const grades = new Map(notas.map((n) => [`${n.matricula_id}:${n.evaluacion_id}`, n.calificacion]));
  return `
    <section class="panel section-info" aria-label="Datos de la sección">
      <div>
        <h2>${escape(s.curso_codigo)} · ${escape(s.curso)} <span class="text-secondary">· Sección ${escape(s.codigo)}</span></h2>
        <p class="section-caption">${escape(s.docente)} · ${escape(s.dia_nombre)} ${s.hora_inicio}–${s.hora_fin} · ${escape(s.aula)} · Periodo ${escape(s.periodo)} · ${s.matriculados}/${s.cupo} estudiantes</p>
      </div>
      <div class="d-flex align-items-center gap-2 flex-wrap">
        <span>Acta</span>${badge(s.acta_cerrada ? 'CERRADO' : 'ABIERTO')}
        <a class="btn btn-secondary btn-sm" target="_blank" rel="noopener" href="/api/secciones/${s.id}/acta?formato=html">${icon('printer')} ${s.acta_cerrada ? 'Acta' : 'Borrador'}</a>
        <a class="btn btn-secondary btn-sm" href="/api/secciones/${s.id}/acta?formato=csv">${icon('filetype-csv')} Excel (CSV)</a>
      </div>
    </section>

    <section class="panel mt-3" aria-labelledby="eval-title">
      <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
        <div>
          <h2 id="eval-title" class="mb-1">Evaluaciones</h2>
          <p class="section-caption">Suma de pesos: <b class="${pesos === 100 ? 'text-success' : 'text-danger'}">${formatNumber.format(pesos)} %</b> ${pesos === 100 ? '' : '· Debe sumar 100 % para cerrar el acta.'}</p>
        </div>
        ${editable ? `<button class="btn btn-secondary btn-sm" type="button" data-eval="new">${icon('plus-lg')} Agregar evaluación</button>` : ''}
      </div>
      <ul class="chips">${evaluaciones.map((e) => `
        <li class="chip">${escape(e.nombre)} <b>${formatNumber.format(e.peso)} %</b>
          ${editable ? `<button type="button" class="icon-button" data-eval="edit" data-id="${e.id}" aria-label="Editar ${escape(e.nombre)}">${icon('pencil')}</button>
          <button type="button" class="icon-button delete" data-eval="delete" data-id="${e.id}" aria-label="Eliminar ${escape(e.nombre)}">${icon('trash3')}</button>` : ''}
        </li>`).join('') || '<li class="section-caption">Agrega las evaluaciones del curso (por ejemplo, prácticas y exámenes).</li>'}
      </ul>
    </section>

    <form class="table-panel mt-3" id="grades-form" novalidate aria-labelledby="grid-title">
      <div class="table-tools">
        <h2 id="grid-title" class="m-0">Calificaciones</h2>
        <p class="table-status" role="status" id="grades-status">${editable ? 'Escribe notas de 0 a 20. Deja vacío para borrar.' : s.acta_cerrada ? 'Acta cerrada: solo lectura.' : 'Solo lectura.'}</p>
      </div>
      ${estudiantes.length && evaluaciones.length ? `<div class="table-responsive" tabindex="0" role="region" aria-label="Cuadrícula de notas">
        <table class="table grade-grid">
          <thead><tr><th scope="col">Estudiante</th>${evaluaciones.map((e) => `<th scope="col" class="text-center">${escape(e.nombre)}<br><small>${formatNumber.format(e.peso)} %</small></th>`).join('')}
            <th scope="col" class="text-center">Parcial</th><th scope="col" class="text-center">Final</th><th scope="col">Condición</th></tr></thead>
          <tbody>${estudiantes.map((st) => `<tr data-matricula="${st.matricula_id}">
            <th scope="row"><span class="d-block">${escape(st.apellidos)}, ${escape(st.nombres)}</span><small class="text-secondary">${escape(st.dni)}</small></th>
            ${evaluaciones.map((e) => {
              const value = grades.get(`${st.matricula_id}:${e.id}`);
              return `<td class="text-center"><input class="form-control grade-input" inputmode="decimal" autocomplete="off"
                aria-label="${escape(e.nombre)} de ${escape(st.nombres)} ${escape(st.apellidos)}" data-evaluacion="${e.id}" data-peso="${e.peso}"
                data-original="${value ?? ''}" value="${value ?? ''}" ${editable ? '' : 'disabled'}></td>`;
            }).join('')}
            <td class="text-center" data-parcial>${grade(st.promedio_parcial)}</td>
            <td class="text-center"><span class="note ${(s.acta_cerrada ? st.promedio_final : st.promedio_acumulado) < 11 ? 'is-low' : ''}" data-final>${grade(s.acta_cerrada ? st.promedio_final : st.promedio_acumulado)}</span></td>
            <td>${badge(st.estado)}</td>
          </tr>`).join('')}</tbody>
        </table>
      </div>` : `<p class="empty">${estudiantes.length ? 'Primero agrega evaluaciones.' : 'La sección no tiene estudiantes matriculados.'}</p>`}
      <div class="pagination-bar">
        ${permisos.reabrir && s.acta_cerrada ? `<button class="btn btn-secondary" type="button" id="reopen">${icon('unlock')} Reabrir acta</button>` : ''}
        ${editable ? `<button class="btn btn-secondary" type="button" id="close-record" ${pesos === 100 ? '' : 'disabled title="Los pesos deben sumar 100 %"'}>${icon('lock')} Cerrar acta</button>
        <button class="btn btn-primary" type="submit" id="save-grades" disabled>${icon('save')} Guardar notas</button>` : ''}
      </div>
    </form>`;
}

function recalc(row) {
  let weighted = 0;
  let weights = 0;
  for (const input of row.querySelectorAll('.grade-input')) {
    if (input.value.trim() === '' || !notaValida(input.value)) continue;
    const value = Number(input.value.replace(',', '.'));
    weighted += value * Number(input.dataset.peso);
    weights += Number(input.dataset.peso);
  }
  $('[data-parcial]', row).textContent = weights ? grade(Math.round((weighted / weights) * 100) / 100) : '—';
  const final = Math.round(weighted) / 100;
  const cell = $('[data-final]', row);
  cell.textContent = grade(final);
  cell.classList.toggle('is-low', final < 11);
}

function changes(form) {
  const notas = [];
  let invalid = 0;
  for (const input of form.querySelectorAll('.grade-input')) {
    const raw = input.value.trim();
    const ok = raw === '' || notaValida(raw);
    input.classList.toggle('is-invalid', !ok);
    input.setAttribute('aria-invalid', String(!ok));
    if (!ok) invalid += 1;
    if (ok && raw !== input.dataset.original) {
      notas.push({
        matricula_id: Number(input.closest('tr').dataset.matricula),
        evaluacion_id: Number(input.dataset.evaluacion),
        calificacion: raw === '' ? null : Number(raw.replace(',', '.')),
      });
    }
  }
  return { notas, invalid };
}

export function showGrades(main, user, signal, sectionId) {
  main.innerHTML = `
    <div class="heading page-heading">
      <div><h1>Notas y actas</h1><p>Registro de calificaciones por sección, con promedio ponderado y cierre de acta.</p></div>
      <div class="page-actions">
        <label class="visually-hidden" for="section-picker">Sección</label>
        <select class="form-select section-picker" id="section-picker"><option value="">Cargando secciones…</option></select>
      </div>
    </div>
    <div id="sheet" aria-live="polite"></div>`;
  const picker = $('#section-picker', main);
  const sheet = $('#sheet', main);
  dirty = false;

  api('/opciones/secciones', { signal }).then(({ datos }) => {
    fillOptions(picker, datos, datos.length ? 'Selecciona una sección' : 'No tienes secciones');
    picker.value = sectionId || '';
  }).catch((error) => notify(error.message, true));
  picker.addEventListener('change', () => { location.hash = picker.value ? `#notas/${picker.value}` : '#notas'; });

  if (!sectionId) {
    sheet.innerHTML = `<p class="empty panel">${icon('arrow-up-right')} Elige una sección para ver y registrar sus notas.</p>`;
    return;
  }

  async function load() {
    sheet.setAttribute('aria-busy', 'true');
    try {
      const { datos } = await api(`/secciones/${sectionId}/registro`, { signal });
      if (signal.aborted) return;
      dirty = false;
      sheet.innerHTML = sheetMarkup(datos);
      bind(datos);
    } catch (error) {
      if (!signal.aborted) loadingError(sheet, error.message, load);
    } finally {
      if (!signal.aborted) sheet.setAttribute('aria-busy', 'false');
    }
  }

  function bind(datos) {
    const form = $('#grades-form', sheet);
    const save = $('#save-grades', sheet);
    const status = $('#grades-status', sheet);
    form.addEventListener('input', (event) => {
      if (!event.target.classList.contains('grade-input')) return;
      recalc(event.target.closest('tr'));
      const { notas, invalid } = changes(form);
      dirty = notas.length > 0;
      if (save) save.disabled = !notas.length || invalid > 0;
      status.textContent = invalid ? `${invalid} nota(s) fuera de rango (0 a 20, hasta dos decimales).`
        : notas.length ? `${notas.length} cambio(s) sin guardar.` : 'Sin cambios pendientes.';
    });
    form.addEventListener('submit', async (event) => {
      event.preventDefault();
      const { notas, invalid } = changes(form);
      if (invalid) {
        $('.grade-input.is-invalid', form)?.focus();
        return;
      }
      if (!notas.length) return;
      save.disabled = true;
      try {
        await api(`/secciones/${sectionId}/notas`, { method: 'PUT', data: { notas } });
        notify(`${notas.length} nota(s) guardada(s).`);
        load();
      } catch (error) {
        notify(error.message, true);
        save.disabled = false;
      }
    });

    $('#close-record', sheet)?.addEventListener('click', async () => {
      if (dirty) {
        notify('Guarda los cambios pendientes antes de cerrar el acta.', true);
        return;
      }
      const ok = await confirmar({
        titulo: 'Cerrar acta', boton: 'Cerrar acta', peligro: false,
        mensaje: 'Se calcularán los promedios finales (las evaluaciones sin nota valen 0) y las notas quedarán bloqueadas. ¿Continuar?',
      });
      if (!ok) return;
      try {
        await api(`/secciones/${sectionId}/cerrar-acta`, { method: 'POST' });
        notify('Acta cerrada. Ya puedes imprimirla.');
        load();
      } catch (error) {
        notify(error.message, true);
      }
    });

    $('#reopen', sheet)?.addEventListener('click', async () => {
      const ok = await confirmar({ titulo: 'Reabrir acta', boton: 'Reabrir', mensaje: 'Las condiciones de aprobado y desaprobado se anularán hasta un nuevo cierre. Quedará registrado en la auditoría.' });
      if (!ok) return;
      try {
        await api(`/secciones/${sectionId}/reabrir-acta`, { method: 'POST' });
        notify('Acta reabierta.');
        load();
      } catch (error) {
        notify(error.message, true);
      }
    });

    sheet.querySelectorAll('[data-eval]').forEach((button) => button.addEventListener('click', async () => {
      const evaluation = datos.evaluaciones.find((e) => e.id === Number(button.dataset.id));
      if (button.dataset.eval === 'delete') {
        const ok = await confirmar({ titulo: 'Eliminar evaluación', mensaje: `¿Eliminar «${evaluation.nombre}»? También se borrarán sus notas registradas.` });
        if (!ok) return;
        try {
          await api(`/evaluaciones/${evaluation.id}`, { method: 'DELETE' });
          notify('Evaluación eliminada.');
          load();
        } catch (error) {
          notify(error.message, true);
        }
        return;
      }
      openForm({
        title: evaluation ? 'Editar evaluación' : 'Agregar evaluación',
        submitLabel: evaluation ? 'Guardar' : 'Agregar',
        fields: evaluationFields,
        values: evaluation ? { nombre: evaluation.nombre, peso: evaluation.peso } : {},
        submit: (values) => (evaluation
          ? api(`/evaluaciones/${evaluation.id}`, { method: 'PUT', data: values })
          : api(`/secciones/${sectionId}/evaluaciones`, { method: 'POST', data: values })),
        success: evaluation ? 'Evaluación actualizada.' : 'Evaluación agregada.',
        done: load,
      });
    }));
  }

  load();
}

export const hasUnsavedGrades = () => dirty;
