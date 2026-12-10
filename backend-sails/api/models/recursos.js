// Modelos de la API: esquemas de validación (Zod) y metadatos para los procedimientos.
// Cada recurso declara su tabla (sp_listar_<tabla>), su entidad (sp_registrar_<entidad>…),
// los campos en el orden de los parámetros del procedimiento y los filtros del listado.
const { z } = require('zod');

const text = (min, max) => z.string().trim().min(min).max(max);
const id = z.number().int().positive().max(4294967295);
const optionalId = id.nullable().optional().transform((value) => value ?? null);
const idParam = z.string().regex(/^[1-9]\d{0,9}$/).transform(Number).pipe(id);
const filterId = z.string().regex(/^\d{1,10}$/).transform(Number).pipe(z.number().max(4294967295)).optional().default(0);
const twoDecimals = (value) => Math.abs(value * 100 - Math.round(value * 100)) < 1e-8;
const grade = z.number().min(0).max(20).refine(twoDecimals);
const time = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/);
const password = z.string().min(10).max(72).regex(/[A-Za-zÁÉÍÓÚÑáéíóúñ]/).regex(/\d/);
const catalogCode = text(2, 16).toUpperCase().regex(/^[A-Z0-9]+(?:-[A-Z0-9]+)*$/);

const person = {
  dni: z.string().trim().regex(/^\d{8}$/),
  nombres: text(2, 100),
  apellidos: text(2, 100),
  correo: z.string().trim().toLowerCase().max(150).pipe(z.email()),
};

function model(table, entity, shape, options = {}) {
  const base = z.strictObject(shape);
  return {
    table,
    path: options.path || table,
    entity,
    shape,
    schema: options.refine ? options.refine(base) : base,
    fields: Object.keys(shape),
    filters: options.filters || [],
    messages: options.messages || {},
  };
}

const resources = {
  facultades: model('facultades', 'facultad', {
    codigo: catalogCode, nombre: text(2, 120),
    decano: text(2, 120).nullable().optional().transform((value) => value ?? null),
  }),
  carreras: model('carreras', 'carrera', {
    codigo: catalogCode, nombre: text(2, 120), facultad_id: id, ciclos: z.number().int().min(1).max(16),
  }, { filters: ['facultad_id'] }),
  plan_estudios: model('plan_estudios', 'item_plan', {
    carrera_id: id, curso_id: id, ciclo: z.number().int().min(1).max(16), tipo: z.enum(['OBLIGATORIO', 'ELECTIVO']),
  }, { path: 'plan-estudios', filters: ['carrera_id'], messages: { duplicate: 'Este curso ya forma parte del plan de la carrera.' } }),
  estudiantes: model('estudiantes', 'estudiante', { ...person, carrera_id: optionalId }, {
    filters: ['facultad_id', 'carrera_id'],
    messages: { duplicate: 'Ya existe un estudiante con ese DNI o correo.' },
  }),
  docentes: model('docentes', 'docente', { ...person, especialidad: text(2, 100) }, {
    messages: { duplicate: 'Ya existe un docente con ese DNI o correo.' },
  }),
  cursos: model('cursos', 'curso', {
    codigo: text(2, 16).toUpperCase().regex(/^[A-Z0-9]+(?:-[A-Z0-9]+)*$/),
    nombre: text(2, 100),
    creditos: z.number().int().min(1).max(12),
    docente_id: id,
    prerrequisito_id: optionalId,
    facultad_id: optionalId,
  }, { filters: ['facultad_id', 'carrera_id'], messages: { duplicate: 'Ya existe un curso con ese código.' } }),
  periodos: model('periodos', 'periodo', {
    codigo: text(4, 10).toUpperCase().regex(/^\d{4}-[A-Z0-9]{1,5}$/),
    nombre: text(3, 60),
    fecha_inicio: z.iso.date(),
    fecha_fin: z.iso.date(),
    estado: z.enum(['PLANIFICADO', 'ABIERTO', 'CERRADO']),
    max_creditos: z.number().int().min(1).max(40),
  }, {
    refine: (schema) => schema.refine((data) => data.fecha_fin > data.fecha_inicio, { path: ['fecha_fin'] }),
    messages: { duplicate: 'Ya existe un periodo con ese código.' },
  }),
  secciones: model('secciones', 'seccion', {
    curso_id: id,
    periodo_id: id,
    codigo: text(1, 4).toUpperCase().regex(/^[A-Z0-9]{1,4}$/),
    docente_id: id,
    aula: text(2, 30),
    dia: z.number().int().min(1).max(6),
    hora_inicio: time,
    hora_fin: time,
    cupo: z.number().int().min(1).max(200),
  }, {
    filters: ['periodo_id', 'docente_id'],
    refine: (schema) => schema.refine((data) => data.hora_fin > data.hora_inicio, { path: ['hora_fin'] }),
    messages: { duplicate: 'Ya existe esa sección para el curso en el periodo elegido.' },
  }),
  matriculas: model('matriculas', 'matricula', {
    estudiante_id: id,
    seccion_id: id,
  }, { filters: ['periodo_id', 'seccion_id'] }),
  notas: model('notas', 'nota', {
    matricula_id: id,
    evaluacion_id: id,
    calificacion: grade,
  }, {
    filters: ['seccion_id', 'docente_id'],
    messages: { duplicate: 'Esa evaluación ya tiene nota para el estudiante. Edítala en lugar de registrarla.' },
  }),
  evaluaciones: model('evaluaciones', 'evaluacion', {
    nombre: text(2, 80),
    peso: z.number().gt(0).max(100).refine(twoDecimals),
  }, { messages: { duplicate: 'La sección ya tiene una evaluación con ese nombre.' } }),
  usuarios: model('usuarios', 'usuario', {
    usuario: z.string().trim().toLowerCase().regex(/^[a-z0-9._-]{3,40}$/),
    nombre: text(2, 120),
    correo: person.correo,
    rol_id: z.number().int().min(1).max(4),
    docente_id: optionalId,
    estudiante_id: optionalId,
    activo: z.boolean().transform(Number),
  }, { messages: { duplicate: 'Ya existe una cuenta con ese usuario, correo o persona vinculada.' } }),
};

const nuevaCuenta = resources.usuarios.schema.extend({ clave: password });

const listQuery = z.object({
  q: z.string().trim().max(100).optional().default(''),
  pagina: z.string().regex(/^[1-9]\d{0,6}$/).transform(Number).optional().default(1),
  limite: z.string().regex(/^[1-9]\d?$/).transform(Number).pipe(z.number().max(50)).optional().default(10),
  periodo_id: filterId,
  seccion_id: filterId,
  docente_id: filterId,
  facultad_id: filterId,
  carrera_id: filterId,
  entidad: z.string().regex(/^[a-z_]{0,30}$/).optional().default(''),
});

const periodoQuery = z.object({ periodo_id: filterId });
const academicQuery = periodoQuery.extend({ facultad_id: filterId, carrera_id: filterId });
const formatoQuery = z.object({
  periodo_id: filterId,
  formato: z.enum(['json', 'html', 'csv']).optional().default('json'),
});

const login = z.strictObject({ usuario: z.string().trim().toLowerCase().min(1).max(150), clave: z.string().min(1).max(200) });
const cambioClave = z.strictObject({ actual: z.string().min(1).max(200), nueva: password });
const nuevaClave = z.strictObject({ clave: password });

const lote = z.strictObject({
  notas: z.array(z.strictObject({
    matricula_id: id,
    evaluacion_id: id,
    calificacion: grade.nullable(),
  })).min(1).max(3000),
});

const fieldMessages = {
  dni: 'Escribe exactamente ocho dígitos.',
  nombres: 'Escribe entre 2 y 100 caracteres.',
  apellidos: 'Escribe entre 2 y 100 caracteres.',
  correo: 'Escribe un correo electrónico válido de hasta 150 caracteres.',
  especialidad: 'Escribe entre 2 y 100 caracteres.',
  codigo: 'Revisa el formato del código.',
  nombre: 'Revisa la longitud del nombre.',
  creditos: 'Ingresa un número entero entre 1 y 12.',
  docente_id: 'Selecciona un docente.',
  prerrequisito_id: 'Selecciona un curso válido o déjalo vacío.',
  estudiante_id: 'Selecciona un estudiante.',
  curso_id: 'Selecciona un curso.',
  carrera_id: 'Selecciona una carrera.',
  facultad_id: 'Selecciona una facultad.',
  ciclos: 'Ingresa una duración de 1 a 16 ciclos.',
  ciclo: 'Ingresa un ciclo de 1 a 16.',
  tipo: 'Selecciona si la unidad es obligatoria o electiva.',
  decano: 'Escribe entre 2 y 120 caracteres.',
  periodo_id: 'Selecciona un periodo.',
  seccion_id: 'Selecciona una sección.',
  matricula_id: 'Selecciona una matrícula.',
  evaluacion_id: 'Selecciona una evaluación.',
  fecha_inicio: 'Ingresa una fecha válida.',
  fecha_fin: 'La fecha de fin debe ser posterior a la de inicio.',
  estado: 'Selecciona un estado.',
  max_creditos: 'Ingresa un número entero entre 1 y 40.',
  aula: 'Escribe entre 2 y 30 caracteres.',
  dia: 'Selecciona un día de lunes a sábado.',
  hora_inicio: 'Ingresa una hora válida (HH:MM).',
  hora_fin: 'La hora de fin debe ser posterior a la de inicio.',
  cupo: 'Ingresa un cupo entre 1 y 200.',
  calificacion: 'Ingresa una nota de 0 a 20 con hasta dos decimales.',
  peso: 'Ingresa un peso mayor que 0 y hasta 100, con hasta dos decimales.',
  usuario: 'Usa de 3 a 40 letras minúsculas, números, punto, guion o guion bajo.',
  rol_id: 'Selecciona un rol.',
  activo: 'Indica si la cuenta está activa.',
  clave: 'Usa de 10 a 72 caracteres con al menos una letra y un número.',
  nueva: 'Usa de 10 a 72 caracteres con al menos una letra y un número.',
  actual: 'Escribe tu contraseña actual.',
  notas: 'Revisa las notas: cada una debe estar entre 0 y 20 con hasta dos decimales.',
  q: 'La búsqueda admite hasta 100 caracteres.',
  pagina: 'Indica una página válida.',
  limite: 'Indica un límite de 1 a 50 registros.',
  formato: 'Formato no admitido.',
  entidad: 'Entidad no válida.',
  id: 'Indica un identificador válido.',
};

module.exports = {
  academicQuery, cambioClave, fieldMessages, formatoQuery, idParam, listQuery, login, lote,
  nuevaClave, nuevaCuenta, periodoQuery, resources,
};
