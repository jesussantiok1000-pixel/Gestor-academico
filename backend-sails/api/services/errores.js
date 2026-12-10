const { fieldMessages } = require('../models/recursos');

class AppError extends Error {
  constructor(status, code, message, fields) {
    super(message);
    Object.assign(this, { status, code, fields });
  }
}

function parse(schema, input, key) {
  const result = schema.safeParse(input);
  if (result.success) return result.data;

  const fields = {};
  for (const issue of result.error.issues) {
    const field = key || issue.path[0] || 'formulario';
    fields[field] = Object.hasOwn(fieldMessages, field) ? fieldMessages[field] : 'Revisa los datos enviados.';
  }
  throw new AppError(400, 'VALIDACION', 'Revisa los datos del formulario.', fields);
}

function sendError(res, error, model) {
  let failure = error;
  if (error.code === 'ER_DUP_ENTRY') {
    failure = new AppError(409, 'DUPLICADO', model?.messages?.duplicate || 'Ya existe un registro con ese DNI o correo.');
  } else if (error.code === 'ER_ROW_IS_REFERENCED_2') {
    failure = new AppError(409, 'REGISTRO_EN_USO', 'El registro está asociado a cursos o notas. Actualiza esas relaciones primero.');
  } else if (error.code === 'ER_NO_REFERENCED_ROW_2') {
    failure = new AppError(409, 'REFERENCIA_INVALIDA', 'Una de las opciones seleccionadas ya no existe. Actualiza la página.');
  }
  if (!(failure instanceof AppError)) {
    console.error('Error en API:', error.code || error.name, error.message?.split('\n')[0]);
    failure = new AppError(500, 'ERROR_INTERNO', 'No se pudo completar la operación.');
  }

  return res.status(failure.status).json({
    error: { codigo: failure.code, mensaje: failure.message, campos: failure.fields },
  });
}

module.exports = { AppError, parse, sendError };
