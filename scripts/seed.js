const db = require('../database/client');

const teacherData = [
  ['Lucía', 'Mendoza', 'Programación'],
  ['Martín', 'Salazar', 'Bases de datos'],
  ['Rocío', 'Paredes', 'Diseño de interfaces'],
  ['Diego', 'Valdivia', 'Matemática'],
  ['Carmen', 'Flores', 'Gestión de proyectos'],
];
const studentData = [
  ['Ana', 'Rivera'], ['Bruno', 'Castillo'], ['Camila', 'Vega'], ['Daniel', 'Torres'],
  ['Elena', 'Mora'], ['Fabio', 'León'], ['Gabriela', 'Suárez'], ['Hugo', 'Romero'],
  ['Inés', 'García'], ['Javier', 'Ortiz'], ['Karla', 'Medina'], ['Luis', 'Ríos'],
];
const courseData = [
  ['PRO-101', 'Programación web', 4, 0],
  ['BDA-102', 'Bases de datos', 4, 1],
  ['DIS-103', 'Diseño de interfaces', 3, 2],
  ['MAT-104', 'Matemática aplicada', 3, 3],
  ['GES-105', 'Gestión de proyectos', 3, 4],
  ['API-106', 'Servicios web', 4, 0],
];
const grades = [18, 14.5, 9, 16, 11.5, 19, 15, 13, 18.25, 15.75, 12.5, 17.5, 10.5, 20, 16.75];

async function ensure(entity, plural, values) {
  try {
    const [[record]] = await db.call(`sp_registrar_${entity}`, values);
    return record;
  } catch (error) {
    if (error.code !== 'ER_DUP_ENTRY') throw error;
    const [matches] = await db.call(`sp_listar_${plural}`, [values[0], 10, 0]);
    const record = matches.find((item) => (item.dni || item.codigo) === values[0]);
    if (record) return record;
    throw error;
  }
}

async function seed() {
  if (process.env.NODE_ENV === 'production' && process.env.ALLOW_DEMO_SEED !== 'true') {
    throw new Error('Define ALLOW_DEMO_SEED=true si deseas cargar datos ficticios en producción.');
  }
  const teachers = [];
  const students = [];
  const courses = [];

  for (const [i, [name, last, specialty]] of teacherData.entries()) {
    teachers.push(await ensure('docente', 'docentes', [
      String(91234001 + i), name, last, `docente${i + 1}@example.test`, specialty,
    ]));
  }
  for (const [i, [name, last]] of studentData.entries()) {
    students.push(await ensure('estudiante', 'estudiantes', [
      String(92345001 + i), name, last, `estudiante${i + 1}@example.test`,
    ]));
  }
  for (const [code, name, credits, teacher] of courseData) {
    courses.push(await ensure('curso', 'cursos', [code, name, credits, teachers[teacher].id]));
  }

  for (const [i, student] of students.entries()) {
    for (const [j, evaluation] of ['Práctica 1', 'Proyecto parcial', 'Examen final'].entries()) {
      const course = courses[(i + Math.floor(j / 2)) % courses.length];
      try {
        await db.call('sp_registrar_nota', [
          student.id, course.id, evaluation, grades[(i * 3 + j) % grades.length],
        ]);
      } catch (error) {
        if (error.code !== 'ER_DUP_ENTRY') throw error;
      }
    }
  }

  console.info('Datos ficticios disponibles.');
}

seed().catch((error) => {
  console.error(`Carga fallida: ${error.code || error.message}`);
  process.exitCode = 1;
}).finally(db.close);
