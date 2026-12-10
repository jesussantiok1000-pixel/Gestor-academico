// Autenticación: inicio y cierre de sesión, perfil actual y cambio de contraseña.
const db = require('../../../database/client');
const { cambioClave, login } = require('../models/recursos');
const { AppError, parse } = require('../services/errores');
const { DUMMY_HASH, hashPassword, verifyPassword } = require('../services/claves');
const sessions = require('../services/sesiones');
const { handle } = require('../../lib/controlador-crud');

const invalid = () => new AppError(401, 'CREDENCIALES_INVALIDAS', 'Usuario o contraseña incorrectos.');

module.exports = {
  login: handle(null, async (req, res) => {
    const { usuario, clave } = parse(login, req.body);
    if (!sessions.allowLogin(req)) {
      throw new AppError(429, 'DEMASIADOS_INTENTOS', 'Demasiados intentos desde este equipo. Espera 15 minutos.');
    }
    if (sessions.pairBlocked(req, usuario)) {
      throw new AppError(429, 'DEMASIADOS_INTENTOS', 'Demasiados intentos con esta cuenta desde este equipo. Espera 15 minutos.');
    }
    const [[account]] = await db.call('sp_usuario_para_login', [usuario]);
    // Siempre se verifica un hash, exista o no la cuenta, para no revelar usuarios por el tiempo de respuesta.
    const valid = await verifyPassword(clave, account?.clave_hash || DUMMY_HASH);
    if (!account || !account.activo) {
      sessions.loginFailed(req);
      sessions.pairFailed(req, usuario);
      throw invalid();
    }
    if (account.bloqueado) {
      sessions.loginFailed(req);
      throw new AppError(423, 'CUENTA_BLOQUEADA', 'La cuenta está bloqueada por intentos fallidos. Intenta de nuevo en 15 minutos.');
    }
    await db.call('sp_registrar_intento', [account.id, valid ? 1 : 0, sessions.clientIp(req)]);
    if (!valid) {
      sessions.loginFailed(req);
      sessions.pairFailed(req, usuario);
      throw invalid();
    }
    sessions.pairCleared(req, usuario);

    await sessions.start(req, res, account.id);
    const [[profile]] = await db.call('sp_consultar_usuario', [account.id]);
    res.json({ datos: { id: profile.id, usuario: profile.usuario, nombre: profile.nombre, rol: profile.rol, rol_nombre: profile.rol_nombre } });
  }),

  logout: handle(null, async (req, res) => {
    await sessions.end(req, res);
    res.status(204).end();
  }),

  profile: handle(null, async (req, res) => {
    const { sesion, ...user } = req.usuario;
    res.json({ datos: user });
  }),

  changePassword: handle(null, async (req, res) => {
    const { actual, nueva } = parse(cambioClave, req.body);
    const [[account]] = await db.call('sp_clave_usuario', [req.usuario.id]);
    if (!account || !(await verifyPassword(actual, account.clave_hash))) {
      throw new AppError(400, 'VALIDACION', 'Revisa los datos del formulario.', { actual: 'La contraseña actual no es correcta.' });
    }
    if (actual === nueva) {
      throw new AppError(400, 'VALIDACION', 'Revisa los datos del formulario.', { nueva: 'La nueva contraseña debe ser distinta de la actual.' });
    }
    await db.call('sp_cambiar_clave', [req.usuario.id, req.usuario.id, await hashPassword(nueva), req.usuario.sesion]);
    res.status(204).end();
  }),
};
