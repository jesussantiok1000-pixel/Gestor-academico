// Reglas de acceso por propiedad: además del rol (políticas), un docente solo ve y
// modifica sus secciones y un estudiante solo consulta su propia información.
const db = require('../../../database/client');
const { AppError } = require('./errores');
const { requireRecord } = require('./registros');

const isGestion = (user) => user.rol === 'ADMIN' || user.rol === 'SECRETARIA';
const denied = (message) => new AppError(403, 'ACCESO_DENEGADO', message);

async function seccionVisible(user, id) {
  const [[seccion]] = await db.call('sp_consultar_seccion', [id]);
  requireRecord(seccion, 'No se encontró la sección.');
  if (isGestion(user) || (user.rol === 'DOCENTE' && seccion.docente_id === user.docente_id)) return seccion;
  throw denied('Solo puedes consultar las secciones que dictas.');
}

async function seccionEditable(user, id) {
  const seccion = await seccionVisible(user, id);
  if (user.rol === 'ADMIN' || (user.rol === 'DOCENTE' && seccion.docente_id === user.docente_id)) return seccion;
  throw denied('Solo el docente de la sección o un administrador pueden modificar sus notas.');
}

function estudiantePermitido(user, estudianteId) {
  if (isGestion(user) || (user.rol === 'ESTUDIANTE' && user.estudiante_id === estudianteId)) return;
  throw denied('Solo puedes consultar tu propia información académica.');
}

module.exports = { estudiantePermitido, isGestion, seccionEditable, seccionVisible };
