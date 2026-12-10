import { api } from './api.js';
import { applyInstitution, institutionLogo } from './identidad.js';
import { currentPreferences, savePreferences } from './tema.js';
import { $, escape, icon, loadingError, notify } from './vista.js';

const maxLogoSize = 512 * 1024;

function profileRows(profile) {
  const rows = [
    ['Nombre', profile.nombre], ['Usuario', profile.usuario],
    ['Rol', profile.rol_nombre], ['Correo', profile.correo],
  ];
  if (profile.ficha) {
    rows.push(
      ['Ficha vinculada', `${profile.ficha.nombres} ${profile.ficha.apellidos}`],
      ['Especialidad', profile.ficha.especialidad], ['Carrera', profile.ficha.carrera],
      ['Facultad', profile.ficha.facultad],
    );
  }
  return rows.filter(([, value]) => value).map(([label, value]) =>
    `<div><dt>${label}</dt><dd>${escape(value)}</dd></div>`).join('');
}

function institutionalForm(identity) {
  return `
    <section class="panel settings-panel" aria-labelledby="institution-heading">
      <h2 id="institution-heading">${icon('building')} Institución</h2>
      <form id="institution-form">
        <div>
          <label for="institution-name" class="form-label">Nombre institucional</label>
          <input class="form-control" id="institution-name" name="nombre" value="${escape(identity.nombre)}" required minlength="2" maxlength="120">
        </div>
        <div class="settings-logo">
          <img id="institution-logo" src="${institutionLogo(identity)}" alt="Logo institucional actual">
        </div>
        <div>
          <label for="institution-file" class="form-label">Nuevo logo</label>
          <input class="form-control" id="institution-file" name="archivo" type="file" accept="image/png,.png" aria-describedby="institution-file-help">
          <p id="institution-file-help" class="section-caption mt-2">PNG de hasta 512 KB y 4096 × 4096 píxeles.</p>
        </div>
        <label class="settings-reset" id="institution-reset" ${identity.logo_personalizado ? '' : 'hidden'}>
          <input type="checkbox" class="form-check-input" name="restaurar"> Restaurar el logo original
        </label>
        <p class="form-error" role="alert" hidden></p>
        <div><button class="btn btn-primary" type="submit">Guardar institución</button></div>
      </form>
    </section>`;
}

async function logoData(file) {
  if (file.size > maxLogoSize) throw new Error('El logo supera el límite de 512 KB.');
  const image = await createImageBitmap(file).catch(() => {
    throw new Error('No se pudo leer la imagen. Selecciona un archivo PNG válido.');
  });
  try {
    if (image.width > 4096 || image.height > 4096) throw new Error('El logo supera los 4096 × 4096 píxeles.');
  } finally {
    image.close();
  }
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.addEventListener('load', () => resolve(reader.result.split(',')[1]), { once: true });
    reader.addEventListener('error', () => reject(new Error('No se pudo leer el archivo del logo.')), { once: true });
    reader.readAsDataURL(file);
  });
}

function bindSave(form, save) {
  form.addEventListener('submit', async (event) => {
    event.preventDefault();
    const error = $('.form-error', form);
    const button = $('button[type="submit"]', form);
    error.hidden = true;
    button.disabled = true;
    try {
      await save(form.elements);
    } catch (failure) {
      error.textContent = Object.values(failure.fields || {}).join(' ') || failure.message;
      error.hidden = false;
    } finally {
      button.disabled = false;
    }
  });
}

function bindAppearance(form) {
  const { tema, densidad } = form.elements;
  const status = $('[role="status"]', form);
  const error = $('[role="alert"]', form);
  const retry = $('button[type="submit"]', form);
  const preferences = currentPreferences();
  tema.value = preferences.tema;
  densidad.value = preferences.densidad;
  let attempt = 0;

  async function save() {
    const id = ++attempt;
    retry.hidden = true;
    error.hidden = true;
    status.textContent = 'Guardando apariencia…';
    try {
      await savePreferences({ tema: tema.value, densidad: densidad.value });
      if (id === attempt) status.textContent = 'Apariencia guardada.';
    } catch (failure) {
      if (id !== attempt) return;
      status.textContent = '';
      error.textContent = `No se guardó la apariencia. ${failure.message}`;
      error.hidden = false;
      retry.hidden = false;
    }
  }

  form.addEventListener('change', save);
  form.addEventListener('submit', (event) => {
    event.preventDefault();
    save();
  });
}

export async function showSettings(main, user, signal, updateTitle) {
  main.innerHTML = '<p role="status">Cargando configuración…</p>';
  try {
    const [profile, identity] = await Promise.all([
      api('/configuracion/perfil', { signal }).then(({ datos }) => datos),
      user.rol === 'ADMIN' ? api('/institucion', { signal }).then(({ datos }) => datos) : null,
    ]);
    if (signal.aborted) return;
    const managesPeriods = ['ADMIN', 'SECRETARIA'].includes(user.rol);
    main.innerHTML = `
      <div class="heading"><h1>Configuración</h1></div>
      <div class="settings-layout">
        <section class="panel settings-panel" aria-labelledby="profile-heading">
          <h2 id="profile-heading">${icon('person-circle')} Mi perfil</h2>
          <dl class="record-details settings-profile">${profileRows(profile)}</dl>
        </section>
        <section class="panel settings-panel" aria-labelledby="appearance-heading">
          <h2 id="appearance-heading">${icon('palette')} Apariencia</h2>
          <form id="appearance-form">
            <div>
              <label for="appearance-theme" class="form-label">Tema</label>
              <select class="form-select" id="appearance-theme" name="tema">
                <option value="oscuro">Oscuro</option>
                <option value="claro">Claro</option>
                <option value="sistema">Del sistema</option>
              </select>
            </div>
            <div>
              <label for="appearance-density" class="form-label">Densidad de tablas</label>
              <select class="form-select" id="appearance-density" name="densidad">
                <option value="comoda">Cómoda</option>
                <option value="compacta">Compacta</option>
              </select>
            </div>
            <p class="section-caption" role="status">Los cambios se guardan automáticamente.</p>
            <p class="form-error" role="alert" hidden></p>
            <button class="btn btn-secondary" type="submit" hidden>Reintentar</button>
          </form>
        </section>
        ${identity ? institutionalForm(identity) : ''}
        ${managesPeriods ? `
          <section class="panel settings-panel" aria-labelledby="period-settings-heading">
            <h2 id="period-settings-heading">${icon('calendar3')} Gestión académica</h2>
            <p class="section-caption">Consulta las fechas de los periodos académicos y el estado de sus matrículas.</p>
            <a href="#periodos" class="btn btn-secondary">Abrir Periodos</a>
          </section>` : ''}
      </div>`;

    bindAppearance($('#appearance-form', main));

    if (identity) {
      const form = $('#institution-form', main);
      const { archivo, restaurar } = form.elements;
      archivo.addEventListener('change', () => { if (archivo.files.length) restaurar.checked = false; });
      restaurar.addEventListener('change', () => { if (restaurar.checked) archivo.value = ''; });
      bindSave(form, async ({ nombre }) => {
        const file = archivo.files[0];
        const data = { nombre: nombre.value.trim() };
        if (file) data.logo = await logoData(file);
        else if (restaurar.checked) data.logo = null;
        const { datos } = await api('/institucion', { method: 'PUT', data });
        applyInstitution(datos);
        updateTitle();
        nombre.value = datos.nombre;
        archivo.value = '';
        restaurar.checked = false;
        $('#institution-reset', form).hidden = !datos.logo_personalizado;
        $('#institution-logo', form).src = institutionLogo(datos);
        notify('Configuración institucional guardada.');
      });
    }
  } catch (error) {
    if (!signal.aborted) loadingError(main, error.message, () => showSettings(main, user, signal, updateTitle));
  }
}
