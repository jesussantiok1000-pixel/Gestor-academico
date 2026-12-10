export function validate(form, fields) {
  const values = {};
  const errors = {};

  for (const field of fields) {
    const input = form.elements.namedItem(field.name);
    const value = input.value.trim();
    if (input.validity.badInput) {
      errors[field.name] = 'Ingresa un número válido.';
    } else if (!value) {
      errors[field.name] = field.options ? 'Selecciona una opción.' : 'Completa este campo.';
    } else if (field.digits && !/^\d{8}$/.test(value)) {
      errors[field.name] = 'Escribe exactamente ocho dígitos.';
    } else if (field.type === 'email' && (input.validity.typeMismatch || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value))) {
      errors[field.name] = 'Escribe un correo electrónico válido.';
    } else if (field.code && !/^[A-Z0-9]+(?:-[A-Z0-9]+)*$/i.test(value)) {
      errors[field.name] = 'Usa letras o números, con guiones entre grupos.';
    } else if (field.type === 'number') {
      if (input.validity.rangeUnderflow || input.validity.rangeOverflow || input.validity.stepMismatch) {
        errors[field.name] = field.step === 1
          ? `Ingresa un número entero entre ${field.min} y ${field.max}.`
          : `Ingresa un número entre ${field.min} y ${field.max} con hasta dos decimales.`;
      }
      values[field.name] = Number(value);
    } else if (field.options) {
      const id = Number(value);
      if (!Number.isSafeInteger(id) || id <= 0) errors[field.name] = 'Selecciona una opción válida.';
      values[field.name] = id;
    } else if ((field.min && value.length < field.min) || value.length > field.max) {
      errors[field.name] = field.min
        ? `Escribe entre ${field.min} y ${field.max} caracteres.`
        : `Escribe hasta ${field.max} caracteres.`;
    } else {
      values[field.name] = value;
    }
  }

  return { values, errors };
}
