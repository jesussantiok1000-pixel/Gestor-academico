// Rutas de la API REST de Aula Enterprise. Todas responden JSON (salvo los documentos
// imprimibles del acta y la boleta). Los permisos de cada acción están en config/policies.js.
const db = require('../../database/client');
const reports = require('../api/services/reportes');

const routes = {
  // Salud del sistema (públicas): la primera la usa el hosting para saber si la app arrancó.
  'GET /salud': async (_req, res) => {
    try {
      await reports.request('/reportes/salud');
      res.json({ estado: 'ok' });
    } catch {
      res.status(503).json({ estado: 'pendiente' });
    }
  },
  'GET /api/salud': async (_req, res) => {
    try {
      await db.call('sp_periodo_vigente', [0]);
      res.json({ estado: 'ok', baseDatos: 'conectada' });
    } catch {
      res.status(503).json({ estado: 'pendiente', baseDatos: 'no disponible' });
    }
  },

  // Autenticación
  'POST /api/auth/login': { action: 'auth/login' },
  'POST /api/auth/logout': { action: 'auth/logout' },
  'GET /api/auth/sesion': { action: 'auth/profile' },
  'PUT /api/auth/clave': { action: 'auth/changePassword' },

  // Preferencias personales e identidad institucional
  'GET /api/configuracion/perfil': { action: 'configuracion/profile' },
  'GET /api/configuracion/preferencias': { action: 'configuracion/preferences' },
  'PUT /api/configuracion/preferencias': { action: 'configuracion/savePreferences' },
  'GET /api/institucion': { action: 'configuracion/institution' },
  'GET /api/institucion/logo': { action: 'configuracion/logo' },
  'PUT /api/institucion': { action: 'configuracion/saveInstitution' },

  // Panel y reportes
  'GET /api/dashboard': { action: 'reportes/dashboard' },
  'GET /api/reportes/ranking': { action: 'reportes/ranking' },
  'GET /api/estudiantes/:id/boleta': { action: 'reportes/report' },
  'GET /api/estudiantes/:id/historial': { action: 'reportes/history' },

  // Secciones: registro de notas, evaluaciones y actas
  'GET /api/secciones/:id/registro': { action: 'secciones/sheet' },
  'PUT /api/secciones/:id/notas': { action: 'secciones/saveGrades' },
  'POST /api/secciones/:id/evaluaciones': { action: 'secciones/addEvaluation' },
  'POST /api/secciones/:id/cerrar-acta': { action: 'secciones/closeRecord' },
  'POST /api/secciones/:id/reabrir-acta': { action: 'secciones/reopenRecord' },
  'GET /api/secciones/:id/acta': { action: 'secciones/record' },
  'PUT /api/evaluaciones/:id': { action: 'evaluaciones/update' },
  'DELETE /api/evaluaciones/:id': { action: 'evaluaciones/remove' },

  // Matrículas: se registran, se consultan y se retiran (no se editan)
  'GET /api/matriculas': { action: 'matriculas/list' },
  'GET /api/matriculas/:id': { action: 'matriculas/get' },
  'POST /api/matriculas': { action: 'matriculas/create' },
  'POST /api/matriculas/:id/retiro': { action: 'matriculas/withdraw' },
  'DELETE /api/matriculas/:id': { action: 'matriculas/remove' },

  // Cuentas y auditoría
  'PUT /api/usuarios/:id/clave': { action: 'usuarios/resetPassword' },
  'GET /api/auditoria': { action: 'auditoria/list' },
};

// CRUD completo: GET lista, GET por id, POST, PUT y DELETE.
for (const name of ['facultades', 'carreras', 'plan-estudios', 'estudiantes', 'docentes', 'cursos', 'periodos', 'secciones', 'notas', 'usuarios']) {
  const controller = name === 'plan-estudios' ? 'planestudios' : name;
  routes[`GET /api/${name}`] = { action: `${controller}/list` };
  routes[`GET /api/${name}/:id`] = { action: `${controller}/get` };
  routes[`POST /api/${name}`] = { action: `${controller}/create` };
  routes[`PUT /api/${name}/:id`] = { action: `${controller}/update` };
  routes[`DELETE /api/${name}/:id`] = { action: `${controller}/remove` };
}

// Listas cortas para los selectores de los formularios.
for (const name of ['facultades', 'carreras', 'estudiantes', 'docentes', 'cursos', 'periodos', 'secciones']) {
  routes[`GET /api/opciones/${name}`] = { action: `${name}/options` };
}

module.exports.routes = routes;
