const assert = require('node:assert/strict');
const { randomInt } = require('node:crypto');

const base = process.env.TEST_BASE_URL || `http://127.0.0.1:${process.env.PORT || 3000}`;
const token = process.env.ADMIN_USER && process.env.ADMIN_PASSWORD
  ? Buffer.from(`${process.env.ADMIN_USER}:${process.env.ADMIN_PASSWORD}`).toString('base64')
  : null;
const testId = String(randomInt(10000000, 99999999));
const cleanup = [];

async function request(path, status, method = 'GET', payload, extra = {}) {
  const response = await fetch(base + path, {
    method,
    headers: {
      ...(token ? { Authorization: `Basic ${token}` } : {}),
      ...(payload === undefined ? {} : { 'Content-Type': 'application/json' }),
      ...extra,
    },
    body: payload === undefined ? undefined : JSON.stringify(payload),
    signal: AbortSignal.timeout(15000),
  });
  const raw = await response.text();
  assert.equal(response.status, status, `${method} ${path}: ${raw}`);
  return raw && response.headers.get('content-type')?.includes('application/json') ? JSON.parse(raw) : raw;
}

async function create(name, payload) {
  const { datos } = await request(`/api/${name}`, 201, 'POST', payload);
  const path = `/api/${name}/${datos.id}`;
  cleanup.push(path);
  assert.equal((await request(path, 200)).datos.id, datos.id);
  return datos;
}

async function search(name, query, id) {
  const { datos, paginacion } = await request(`/api/${name}?q=${encodeURIComponent(query)}&limite=10`, 200);
  assert.ok(paginacion.total >= 1);
  assert.ok(datos.some((record) => record.id === id));
}

async function run() {
  assert.match(await request('/', 200), /Gestión académica/);
  assert.equal((await request('/salud', 200)).estado, 'ok');
  assert.equal((await request('/api/salud', 200)).baseDatos, 'conectada');
  await request('/api/inexistente', 404);
  const baseline = (await request('/api/dashboard', 200)).datos;

  const person = { dni: testId, nombres: 'María Test', apellidos: 'Demostración', correo: `alumna${testId}@example.test` };
  const teacherData = { ...person, correo: `docente${testId}@example.test`, especialidad: `Sistemas ${testId}` };
  const badDni = await request('/api/estudiantes', 400, 'POST', { ...person, dni: '123' });
  assert.ok(badDni.error.campos.dni);
  await request('/api/estudiantes', 415, 'POST');
  await request('/api/estudiantes', 403, 'POST', person, { 'Sec-Fetch-Site': 'cross-site' });
  const student = await create('estudiantes', person);
  await request('/api/estudiantes', 409, 'POST', person);
  await search('estudiantes', testId, student.id);
  await search('estudiantes', 'demostracion', student.id);
  const teacher = await create('docentes', teacherData);
  await search('docentes', teacherData.especialidad, teacher.id);
  const courseData = { codigo: `API-${testId}`, nombre: `Curso ${testId}`, creditos: 4, docente_id: teacher.id };
  const course = await create('cursos', courseData);
  await search('cursos', courseData.codigo, course.id);
  const gradeData = { estudiante_id: student.id, curso_id: course.id, evaluacion: 'Examen', calificacion: 14.25 };
  for (const calificacion of [20.01, -1, 12.001, '14']) {
    const error = await request('/api/notas', 400, 'POST', { ...gradeData, calificacion });
    assert.ok(error.error.campos.calificacion);
  }
  const grade = await create('notas', gradeData);
  await search('notas', testId, grade.id);
  await request('/api/notas', 409, 'POST', gradeData);
  await request(`/api/docentes/${teacher.id}`, 409, 'DELETE');
  await request(`/api/cursos/${course.id}`, 409, 'DELETE');
  await request(`/api/estudiantes/${student.id}`, 409, 'DELETE');

  const edits = [
    ['estudiantes', student.id, { ...person, nombres: 'María Actualizada' }, 'nombres'],
    ['docentes', teacher.id, { ...teacherData, especialidad: 'Programación' }, 'especialidad'],
    ['cursos', course.id, { ...courseData, creditos: 5 }, 'creditos'],
    ['notas', grade.id, { ...gradeData, calificacion: 18.75 }, 'calificacion'],
  ];
  for (const [resource, id, payload, field] of edits) {
    const { datos } = await request(`/api/${resource}/${id}`, 200, 'PUT', payload);
    assert.equal(datos[field], payload[field]);
  }

  const extra = await create('notas', { ...gradeData, evaluacion: 'Tarea', calificacion: 0 });
  assert.equal(extra.calificacion, 0);
  const average = (await request(`/api/notas/promedios/${student.id}`, 200)).datos;
  assert.deepEqual(average.general, { evaluaciones: 2, promedio: 9.38 });
  assert.equal(average.cursos[0].promedio, 9.38);
  const report = (await request('/api/dashboard', 200)).datos;
  assert.equal(report.estudiantes, baseline.estudiantes + 1);
  assert.equal(report.docentes, baseline.docentes + 1);
  assert.equal(report.cursos, baseline.cursos + 1);
  assert.equal(report.notas, baseline.notas + 2);
  assert.equal(report.distribucion[0], baseline.distribucion[0] + 1);
  assert.equal(report.distribucion[3], baseline.distribucion[3] + 1);

  while (cleanup.length) {
    const path = cleanup.at(-1);
    await request(path, 204, 'DELETE');
    cleanup.pop();
    await request(path, 404);
  }
  console.info('Integración correcta: CRUD de cuatro módulos, búsqueda, validación, integridad y promedios.');
}

run().catch(async (error) => {
  console.error(error.message);
  process.exitCode = 1;
  for (const path of cleanup.reverse()) {
    await request(path, 204, 'DELETE').catch((failure) => console.error(failure.message));
  }
});
