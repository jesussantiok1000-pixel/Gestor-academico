// Cliente HTTP del servicio de reportes (Express). La comunicación es interna:
// Sails autoriza al usuario y Express responde solo a quien presenta REPORT_TOKEN.
const { AppError } = require('./errores');

async function request(path, { raw = false } = {}) {
  const base = `http://127.0.0.1:${process.env.REPORT_PORT || 3001}`;
  let response;
  try {
    response = await fetch(base + path, {
      headers: { Authorization: `Bearer ${process.env.REPORT_TOKEN}` },
      signal: AbortSignal.timeout(8000),
    });
    if (response.ok) {
      return raw
        ? { type: response.headers.get('content-type'), disposition: response.headers.get('content-disposition'), body: await response.text() }
        : await response.json();
    }
  } catch (error) {
    console.error('Error de comunicación con reportes:', error.cause?.code || error.name);
  }
  if (response?.status === 404 || response?.status === 400) {
    const detail = await response.json().catch(() => ({}));
    throw new AppError(response.status, detail.error?.codigo || 'NO_ENCONTRADO', detail.error?.mensaje || 'No se encontró la información solicitada.');
  }
  throw new AppError(503, 'REPORTES_NO_DISPONIBLES', 'El servicio de reportes no está disponible. Intenta de nuevo.');
}

module.exports = { request };
