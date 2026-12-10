const { z } = require('zod');

const text = (min, max) => z.string().trim().min(min).max(max);
const id = z.number().int().positive().max(4294967295);
const idParam = z.string().regex(/^[1-9]\d{0,9}$/).transform(Number).pipe(id);
const person = {
  dni: z.string().trim().regex(/^\d{8}$/),
  nombres: text(2, 100),
  apellidos: text(2, 100),
  correo: z.string().trim().toLowerCase().max(150).pipe(z.email()),
};
const nota = z.number().min(0).max(20).refine(
  (value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-8,
);

function model(table, entity, shape, messages) {
  return { table, entity, schema: z.strictObject(shape), fields: Object.keys(shape), messages };
}

const resources = {
  estudiantes: model('estudiantes', 'estudiante', person),
  docentes: model('docentes', 'docente', { ...person, especialidad: text(2, 100) }),
  cursos: model('cursos', 'curso', {
    codigo: text(2, 16).toUpperCase().regex(/^[A-Z0-9]+(?:-[A-Z0-9]+)*$/),
    nombre: text(2, 100),
    creditos: z.number().int().min(1).max(12),
    docente_id: id,
  }, { duplicate: 'Ya existe un curso con ese código.' }),
  notas: model('notas', 'nota', {
    estudiante_id: id,
    curso_id: id,
    evaluacion: text(2, 80),
    calificacion: nota,
  }, { duplicate: 'Esa evaluación ya existe para el estudiante y curso seleccionados.' }),
};

const listQuery = z.object({
  q: z.string().trim().max(100).optional().default(''),
  pagina: z.string().regex(/^[1-9]\d{0,6}$/).transform(Number).optional().default(1),
  limite: z.string().regex(/^[1-9]\d?$/).transform(Number).pipe(z.number().max(50)).optional().default(10),
});

const fieldMessages = {
  dni: 'Escribe exactamente ocho dígitos.',
  nombres: 'Escribe entre 2 y 100 caracteres.',
  apellidos: 'Escribe entre 2 y 100 caracteres.',
  correo: 'Escribe un correo electrónico válido de hasta 150 caracteres.',
  especialidad: 'Escribe entre 2 y 100 caracteres.',
  codigo: 'Usa entre 2 y 16 letras o números, con guiones entre grupos.',
  nombre: 'Escribe entre 2 y 100 caracteres.',
  creditos: 'Ingresa un número entero entre 1 y 12.',
  docente_id: 'Selecciona un docente.',
  estudiante_id: 'Selecciona un estudiante.',
  curso_id: 'Selecciona un curso.',
  evaluacion: 'Escribe entre 2 y 80 caracteres.',
  calificacion: 'Ingresa una nota de 0 a 20 con hasta dos decimales.',
  q: 'La búsqueda admite hasta 100 caracteres.',
  pagina: 'Indica una página válida.',
  limite: 'Indica un límite de 1 a 50 registros.',
  id: 'Indica un identificador válido.',
};

module.exports = { fieldMessages, idParam, listQuery, resources };
