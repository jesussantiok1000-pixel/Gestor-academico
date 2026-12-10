// Validación de formularios en el navegador. Es la primera barrera: el backend (Zod en
// Sails) y la base de datos (restricciones y procedimientos) vuelven a validar todo.
export const reglas = {
  dni: /^\d{8}$/,
  correo: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
  codigo: /^[A-Z0-9]+(?:-[A-Z0-9]+)*$/i,
  usuario: /^[a-z0-9._-]{3,40}$/i,
  hora: /^([01]\d|2[0-3]):[0-5]\d$/,
  fecha: /^\d{4}-\d{2}-\d{2}$/,
};

export function claveSegura(value) {
  if (value.length < 10 || value.length > 72) return 'Usa entre 10 y 72 caracteres.';
  if (!/[A-Za-zÁÉÍÓÚÑáéíóúñ]/.test(value) || !/\d/.test(value)) return 'Incluye al menos una letra y un número.';
  return '';
}

export function notaValida(value) {
  const text = String(value).trim().replace(',', '.');
  const number = Number(text);
  return /^\d{1,2}(\.\d{1,2})?$/.test(text) && number >= 0 && number <= 20;
}

function checkField(field, input) {
  if (field.type === 'checkbox') return { value: input.checked };
  const raw = field.type === 'password' ? input.value : input.value.trim();
  if (input.validity.badInput) return { error: 'Ingresa un valor válido.' };
  if (!raw) {
    if (field.optional) return { value: null };
    return { error: field.options || field.choices ? 'Selecciona una opción.' : 'Completa este campo.' };
  }
  if (field.options || (field.choices && field.numeric)) {
    const id = Number(raw);
    return Number.isSafeInteger(id) && id > 0 ? { value: id } : { error: 'Selecciona una opción válida.' };
  }
  if (field.choices) return { value: raw };
  if (field.type === 'number') {
    const number = Number(raw);
    const decimals = field.step === 1 ? 0 : 2;
    const tooPrecise = Math.abs(number * 10 ** decimals - Math.round(number * 10 ** decimals)) > 1e-8;
    if (!Number.isFinite(number) || number < field.min || number > field.max || tooPrecise) {
      return { error: decimals ? `Ingresa un número entre ${field.min} y ${field.max} con hasta dos decimales.` : `Ingresa un número entero entre ${field.min} y ${field.max}.` };
    }
    return { value: number };
  }
  if (field.type === 'password') {
    const error = field.policy ? claveSegura(raw) : '';
    return error ? { error } : { value: raw };
  }
  if (field.type === 'date' && !reglas.fecha.test(raw)) return { error: 'Ingresa una fecha válida.' };
  if (field.type === 'time' && !reglas.hora.test(raw)) return { error: 'Ingresa una hora válida.' };
  if (field.type === 'email' && (input.validity.typeMismatch || !reglas.correo.test(raw))) return { error: 'Escribe un correo electrónico válido.' };
  if (field.pattern && !reglas[field.pattern].test(raw)) return { error: field.patternMessage };
  if ((field.min && raw.length < field.min) || (field.max && raw.length > field.max)) {
    return { error: field.min === field.max ? `Escribe exactamente ${field.min} caracteres.` : `Escribe entre ${field.min || 1} y ${field.max} caracteres.` };
  }
  return { value: field.upper ? raw.toUpperCase() : raw };
}

export function validate(form, fields, rules = []) {
  const values = {};
  const errors = {};
  for (const field of fields) {
    const input = form.elements.namedItem(field.name);
    if (!input) continue;
    const { value, error } = checkField(field, input);
    if (error) errors[field.name] = error;
    else values[field.name] = value;
  }
  // Reglas entre campos (fecha de fin posterior al inicio, etc.).
  for (const rule of rules) {
    const failure = rule(values);
    if (failure && !errors[failure[0]]) errors[failure[0]] = failure[1];
  }
  return { values, errors };
}
