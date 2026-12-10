const { AppError } = require('./errores');

async function request(path) {
  const base = `http://127.0.0.1:${process.env.REPORT_PORT || 3001}`;
  let response;
  try {
    response = await fetch(base + path, {
      headers: { Authorization: `Bearer ${process.env.REPORT_TOKEN}` },
      signal: AbortSignal.timeout(5000),
    });
    if (response.ok) return await response.json();
  } catch (error) {
    console.error('Error de comunicación con reportes:', error.cause?.code || error.name);
  }
  if (response?.status === 404) {
    throw new AppError(404, 'NO_ENCONTRADO', 'No se encontró el estudiante.');
  }
  throw new AppError(503, 'REPORTES_NO_DISPONIBLES', 'El servicio de reportes no está disponible. Intenta de nuevo.');
}

module.exports = { request };
