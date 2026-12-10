const assert = require('node:assert/strict');
const test = require('node:test');
const { idParam, listQuery, resources } = require('../backend-sails/api/models/recursos');

test('el DNI conserva los ceros iniciales y los campos ajenos se rechazan', () => {
  const student = { dni: '00001234', nombres: 'Lucía', apellidos: 'Ríos', correo: 'LUCIA@example.test' };
  assert.equal(resources.estudiantes.schema.parse(student).dni, '00001234');
  assert.equal(resources.estudiantes.schema.parse(student).correo, 'lucia@example.test');
  assert.equal(resources.estudiantes.schema.safeParse({ ...student, id: 10 }).success, false);
});

test('las calificaciones preservan el cero y admiten hasta dos decimales', () => {
  const grade = { estudiante_id: 1, curso_id: 1, evaluacion: 'Práctica' };
  for (const calificacion of [0, 8.11, 20]) {
    assert.equal(resources.notas.schema.parse({ ...grade, calificacion }).calificacion, calificacion);
  }
  for (const calificacion of [-1, 8.111, 20.01, '8']) {
    assert.equal(resources.notas.schema.safeParse({ ...grade, calificacion }).success, false);
  }
});

test('los límites de paginación e identificadores se validan antes de llamar a MySQL', () => {
  assert.deepEqual(listQuery.parse({}), { q: '', pagina: 1, limite: 10 });
  assert.equal(listQuery.safeParse({ pagina: '0' }).success, false);
  assert.equal(listQuery.safeParse({ limite: '51' }).success, false);
  assert.equal(idParam.parse('4294967295'), 4294967295);
  assert.equal(idParam.safeParse('4294967296').success, false);
});
