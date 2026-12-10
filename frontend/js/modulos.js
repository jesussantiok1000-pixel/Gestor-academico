// Configuración declarativa de los módulos CRUD: campos del formulario, columnas de la
// tabla, filtros, acciones y roles que pueden ver o modificar cada módulo.
import { api } from './api.js';
import { confirmar, openForm } from './editor.js';
import { notify } from './vista.js';

export const ADMIN = ['ADMIN'];
export const GESTION = ['ADMIN', 'SECRETARIA'];

const person = [
  { name: 'dni', label: 'DNI', digits: true, min: 8, max: 8, pattern: 'dni', patternMessage: 'Escribe exactamente ocho dígitos.' },
  { name: 'nombres', label: 'Nombres', min: 2, max: 100 },
  { name: 'apellidos', label: 'Apellidos', min: 2, max: 100 },
  { name: 'correo', label: 'Correo electrónico', type: 'email', max: 150 },
];
const fullName = ({ nombres, apellidos }) => `${nombres} ${apellidos}`;
const personColumns = [['DNI', 'dni'], ['Nombre completo', fullName], ['Correo electrónico', 'correo']];
const dias = [[1, 'Lunes'], [2, 'Martes'], [3, 'Miércoles'], [4, 'Jueves'], [5, 'Viernes'], [6, 'Sábado']];
const roles = [[1, 'Administrador'], [2, 'Secretaría académica'], [3, 'Docente'], [4, 'Estudiante']];
const catalogCode = { name: 'codigo', label: 'Código', min: 2, max: 16, upper: true, pattern: 'codigo', patternMessage: 'Usa letras, números o guiones entre grupos.' };
const facultyFilter = { name: 'facultad_id', label: 'Facultad', options: 'facultades' };
const degreeFilter = { name: 'carrera_id', label: 'Carrera', options: 'carreras' };
const planLink = (record) => `#carreras/${record.id}`;

export function curriculumModule(career) {
  return {
    title: 'Plan de estudios', singular: 'unidad didáctica', roles: GESTION,
    description: `${career.nombre} · ${career.ciclos} ciclos`,
    back: { href: '#carreras', label: 'Volver a Carreras' },
    search: 'Código o nombre de la unidad', fixedFilters: { carrera_id: career.id },
    fields: [
      { name: 'carrera_id', label: 'Carrera', choices: [[career.id, career.nombre]], numeric: true, default: career.id, wide: true },
      { name: 'curso_id', label: 'Unidad didáctica', options: 'cursos', wide: true },
      { name: 'ciclo', label: 'Ciclo', type: 'number', min: 1, max: career.ciclos, step: 1 },
      { name: 'tipo', label: 'Tipo', choices: [['OBLIGATORIO', 'Obligatoria'], ['ELECTIVO', 'Electiva']], default: 'OBLIGATORIO' },
    ],
    columns: [['Ciclo', 'ciclo'], ['Código', 'curso_codigo'], ['Unidad didáctica', 'curso'], ['Créditos', 'creditos'], ['Tipo', 'tipo']],
    label: (record) => record.curso,
  };
}

export const modules = {
  facultades: {
    title: 'Facultades', singular: 'facultad', icon: 'building', roles: GESTION,
    description: 'Organiza las facultades que ofrecen carreras y unidades didácticas.',
    search: 'Código, facultad o decano',
    fields: [catalogCode, { name: 'nombre', label: 'Nombre', min: 2, max: 120 }, { name: 'decano', label: 'Decano o decana', min: 2, max: 120, optional: true }],
    columns: [['Código', 'codigo'], ['Facultad', 'nombre'], ['Decano o decana', 'decano']],
    label: (record) => record.nombre,
  },
  carreras: {
    title: 'Carreras', singular: 'carrera', icon: 'mortarboard', roles: GESTION,
    description: 'Administra las carreras y organiza sus unidades por ciclo.',
    search: 'Código, carrera o facultad', filters: [facultyFilter],
    fields: [
      catalogCode, { name: 'nombre', label: 'Nombre', min: 2, max: 120 },
      { name: 'facultad_id', label: 'Facultad', options: 'facultades' },
      { name: 'ciclos', label: 'Duración en ciclos', type: 'number', min: 1, max: 16, step: 1, default: 10 },
    ],
    columns: [['Código', 'codigo'], ['Carrera', 'nombre'], ['Facultad', 'facultad'], ['Ciclos', 'ciclos']],
    rowActions: [{ icon: 'list-ul', label: 'Plan de estudios', href: planLink }],
    detailLink: { href: planLink, label: 'Abrir plan de estudios' },
    label: (record) => record.nombre,
  },
  estudiantes: {
    title: 'Estudiantes', singular: 'estudiante', icon: 'people', roles: GESTION,
    description: 'Registro de estudiantes. Busca por DNI, nombres o apellidos.',
    search: 'DNI, nombre o carrera', filters: [facultyFilter, degreeFilter],
    fields: [...person, { name: 'carrera_id', label: 'Carrera', options: 'carreras', wide: true }],
    columns: [...personColumns, ['Carrera', 'carrera'], ['Facultad', 'facultad']], label: fullName,
  },
  docentes: {
    title: 'Docentes', singular: 'docente', icon: 'person-video3', roles: GESTION,
    description: 'Plana docente y sus especialidades.',
    search: 'DNI, nombre o especialidad',
    fields: [...person, { name: 'especialidad', label: 'Especialidad', min: 2, max: 100 }],
    columns: [...personColumns, ['Especialidad', 'especialidad']], label: fullName,
  },
  cursos: {
    title: 'Cursos', singular: 'curso', icon: 'journals', roles: GESTION,
    description: 'Plan de estudios: créditos, coordinador y prerrequisitos.',
    search: 'Código, curso, especialidad o docente', filters: [facultyFilter, degreeFilter],
    fields: [
      { name: 'codigo', label: 'Código', min: 2, max: 16, upper: true, pattern: 'codigo', patternMessage: 'Usa letras o números, con guiones entre grupos (ej. BDA-102).' },
      { name: 'nombre', label: 'Nombre del curso', min: 2, max: 100 },
      { name: 'creditos', label: 'Créditos', type: 'number', min: 1, max: 12, step: 1 },
      { name: 'docente_id', label: 'Docente coordinador', options: 'docentes' },
      { name: 'facultad_id', label: 'Facultad que dicta el curso', options: 'facultades' },
      { name: 'prerrequisito_id', label: 'Prerrequisito', options: 'cursos', optional: true, emptyLabel: 'Sin prerrequisito', wide: true },
    ],
    columns: [['Código', 'codigo'], ['Curso', 'nombre'], ['Facultad', 'facultad'], ['Especialidad', 'especialidad'], ['Créditos', 'creditos'], ['Coordinador', 'docente'], ['Prerrequisito', (r) => r.prerrequisito || '—']],
    label: (record) => record.nombre,
  },
  periodos: {
    title: 'Periodos', singular: 'periodo', icon: 'calendar3', roles: GESTION, writeRoles: ADMIN,
    description: 'Semestres académicos. La matrícula solo procede en periodos abiertos.',
    search: 'Código, nombre o estado',
    fields: [
      { name: 'codigo', label: 'Código', min: 4, max: 10, upper: true, help: 'Ejemplo: 2027-I' },
      { name: 'nombre', label: 'Nombre', min: 3, max: 60 },
      { name: 'fecha_inicio', label: 'Fecha de inicio', type: 'date' },
      { name: 'fecha_fin', label: 'Fecha de fin', type: 'date' },
      { name: 'estado', label: 'Estado', choices: [['PLANIFICADO', 'Planificado'], ['ABIERTO', 'Abierto'], ['CERRADO', 'Cerrado']] },
      { name: 'max_creditos', label: 'Créditos máximos por estudiante', type: 'number', min: 1, max: 40, step: 1, default: 22 },
    ],
    rules: [(v) => v.fecha_inicio && v.fecha_fin && v.fecha_fin <= v.fecha_inicio && ['fecha_fin', 'La fecha de fin debe ser posterior a la de inicio.']],
    columns: [['Código', 'codigo'], ['Nombre', 'nombre'], ['Inicio', 'fecha_inicio', 'date'], ['Fin', 'fecha_fin', 'date'], ['Estado', 'estado', 'badge'], ['Secciones', 'secciones']],
    label: (record) => record.codigo,
  },
  secciones: {
    title: 'Secciones', singular: 'sección', icon: 'grid-3x3-gap', roles: GESTION,
    description: 'Oferta del periodo: docente, aula, horario y cupo de cada curso.',
    search: 'Curso, docente o aula',
    filters: [{ name: 'periodo_id', label: 'Periodo', options: 'periodos' }],
    fields: [
      { name: 'curso_id', label: 'Curso', options: 'cursos' },
      { name: 'periodo_id', label: 'Periodo', options: 'periodos' },
      { name: 'codigo', label: 'Sección', min: 1, max: 4, upper: true, help: 'Ejemplo: A, B' },
      { name: 'docente_id', label: 'Docente', options: 'docentes' },
      { name: 'aula', label: 'Aula', min: 2, max: 30 },
      { name: 'dia', label: 'Día', choices: dias, numeric: true },
      { name: 'hora_inicio', label: 'Hora de inicio', type: 'time' },
      { name: 'hora_fin', label: 'Hora de fin', type: 'time' },
      { name: 'cupo', label: 'Cupo', type: 'number', min: 1, max: 200, step: 1, default: 30 },
    ],
    rules: [(v) => v.hora_inicio && v.hora_fin && v.hora_fin <= v.hora_inicio && ['hora_fin', 'La hora de fin debe ser posterior a la de inicio.']],
    columns: [
      ['Curso', (r) => `${r.curso_codigo} · ${r.curso}`], ['Secc.', 'codigo'], ['Periodo', 'periodo'], ['Docente', 'docente'],
      ['Horario', (r) => `${r.dia_nombre} ${r.hora_inicio}–${r.hora_fin} · ${r.aula}`],
      ['Matriculados', (r) => `${r.matriculados} / ${r.cupo}`], ['Acta', (r) => (r.acta_cerrada ? 'CERRADO' : 'ABIERTO'), 'badge'],
    ],
    rowActions: [{ action: 'grades', icon: 'clipboard-data', label: 'Registro de notas', href: (r) => `#notas/${r.id}` }],
    label: (record) => `${record.curso} (${record.codigo})`,
  },
  matriculas: {
    title: 'Matrículas', singular: 'matrícula', icon: 'person-check', roles: GESTION, deleteRoles: ADMIN, editable: false,
    description: 'Inscripción en secciones del plan de la carrera, con validación de cupo, horarios, prerrequisitos y créditos.',
    search: 'DNI, estudiante, curso o estado',
    filters: [{ name: 'periodo_id', label: 'Periodo', options: 'periodos' }],
    fields: [
      { name: 'estudiante_id', label: 'Estudiante', options: 'estudiantes', wide: true },
      { name: 'seccion_id', label: 'Sección (periodos abiertos)', options: 'secciones', optionsQuery: '?matricula=1', wide: true },
    ],
    columns: [
      ['DNI', 'dni'], ['Estudiante', 'estudiante'], ['Curso', (r) => `${r.curso_codigo} · ${r.curso} (${r.seccion})`],
      ['Periodo', 'periodo'], ['Horario', 'horario'], ['Estado', 'estado', 'badge'],
      ['Promedio', (r) => r.promedio_final ?? r.promedio_parcial, 'grade'],
    ],
    rowActions: [{
      action: 'withdraw', icon: 'box-arrow-left', label: 'Retirar', when: (r) => r.estado === 'MATRICULADO',
      async run(record, reload) {
        const ok = await confirmar({
          titulo: 'Retirar matrícula', boton: 'Retirar',
          mensaje: `¿Retirar a ${record.estudiante} de ${record.curso}? Liberará la vacante; sus notas se conservan.`,
        });
        if (!ok) return;
        try {
          await api(`/matriculas/${record.id}/retiro`, { method: 'POST' });
          notify('Matrícula retirada.');
          reload();
        } catch (error) {
          notify(error.message, true);
        }
      },
    }],
    label: (record) => `la matrícula de ${record.estudiante} en ${record.curso}`,
  },
  usuarios: {
    title: 'Usuarios', singular: 'usuario', icon: 'person-gear', roles: ADMIN,
    description: 'Cuentas de acceso y roles. Docentes y estudiantes se vinculan a su ficha.',
    search: 'Usuario, nombre, correo o rol',
    fields: [
      { name: 'usuario', label: 'Usuario', min: 3, max: 40, pattern: 'usuario', patternMessage: 'Usa de 3 a 40 letras, números, punto, guion o guion bajo.' },
      { name: 'nombre', label: 'Nombre visible', min: 2, max: 120 },
      { name: 'correo', label: 'Correo electrónico', type: 'email', max: 150 },
      { name: 'rol_id', label: 'Rol', choices: roles, numeric: true },
      { name: 'docente_id', label: 'Docente vinculado', options: 'docentes', optional: true, help: 'Solo para el rol Docente.' },
      { name: 'estudiante_id', label: 'Estudiante vinculado', options: 'estudiantes', optional: true, help: 'Solo para el rol Estudiante.' },
      { name: 'activo', label: 'Cuenta activa', type: 'checkbox', default: true },
      { name: 'clave', label: 'Contraseña inicial', type: 'password', policy: true, createOnly: true, help: 'De 10 a 72 caracteres, con letras y números.' },
    ],
    rules: [
      (v) => v.rol_id === 3 && !v.docente_id && ['docente_id', 'Vincula la cuenta a un docente.'],
      (v) => v.rol_id === 4 && !v.estudiante_id && ['estudiante_id', 'Vincula la cuenta a un estudiante.'],
      (v) => v.rol_id !== 3 && v.docente_id && ['docente_id', 'Este rol no se vincula a un docente.'],
      (v) => v.rol_id !== 4 && v.estudiante_id && ['estudiante_id', 'Este rol no se vincula a un estudiante.'],
    ],
    columns: [
      ['Usuario', 'usuario'], ['Nombre', 'nombre'], ['Rol', 'rol_nombre'],
      ['Estado', (r) => (r.bloqueado ? 'Bloqueado' : r.activo ? 'Activa' : 'Inactiva')],
      ['Último acceso', 'ultimo_acceso', 'datetime'],
    ],
    rowActions: [{
      action: 'password', icon: 'key', label: 'Restablecer contraseña',
      run(record) {
        openForm({
          title: `Nueva contraseña para ${record.usuario}`, submitLabel: 'Restablecer',
          fields: [{ name: 'clave', label: 'Nueva contraseña', type: 'password', policy: true, wide: true, help: 'Se cerrarán las sesiones abiertas de la cuenta.' }],
          submit: (values) => api(`/usuarios/${record.id}/clave`, { method: 'PUT', data: values }),
          success: 'Contraseña restablecida.',
        });
      },
    }],
    label: (record) => `la cuenta ${record.usuario}`,
  },
  auditoria: {
    title: 'Auditoría', singular: 'evento', icon: 'shield-check', roles: ADMIN, readonly: true,
    description: 'Bitácora inmutable: quién hizo qué y cuándo.',
    search: 'Usuario, acción o entidad',
    filters: [{
      name: 'entidad', label: 'Entidad',
      choices: ['usuarios', 'institucion', 'facultades', 'carreras', 'plan_estudios', 'estudiantes', 'docentes', 'cursos', 'periodos', 'secciones', 'matriculas', 'evaluaciones', 'notas'].map((v) => [v, v]),
    }],
    columns: [
      ['Fecha', 'creado_en', 'datetime'], ['Usuario', (r) => r.usuario || 'sistema'], ['Acción', 'accion'],
      ['Entidad', (r) => `${r.entidad}${r.entidad_id ? ` #${r.entidad_id}` : ''}`],
      ['Detalle', (r) => (r.detalle ? JSON.stringify(r.detalle) : '—'), 'code'],
    ],
    label: (record) => `evento ${record.id}`,
  },
};

// Vistas especiales (no CRUD genérico) y su visibilidad por rol.
export const views = {
  dashboard: { title: 'Panel de control', icon: 'grid-1x2', roles: ['ADMIN', 'SECRETARIA', 'DOCENTE', 'ESTUDIANTE'] },
  notas: { title: 'Notas y actas', icon: 'clipboard-check', roles: ['ADMIN', 'SECRETARIA', 'DOCENTE'] },
  reportes: { title: 'Reportes', icon: 'bar-chart-line', roles: GESTION },
};

export const navigation = [
  ['dashboard', views.dashboard],
  ['facultades', modules.facultades], ['carreras', modules.carreras],
  ['estudiantes', modules.estudiantes], ['docentes', modules.docentes], ['cursos', modules.cursos],
  ['periodos', modules.periodos], ['secciones', modules.secciones], ['matriculas', modules.matriculas],
  ['notas', views.notas], ['reportes', views.reportes],
  ['usuarios', modules.usuarios], ['auditoria', modules.auditoria],
];
