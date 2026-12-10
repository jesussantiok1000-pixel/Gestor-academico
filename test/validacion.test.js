// Pruebas unitarias (sin base de datos): validación Zod, contraseñas, mapeo de errores y lector SQL.
//   npm test
const assert = require('node:assert/strict');
const test = require('node:test');
const {
  cambioClave, idParam, listQuery, lote, nuevaCuenta, resources,
} = require('../backend-sails/api/models/recursos');
const { AppError, parse, sendError } = require('../backend-sails/api/services/errores');
const { DUMMY_HASH, hashPassword, verifyPassword } = require('../backend-sails/api/services/claves');
const { migrations, parseSql } = require('../scripts/migrate');

const ok = (schema, value) => schema.safeParse(value).success;

test('el DNI conserva los ceros iniciales, el correo se normaliza y los campos ajenos se rechazan', () => {
  const student = { dni: '00001234', nombres: 'Lucía', apellidos: 'Ríos', correo: 'LUCIA@example.test' };
  const parsed = resources.estudiantes.schema.parse(student);
  assert.equal(parsed.dni, '00001234');
  assert.equal(parsed.correo, 'lucia@example.test');
  assert.equal(ok(resources.estudiantes.schema, { ...student, id: 10 }), false);
  assert.equal(ok(resources.estudiantes.schema, { ...student, dni: '1234' }), false);
});

test('las calificaciones van de 0 a 20 con hasta dos decimales y el cero se conserva', () => {
  const grade = { matricula_id: 1, evaluacion_id: 1 };
  for (const calificacion of [0, 8.11, 20]) {
    assert.equal(resources.notas.schema.parse({ ...grade, calificacion }).calificacion, calificacion);
  }
  for (const calificacion of [-1, 8.111, 20.01, '8']) {
    assert.equal(ok(resources.notas.schema, { ...grade, calificacion }), false);
  }
});

test('el lote de notas admite null para borrar y rechaza lotes vacíos', () => {
  assert.equal(ok(lote, { notas: [{ matricula_id: 1, evaluacion_id: 2, calificacion: null }] }), true);
  assert.equal(ok(lote, { notas: [] }), false);
  assert.equal(ok(lote, { notas: [{ matricula_id: 1, evaluacion_id: 2, calificacion: 21 }] }), false);
});

test('periodos y secciones validan reglas entre campos', () => {
  const periodo = { codigo: '2030-i', nombre: 'Periodo 2030-I', fecha_inicio: '2030-03-01', fecha_fin: '2030-07-31', estado: 'ABIERTO', max_creditos: 22 };
  assert.equal(resources.periodos.schema.parse(periodo).codigo, '2030-I');
  assert.equal(ok(resources.periodos.schema, { ...periodo, fecha_fin: '2030-02-01' }), false);
  assert.equal(ok(resources.periodos.schema, { ...periodo, estado: 'ABIERTA' }), false);

  const seccion = { curso_id: 1, periodo_id: 1, codigo: 'a', docente_id: 1, aula: 'Lab 1', dia: 1, hora_inicio: '08:00', hora_fin: '10:00', cupo: 30 };
  assert.equal(resources.secciones.schema.parse(seccion).codigo, 'A');
  assert.equal(ok(resources.secciones.schema, { ...seccion, hora_fin: '07:00' }), false);
  assert.equal(ok(resources.secciones.schema, { ...seccion, dia: 7 }), false);
});

test('evaluaciones: el peso es mayor que 0 y como máximo 100', () => {
  assert.equal(ok(resources.evaluaciones.schema, { nombre: 'Parcial', peso: 25.5 }), true);
  assert.equal(ok(resources.evaluaciones.schema, { nombre: 'Parcial', peso: 0 }), false);
  assert.equal(ok(resources.evaluaciones.schema, { nombre: 'Parcial', peso: 100.5 }), false);
});

test('las contraseñas nuevas exigen 10 a 72 caracteres con letras y números', () => {
  const account = { usuario: 'Ana.Rios', nombre: 'Ana Ríos', correo: 'ana@example.test', rol_id: 2, docente_id: null, estudiante_id: null, activo: true };
  const parsed = nuevaCuenta.parse({ ...account, clave: 'Segura#2026' });
  assert.equal(parsed.usuario, 'ana.rios');
  assert.equal(parsed.activo, 1);
  for (const nueva of ['corta1', 'sinnumeros-largos', '1234567890', 'a1'.repeat(37)]) {
    assert.equal(ok(cambioClave, { actual: 'x', nueva }), false, nueva);
  }
});

test('los límites de paginación e identificadores se validan antes de llamar a MySQL', () => {
  const query = listQuery.parse({});
  assert.equal(query.pagina, 1);
  assert.equal(query.limite, 10);
  assert.equal(query.periodo_id, 0);
  assert.equal(listQuery.parse({ periodo_id: '7' }).periodo_id, 7);
  assert.equal(ok(listQuery, { pagina: '0' }), false);
  assert.equal(ok(listQuery, { limite: '51' }), false);
  assert.equal(ok(listQuery, { periodo_id: '-1' }), false);
  assert.equal(idParam.parse('4294967295'), 4294967295);
  assert.equal(ok(idParam, '4294967296'), false);
});

test('scrypt: el hash es único por sal y solo valida la contraseña correcta', async () => {
  const first = await hashPassword('Segura#2026');
  const second = await hashPassword('Segura#2026');
  assert.match(first, /^scrypt\$\d+\$\d+\$\d+\$/);
  assert.notEqual(first, second);
  assert.equal(await verifyPassword('Segura#2026', first), true);
  assert.equal(await verifyPassword('segura#2026', first), false);
  assert.equal(await verifyPassword('cualquiera', DUMMY_HASH), false);
  assert.equal(await verifyPassword('x', 'no-es-un-hash'), false);
});

function response() {
  return {
    status(code) { this.code = code; return this; },
    json(body) { this.body = body; return this; },
  };
}

test('los errores de MySQL y de negocio se traducen a códigos HTTP coherentes', () => {
  const cases = [
    [{ code: 'ER_SIGNAL_EXCEPTION', sqlMessage: 'SIN_VACANTES|La sección no tiene vacantes.' }, 409, 'SIN_VACANTES'],
    [{ code: 'ER_SIGNAL_EXCEPTION', sqlMessage: 'NOTAS_INVALIDAS|Revisa las notas.' }, 400, 'NOTAS_INVALIDAS'],
    [{ code: 'ER_DUP_ENTRY' }, 409, 'DUPLICADO'],
    [{ code: 'ER_ROW_IS_REFERENCED_2' }, 409, 'REGISTRO_EN_USO'],
    [{ code: 'ER_CHECK_CONSTRAINT_VIOLATED' }, 400, 'DATOS_INVALIDOS'],
    [new AppError(403, 'SIN_PERMISO', 'No.'), 403, 'SIN_PERMISO'],
  ];
  for (const [error, status, code] of cases) {
    const res = sendError(response(), error);
    assert.equal(res.code, status);
    assert.equal(res.body.error.codigo, code);
  }
  const original = console.error;
  console.error = () => {};
  try {
    const res = sendError(response(), new Error('ECONNREFUSED 127.0.0.1:3306'));
    assert.equal(res.code, 500);
    assert.doesNotMatch(JSON.stringify(res.body), /ECONNREFUSED/);
  } finally {
    console.error = original;
  }
  assert.throws(() => parse(resources.docentes.schema, { dni: 'x' }), (error) => error.status === 400 && 'dni' in error.fields);
});

test('el lector SQL respeta DELIMITER, comentarios y sentencias incompletas', () => {
  const sql = [
    '-- comentario', 'CREATE TABLE t (id INT);', 'DELIMITER $$',
    'CREATE PROCEDURE p()', 'BEGIN', '  SELECT 1;', 'END$$', 'DELIMITER ;', 'CALL p();',
  ].join('\n');
  const statements = parseSql(sql);
  assert.equal(statements.length, 3);
  assert.match(statements[1], /BEGIN\n {2}SELECT 1;\nEND$/);
  assert.throws(() => parseSql('SELECT 1'), /incompleta/);
  assert.deepEqual(migrations.at(-1), { version: '006_bloqueo_progresivo', files: ['006_bloqueo_progresivo.sql'] });
});
