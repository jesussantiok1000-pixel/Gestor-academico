export async function api(path, { method = 'GET', data, signal } = {}) {
  let response;
  try {
    response = await fetch(`/api${path}`, {
      method, signal,
      headers: data === undefined ? {} : { 'Content-Type': 'application/json' },
      body: data === undefined ? undefined : JSON.stringify(data),
    });
  } catch (error) {
    if (signal?.aborted) throw error;
    throw new Error('No se pudo conectar. Comprueba tu conexión e intenta de nuevo.');
  }

  if (response.status === 204) return null;
  const result = await response.json().catch(() => ({}));
  if (!response.ok) {
    const error = new Error(result.error?.mensaje || 'No se pudo completar la operación.');
    error.fields = result.error?.campos;
    throw error;
  }

  return result;
}
