// Cliente de la API: envía y recibe JSON. Si la sesión venció, vuelve al inicio de sesión.
export async function api(path, { method = 'GET', data, signal, redirect = true } = {}) {
  let response;
  try {
    response = await fetch(`/api${path}`, {
      method, signal,
      credentials: 'same-origin',
      headers: data === undefined ? { Accept: 'application/json' } : { Accept: 'application/json', 'Content-Type': 'application/json' },
      body: data === undefined ? undefined : JSON.stringify(data),
    });
  } catch (error) {
    if (signal?.aborted) throw error;
    throw new Error('No se pudo conectar. Comprueba tu conexión e intenta de nuevo.');
  }

  if (response.status === 401 && redirect) {
    location.replace(`/login.html`);
    return new Promise(() => {});
  }
  if (response.status === 204) return null;
  const result = await response.json().catch(() => ({}));
  if (!response.ok) {
    const error = new Error(result.error?.mensaje || 'No se pudo completar la operación.');
    error.fields = result.error?.campos;
    error.code = result.error?.codigo;
    error.status = response.status;
    throw error;
  }

  return result;
}
