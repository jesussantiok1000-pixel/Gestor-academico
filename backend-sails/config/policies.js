// Políticas de Sails: qué rol puede ejecutar cada acción. Se deniega por defecto ('*').
// Las reglas de propiedad (un docente solo sus secciones, un estudiante solo sus datos)
// se aplican además en los controladores mediante api/services/acceso.js.
module.exports.policies = {
  '*': 'autenticado',

  'auth/login': true,
  'auth/logout': true,

  'configuracion/institution': true,
  'configuracion/logo': true,
  'configuracion/saveInstitution': 'soloAdmin',

  'estudiantes/*': 'gestion',
  'docentes/*': 'gestion',
  'cursos/*': 'gestion',
  'facultades/*': 'gestion',
  'carreras/*': 'gestion',
  'planestudios/*': 'gestion',

  'periodos/*': 'soloAdmin',
  'periodos/list': 'autenticado',
  'periodos/get': 'autenticado',
  'periodos/options': 'autenticado',

  'secciones/*': 'academico',
  'secciones/create': 'gestion',
  'secciones/update': 'gestion',
  'secciones/remove': 'gestion',
  'secciones/reopenRecord': 'soloAdmin',

  'evaluaciones/*': 'academico',
  'notas/*': 'academico',

  'matriculas/*': 'gestion',
  'matriculas/remove': 'soloAdmin',

  'usuarios/*': 'soloAdmin',
  'auditoria/*': 'soloAdmin',

  'reportes/ranking': 'gestion',
};
