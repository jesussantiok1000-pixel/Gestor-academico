// Fábrica compartida por las políticas: responde 401 sin sesión y 403 sin el rol requerido.
module.exports = (...roles) => function policy(req, res, proceed) {
  if (!req.usuario) {
    return res.status(401).json({ error: { codigo: 'NO_AUTENTICADO', mensaje: 'Inicia sesión para continuar.' } });
  }
  if (roles.length && !roles.includes(req.usuario.rol)) {
    return res.status(403).json({ error: { codigo: 'ACCESO_DENEGADO', mensaje: 'Tu rol no tiene permiso para esta operación.' } });
  }
  return proceed();
};
