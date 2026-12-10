// Traduce errores de validación y de MySQL a respuestas JSON coherentes:
// { error: { codigo, mensaje, campos? } }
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

// Reglas de negocio lanzadas por los procedimientos con SIGNAL 'CODIGO|Mensaje'.
const ruleStatus = { NOTAS_INVALIDAS: 400, VINCULO_INVALIDO: 400, PRERREQUISITO_INVALIDO: 400 };

function fromDatabase(error, model) {
  switch (error.code) {
    case 'ER_SIGNAL_EXCEPTION': {
      const [code, ...rest] = String(error.sqlMessage).split('|');
      return new AppError(ruleStatus[code] || 409, code, rest.join('|') || 'La operación no cumple las reglas del sistema.');
    }
    case 'ER_DUP_ENTRY':
      return new AppError(409, 'DUPLICADO', model?.messages?.duplicate || 'Ya existe un registro con esos datos.');
    case 'ER_ROW_IS_REFERENCED_2':
      return new AppError(409, 'REGISTRO_EN_USO',
        'El registro tiene información asociada (secciones, matrículas, notas o cuentas). Actualiza esas relaciones primero.');
    case 'ER_NO_REFERENCED_ROW_2':
      return new AppError(409, 'REFERENCIA_INVALIDA', 'Una de las opciones seleccionadas ya no existe. Actualiza la página.');
    case 'ER_CHECK_CONSTRAINT_VIOLATED':
    case 'ER_INVALID_JSON_VALUE_FOR_CAST':
    case 'ER_TRUNCATED_WRONG_VALUE':
    case 'ER_DATA_TOO_LONG':
    case 'ER_WARN_DATA_OUT_OF_RANGE':
      return new AppError(400, 'DATOS_INVALIDOS', 'Los datos no cumplen las reglas de la base de datos.');
    default:
      return null;
  }
}

function sendError(res, error, model) {
  let failure = error instanceof AppError ? error : fromDatabase(error, model);
  if (!failure) {
    console.error('Error en API:', error.code || error.name, String(error.sqlMessage || error.message).split('\n')[0]);
    failure = new AppError(500, 'ERROR_INTERNO', 'No se pudo completar la operación.');
  }
  return res.status(failure.status).json({
    error: { codigo: failure.code, mensaje: failure.message, campos: failure.fields },
  });
}

module.exports = { AppError, parse, sendError };
