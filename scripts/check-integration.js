// Prueba de integración de extremo a extremo contra una instancia en ejecución.
// Recorre los módulos CRUD, las reglas de negocio de los procedimientos y los permisos
// por rol. Crea sus propios datos y los elimina al final.
//   npm run test:integracion                         (local, http://127.0.0.1:PORT)
//   TEST_BASE_URL=https://mi-app.example npm run test:integracion   (hosting)
const assert = require('node:assert/strict');
const { randomInt } = require('node:crypto');

const base = process.env.TEST_BASE_URL || `http://127.0.0.1:${process.env.PORT || 3000}`;
const adminUser = process.env.TEST_ADMIN_USER || process.env.ADMIN_USER || 'admin';
const adminPassword = process.env.TEST_ADMIN_PASSWORD || process.env.ADMIN_PASSWORD || 'Admin#2026';
const tag = String(randomInt(1000000, 9999999));
const cleanup = [];
let step = 0;

function client() {
  let cookie = '';
  async function request(path, status, method = 'GET', payload, extra = {}) {
    const response = await fetch(base + path, {
      method,
      headers: {
        ...(cookie ? { Cookie: cookie } : {}),
        ...(payload === undefined ? {} : { 'Content-Type': 'application/json' }),
        ...extra,
      },
      body: payload === undefined ? undefined : JSON.stringify(payload),
      signal: AbortSignal.timeout(15000),
    });
    const setCookie = response.headers.get('set-cookie');
    if (setCookie) cookie = setCookie.split(';')[0];
    const raw = await response.text();
    assert.equal(response.status, status, `${method} ${path} → ${response.status}: ${raw.slice(0, 300)}`);
    return raw && response.headers.get('content-type')?.includes('application/json') ? JSON.parse(raw) : raw;
  }
  return {
    request,
    login: (usuario, clave, status = 200) => request('/api/auth/login', status, 'POST', { usuario, clave }),
    async create(path, payload) {
      const { datos } = await request(path, 201, 'POST', payload);
      return datos;
    },
  };
}

const check = (name) => console.info(`  ✓ ${String(++step).padStart(2, '0')} ${name}`);
const rule = async (promise, code) => assert.equal((await promise).error.codigo, code);

async function run() {
  const admin = client();
  const anon = client();
  console.info(`Integración contra ${base}`);

  assert.equal((await anon.request('/salud', 200)).estado, 'ok');
  assert.equal((await anon.request('/api/salud', 200)).baseDatos, 'conectada');
  assert.match(await anon.request('/login.html', 200), /Iniciar sesión/);
  await anon.request('/api/estudiantes', 401);
  await anon.request('/api/configuracion/preferencias', 401);
  assert.ok((await anon.request('/api/institucion', 200)).datos.nombre);
  await rule(anon.login(adminUser, 'clave-incorrecta-123', 401), 'CREDENCIALES_INVALIDAS');
  check('salud, página de acceso, 401 sin sesión y credenciales inválidas');

  await admin.login(adminUser, adminPassword);
  assert.equal((await admin.request('/api/auth/sesion', 200)).datos.rol, 'ADMIN');
  check('inicio de sesión del administrador');

  // Validaciones del backend
  const person = (n, extra = {}) => ({ dni: `${tag}${n}`, nombres: `Prueba ${n}`, apellidos: `Integración ${tag}`, correo: `p${tag}${n}@example.test`, ...extra });
  const badDni = await admin.request('/api/estudiantes', 400, 'POST', person(1, { dni: '123' }));
  assert.ok(badDni.error.campos.dni);
  await admin.request('/api/estudiantes', 403, 'POST', person(1), { 'Sec-Fetch-Site': 'cross-site' });
  await admin.request('/api/estudiantes', 415, 'POST', 'texto', { 'Content-Type': 'text/plain' });
  check('validación Zod, bloqueo de origen cruzado y tipo de contenido');

  // Catálogos
  const faculty = await admin.create('/api/facultades', { codigo: `F${tag}`, nombre: `Facultad de prueba ${tag}`, decano: null });
  cleanup.push(`/api/facultades/${faculty.id}`);
  const degree = await admin.create('/api/carreras', { codigo: `R${tag}`, nombre: `Carrera de prueba ${tag}`, facultad_id: faculty.id, ciclos: 8 });
  cleanup.push(`/api/carreras/${degree.id}`);
  assert.equal((await admin.request(`/api/carreras?facultad_id=${faculty.id}`, 200)).datos[0].id, degree.id);
  assert.equal((await admin.request(`/api/opciones/carreras?facultad_id=${faculty.id}`, 200)).datos[0].id, degree.id);
  const e1 = await admin.create('/api/estudiantes', person(1, { carrera_id: degree.id }));
  cleanup.push(`/api/estudiantes/${e1.id}`);
  const e2 = await admin.create('/api/estudiantes', person(2, { carrera_id: degree.id }));
  cleanup.push(`/api/estudiantes/${e2.id}`);
  assert.equal((await admin.request(`/api/estudiantes?facultad_id=${faculty.id}&carrera_id=${degree.id}`, 200)).paginacion.total, 2);
  await rule(admin.request('/api/estudiantes', 409, 'POST', person(1)), 'DUPLICADO');
  const d1 = await admin.create('/api/docentes', person(3, { especialidad: 'Pruebas' }));
  cleanup.push(`/api/docentes/${d1.id}`);
  const d2 = await admin.create('/api/docentes', person(4, { especialidad: 'Pruebas' }));
  cleanup.push(`/api/docentes/${d2.id}`);
  const incompatible = await admin.create('/api/docentes', person(5, { especialidad: 'Historia' }));
  cleanup.push(`/api/docentes/${incompatible.id}`);
  const course = (code, creditos, prerrequisito_id = null) => ({ codigo: `T${tag}-${code}`, nombre: `Curso ${code} ${tag}`, creditos, docente_id: d1.id, prerrequisito_id, facultad_id: faculty.id });
  const c1 = await admin.create('/api/cursos', course('A', 4));
  const c2 = await admin.create('/api/cursos', course('B', 4, c1.id));
  const c3 = await admin.create('/api/cursos', course('C', 1));
  const c4 = await admin.create('/api/cursos', course('D', 5));
  cleanup.push(...[c1, c2, c3, c4].map((c) => `/api/cursos/${c.id}`));
  assert.equal(c2.prerrequisito, c1.nombre);
  await rule(admin.request(`/api/cursos/${c1.id}`, 400, 'PUT', course('A', 4, c2.id)), 'PRERREQUISITO_INVALIDO');
  const plan = (curso_id, ciclo = 1) => ({ carrera_id: degree.id, curso_id, ciclo, tipo: 'OBLIGATORIO' });
  await rule(admin.request('/api/plan-estudios', 409, 'POST', plan(c1.id, 9)), 'CICLO_FUERA_DEL_PLAN');
  const curriculum = [];
  for (const course of [c1, c2, c3]) {
    const item = await admin.create('/api/plan-estudios', plan(course.id));
    curriculum.push(item.id);
    cleanup.push(`/api/plan-estudios/${item.id}`);
  }
  assert.equal((await admin.request(`/api/cursos?carrera_id=${degree.id}`, 200)).paginacion.total, 3);
  assert.equal((await admin.request(`/api/plan-estudios?carrera_id=${degree.id}`, 200)).paginacion.total, 3);
  const modified = (await admin.request(`/api/plan-estudios/${curriculum[1]}`, 200, 'PUT', { ...plan(c2.id, 2), tipo: 'ELECTIVO' })).datos;
  assert.equal(modified.ciclo, 2);
  await rule(admin.request('/api/plan-estudios', 409, 'POST', plan(c1.id, 2)), 'DUPLICADO');
  check('catálogos universitarios, filtros académicos, planes, duplicados y prerrequisitos');

  const periodo = await admin.create('/api/periodos', {
    codigo: `9${tag.slice(0, 3)}-T${tag.slice(3, 7)}`, nombre: `Periodo de prueba ${tag}`,
    fecha_inicio: '2030-03-01', fecha_fin: '2030-07-31', estado: 'ABIERTO', max_creditos: 8,
  });
  cleanup.push(`/api/periodos/${periodo.id}`);
  const bad = await admin.request('/api/periodos', 400, 'POST', { ...periodo, id: undefined, secciones: undefined, creado_en: undefined, codigo: '9999-X', fecha_fin: '2030-01-01' });
  assert.ok(bad.error.campos.fecha_fin);
  check('periodo académico y validación de fechas');

  const section = (curso, codigo, docente, dia, inicio, fin, cupo, aula = `${curso.codigo}-${codigo}`) => ({
    curso_id: curso.id, periodo_id: periodo.id, codigo, docente_id: docente.id, aula, dia, hora_inicio: inicio, hora_fin: fin, cupo,
  });
  await rule(admin.request('/api/secciones', 409, 'POST', section(c1, 'X', incompatible, 1, '08:00', '10:00', 5)), 'ESPECIALIDAD_INCOMPATIBLE');
  const s1 = await admin.create('/api/secciones', section(c1, 'A', d1, 1, '08:00', '10:00', 1));
  const s2 = await admin.create('/api/secciones', section(c1, 'B', d2, 3, '08:00', '10:00', 5));
  const s3 = await admin.create('/api/secciones', section(c2, 'A', d1, 2, '08:00', '10:00', 5));
  const s5 = await admin.create('/api/secciones', section(c3, 'A', d2, 1, '09:00', '11:00', 5));
  const s6 = await admin.create('/api/secciones', section(c4, 'A', d2, 4, '08:00', '10:00', 5));
  cleanup.push(...[s6, s5, s3, s2, s1].map((s) => `/api/secciones/${s.id}`));
  await rule(admin.request('/api/secciones', 409, 'POST', section(c4, 'B', d1, 1, '09:00', '11:00', 5)), 'CRUCE_DOCENTE');
  await rule(admin.request('/api/secciones', 409, 'POST', section(c4, 'C', d1, 4, '09:00', '11:00', 5, s6.aula)), 'CRUCE_AULA');
  await rule(admin.request('/api/secciones', 409, 'POST', section(c1, 'A', d1, 6, '08:00', '10:00', 5)), 'DUPLICADO');
  check('secciones con horario: cruces de docente y de aula, código duplicado');

  // Reglas de matrícula (sp_registrar_matricula)
  const m1 = await admin.create('/api/matriculas', { estudiante_id: e1.id, seccion_id: s1.id });
  cleanup.push(`/api/matriculas/${m1.id}`);
  await rule(admin.request('/api/matriculas', 409, 'POST', { estudiante_id: e2.id, seccion_id: s1.id }), 'SIN_VACANTES');
  await rule(admin.request('/api/matriculas', 409, 'POST', { estudiante_id: e1.id, seccion_id: s2.id }), 'YA_MATRICULADO');
  await rule(admin.request('/api/matriculas', 409, 'POST', { estudiante_id: e1.id, seccion_id: s3.id }), 'PRERREQUISITO_PENDIENTE');
  await rule(admin.request('/api/matriculas', 409, 'POST', { estudiante_id: e1.id, seccion_id: s5.id }), 'CRUCE_HORARIO');
  await rule(admin.request('/api/matriculas', 409, 'POST', { estudiante_id: e1.id, seccion_id: s6.id }), 'CURSO_FUERA_DEL_PLAN');
  await rule(admin.request(`/api/plan-estudios/${curriculum[0]}`, 409, 'DELETE'), 'CURSO_DEL_PLAN_EN_USO');
  const added = await admin.create('/api/plan-estudios', plan(c4.id));
  cleanup.splice(cleanup.indexOf(`/api/plan-estudios/${curriculum[0]}`), 0, `/api/plan-estudios/${added.id}`);
  await rule(admin.request('/api/matriculas', 409, 'POST', { estudiante_id: e1.id, seccion_id: s6.id }), 'LIMITE_CREDITOS');
  check('matrícula: plan de estudios, vacantes, curso repetido, prerrequisito, horario y créditos');

  // Cuentas por rol
  const teacherAccount = await admin.create('/api/usuarios', {
    usuario: `doc${tag}`, nombre: 'Docente de prueba', correo: `doc${tag}@example.test`, rol_id: 3,
    docente_id: d1.id, estudiante_id: null, activo: true, clave: `Docente${tag}x`,
  });
  const studentAccount = await admin.create('/api/usuarios', {
    usuario: `alu${tag}`, nombre: 'Alumno de prueba', correo: `alu${tag}@example.test`, rol_id: 4,
    docente_id: null, estudiante_id: e1.id, activo: true, clave: `Alumno${tag}x`,
  });
  cleanup.push(`/api/usuarios/${studentAccount.id}`, `/api/usuarios/${teacherAccount.id}`);
  await rule(admin.request('/api/usuarios', 400, 'POST', {
    usuario: `mal${tag}`, nombre: 'Sin vínculo', correo: `mal${tag}@example.test`, rol_id: 3, docente_id: null, estudiante_id: null, activo: true, clave: `Clave${tag}xx`,
  }), 'VINCULO_INVALIDO');
  const teacher = client();
  await teacher.login(`doc${tag}`, `Docente${tag}x`);
  await teacher.request('/api/usuarios', 403);
  await teacher.request('/api/estudiantes', 403);
  await teacher.request('/api/facultades', 403);
  await teacher.request('/api/plan-estudios', 403);
  await teacher.request(`/api/secciones/${s2.id}/registro`, 403);
  const own = await teacher.request(`/api/secciones?periodo_id=${periodo.id}`, 200);
  assert.ok(own.datos.every((s) => s.docente_id === d1.id));
  check('cuentas vinculadas, políticas por rol y aislamiento de secciones del docente');

  const perfil = (await teacher.request('/api/configuracion/perfil', 200)).datos;
  assert.equal(perfil.rol, 'DOCENTE');
  assert.equal(perfil.ficha.nombres, d1.nombres);
  const personal = '/api/configuracion/preferencias';
  const adminPreferences = (await admin.request(personal, 200)).datos;
  assert.deepEqual((await teacher.request(personal, 200)).datos, { tema: 'oscuro', densidad: 'comoda' });
  const changedPreferences = { tema: 'claro', densidad: 'compacta' };
  await teacher.request(personal, 200, 'PUT', changedPreferences);
  const otherSession = client();
  await otherSession.login(`doc${tag}`, `Docente${tag}x`);
  assert.deepEqual((await otherSession.request(personal, 200)).datos, changedPreferences);
  assert.deepEqual((await admin.request(personal, 200)).datos, adminPreferences);
  await teacher.request('/api/institucion', 403, 'PUT', { nombre: 'Cambio sin permiso' });
  check('perfil vinculado, preferencias por usuario y escritura institucional reservada al administrador');

  // Evaluaciones y notas
  const parcial = (await teacher.request(`/api/secciones/${s1.id}/evaluaciones`, 201, 'POST', { nombre: 'Parcial', peso: 40 })).datos;
  await rule(teacher.request(`/api/secciones/${s1.id}/cerrar-acta`, 409, 'POST'), 'PESOS_INCOMPLETOS');
  const final = (await teacher.request(`/api/secciones/${s1.id}/evaluaciones`, 201, 'POST', { nombre: 'Final', peso: 60 })).datos;
  await rule(teacher.request(`/api/secciones/${s1.id}/evaluaciones`, 409, 'POST', { nombre: 'Extra', peso: 10 }), 'PESO_EXCEDIDO');
  const invalid = await teacher.request(`/api/secciones/${s1.id}/notas`, 400, 'PUT', { notas: [{ matricula_id: m1.id, evaluacion_id: parcial.id, calificacion: 21 }] });
  assert.ok(invalid.error.campos.notas);
  await rule(teacher.request(`/api/secciones/${s1.id}/notas`, 400, 'PUT', { notas: [{ matricula_id: m1.id, evaluacion_id: 999999999, calificacion: 12 }] }), 'NOTAS_INVALIDAS');
  await teacher.request(`/api/secciones/${s1.id}/notas`, 200, 'PUT', {
    notas: [{ matricula_id: m1.id, evaluacion_id: parcial.id, calificacion: 10 }, { matricula_id: m1.id, evaluacion_id: final.id, calificacion: 12 }],
  });
  const sheet = (await teacher.request(`/api/secciones/${s1.id}/registro`, 200)).datos;
  assert.equal(sheet.estudiantes[0].promedio_acumulado, 11.2);
  const rest = (await teacher.request(`/api/notas?seccion_id=${s1.id}`, 200)).datos;
  assert.equal(rest.length, 2);
  const updated = (await teacher.request(`/api/notas/${rest[0].id}`, 200, 'PUT', { matricula_id: m1.id, evaluacion_id: rest[0].evaluacion_id, calificacion: rest[0].calificacion })).datos;
  assert.equal(updated.id, rest[0].id);
  check('evaluaciones ponderadas, validación de pesos y notas por lote y por REST');

  const closed = (await teacher.request(`/api/secciones/${s1.id}/cerrar-acta`, 200, 'POST')).datos;
  assert.equal(closed.acta_cerrada, 1);
  const afterClose = (await admin.request(`/api/matriculas/${m1.id}`, 200)).datos;
  assert.equal(afterClose.estado, 'APROBADO');
  assert.equal(afterClose.promedio_final, 11.2);
  await rule(teacher.request(`/api/secciones/${s1.id}/notas`, 409, 'PUT', { notas: [{ matricula_id: m1.id, evaluacion_id: final.id, calificacion: 20 }] }), 'ACTA_CERRADA');
  await teacher.request(`/api/secciones/${s1.id}/reabrir-acta`, 403, 'POST');
  check('cierre de acta: promedio final 11,20, condición APROBADO y notas bloqueadas');

  const m3 = await admin.create('/api/matriculas', { estudiante_id: e1.id, seccion_id: s3.id });
  cleanup.splice(cleanup.indexOf(`/api/matriculas/${m1.id}`), 0, `/api/matriculas/${m3.id}`);
  assert.equal((await admin.request(`/api/matriculas/${m3.id}/retiro`, 200, 'POST')).datos.estado, 'RETIRADO');
  await rule(admin.request(`/api/matriculas/${m3.id}/retiro`, 409, 'POST'), 'YA_RETIRADO');
  check('prerrequisito aprobado habilita la matrícula; retiro de matrícula');

  // Vista del estudiante y reportes
  const student = client();
  await student.login(`alu${tag}`, `Alumno${tag}x`);
  const report = (await student.request(`/api/estudiantes/${e1.id}/boleta?periodo_id=${periodo.id}`, 200)).datos;
  assert.equal(report.cursos[0].promedio_final, 11.2);
  assert.match(await student.request(`/api/estudiantes/${e1.id}/boleta?formato=html&periodo_id=${periodo.id}`, 200), /Boleta de notas/);
  await student.request(`/api/estudiantes/${e2.id}/boleta`, 403);
  await student.request('/api/matriculas', 403);
  assert.equal((await student.request(`/api/dashboard?periodo_id=${periodo.id}`, 200)).datos.tipo, 'estudiante');
  await student.request('/api/auth/clave', 204, 'PUT', { actual: `Alumno${tag}x`, nueva: `Nueva${tag}clave` });
  await student.request('/api/auth/logout', 204, 'POST');
  await student.request('/api/auth/sesion', 401);
  await student.login(`alu${tag}`, `Nueva${tag}clave`);
  check('estudiante: boleta propia (JSON y HTML), acceso denegado a datos ajenos y cambio de contraseña');

  assert.match(await admin.request(`/api/secciones/${s1.id}/acta?formato=html`, 200), /Acta de notas/);
  assert.match(await admin.request(`/api/secciones/${s1.id}/acta?formato=csv`, 200), new RegExp(e1.dni));
  assert.equal((await admin.request(`/api/dashboard?periodo_id=${periodo.id}`, 200)).datos.aprobados, 1);
  assert.equal((await admin.request(`/api/reportes/ranking?periodo_id=${periodo.id}`, 200)).datos.ranking[0].estudiante_id, e1.id);
  assert.equal((await admin.request(`/api/reportes/ranking?periodo_id=${periodo.id}&carrera_id=${degree.id}`, 200)).datos.ranking[0].carrera, degree.nombre);
  assert.equal((await admin.request(`/api/dashboard?periodo_id=${periodo.id}&facultad_id=${faculty.id}&carrera_id=${degree.id}`, 200)).datos.estudiantes, 2);
  assert.equal((await teacher.request(`/api/dashboard?periodo_id=${periodo.id}`, 200)).datos.tipo, 'docente');
  const audit = (await admin.request(`/api/auditoria?entidad=secciones&q=CERRAR_ACTA&limite=50`, 200)).datos;
  assert.ok(audit.some((item) => item.entidad_id === s1.id && item.usuario === `doc${tag}`));
  check('acta impresa y CSV (Express), panel, ranking y auditoría del cierre');

  // Limpieza: reabrir el acta y borrar en orden inverso, también a través de la API.
  await admin.request(`/api/secciones/${s1.id}/reabrir-acta`, 200, 'POST');
  for (const nota of (await admin.request(`/api/notas?seccion_id=${s1.id}`, 200)).datos) {
    await admin.request(`/api/notas/${nota.id}`, 204, 'DELETE');
  }
  await admin.request(`/api/evaluaciones/${parcial.id}`, 204, 'DELETE');
  await admin.request(`/api/evaluaciones/${final.id}`, 204, 'DELETE');
  await clean(admin);
  check('limpieza: reapertura de acta y eliminación de todos los datos de prueba');
  console.info('Integración correcta.');
}

async function clean(admin) {
  while (cleanup.length) {
    const path = cleanup.at(-1);
    await admin.request(path, 204, 'DELETE');
    cleanup.pop();
  }
}

run().catch(async (error) => {
  console.error(`✗ ${error.message}`);
  process.exitCode = 1;
  if (!cleanup.length) return;
  const admin = client();
  try {
    await admin.login(adminUser, adminPassword);
    await clean(admin);
  } catch (failure) {
    console.error(`Limpieza incompleta (${cleanup.length} pendiente(s)): ${failure.message}`);
  }
});
