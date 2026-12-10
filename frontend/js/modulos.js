const person = [
  { name: 'dni', label: 'DNI', type: 'text', digits: true, min: 8, max: 8 },
  { name: 'nombres', label: 'Nombres', min: 2, max: 100 },
  { name: 'apellidos', label: 'Apellidos', min: 2, max: 100 },
  { name: 'correo', label: 'Correo electrónico', type: 'email', max: 150 },
];

const fullName = ({ nombres, apellidos }) => `${nombres} ${apellidos}`;
const personColumns = [['DNI', 'dni'], ['Nombre completo', fullName], ['Correo electrónico', 'correo']];

export const modules = {
  estudiantes: {
    title: 'Estudiantes', singular: 'estudiante', icon: 'people',
    description: 'Consulta y actualiza el registro de estudiantes.',
    search: 'DNI, nombres o apellidos', fields: person, columns: personColumns, label: fullName,
  },
  docentes: {
    title: 'Docentes', singular: 'docente', icon: 'person-video3',
    description: 'Administra el equipo docente y sus especialidades.',
    search: 'DNI, nombre o especialidad',
    fields: [...person, { name: 'especialidad', label: 'Especialidad', min: 2, max: 100 }],
    columns: [...personColumns, ['Especialidad', 'especialidad']], label: fullName,
  },
  cursos: {
    title: 'Cursos', singular: 'curso', icon: 'journals',
    description: 'Organiza los cursos y asigna sus docentes.',
    search: 'Código, curso o docente',
    fields: [
      { name: 'codigo', label: 'Código', min: 2, max: 16, code: true },
      { name: 'nombre', label: 'Nombre del curso', min: 2, max: 100 },
      { name: 'creditos', label: 'Créditos', type: 'number', min: 1, max: 12, step: 1 },
      { name: 'docente_id', label: 'Docente', options: 'docentes' },
    ],
    columns: [['Código', 'codigo'], ['Curso', 'nombre'], ['Créditos', 'creditos'], ['Docente', 'docente']],
    label: (record) => record.nombre,
  },
  notas: {
    title: 'Notas', singular: 'nota', icon: 'clipboard-check',
    description: 'Registra calificaciones y consulta promedios por estudiante.',
    search: 'Estudiante, curso o evaluación',
    fields: [
      { name: 'estudiante_id', label: 'Estudiante', options: 'estudiantes' },
      { name: 'curso_id', label: 'Curso', options: 'cursos' },
      { name: 'evaluacion', label: 'Evaluación', min: 2, max: 80 },
      { name: 'calificacion', label: 'Calificación (0–20)', type: 'number', min: 0, max: 20, step: 0.01 },
    ],
    columns: [['Estudiante', 'estudiante'], ['Curso', 'curso'], ['Evaluación', 'evaluacion'], ['Calificación', 'calificacion']],
    label: (record) => `${record.evaluacion} de ${record.estudiante}`,
  },
};
