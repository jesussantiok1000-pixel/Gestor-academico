const mysql = require('mysql2/promise');

function connectionOptions() {
  const url = process.env.DATABASE_URL && new URL(process.env.DATABASE_URL);
  if (url && url.protocol !== 'mysql:') throw new Error('DATABASE_URL debe comenzar con mysql://');

  const options = {
    host: url?.hostname || process.env.DB_HOST || '127.0.0.1',
    port: Number(url?.port || process.env.DB_PORT || 3306),
    database: url ? decodeURIComponent(url.pathname.slice(1)) : process.env.DB_NAME,
    user: url ? decodeURIComponent(url.username) : process.env.DB_USER,
    password: url ? decodeURIComponent(url.password) : process.env.DB_PASSWORD,
    charset: 'utf8mb4',
    decimalNumbers: true,
    dateStrings: ['DATE'],
    connectTimeout: 10000,
  };
  if (!options.database || !options.user) {
    throw new Error('Configura DATABASE_URL o los valores DB_NAME y DB_USER.');
  }
  if (process.env.DB_SSL === 'true') {
    options.ssl = { rejectUnauthorized: true, verifyIdentity: true };
    if (process.env.DB_SSL_CA) options.ssl.ca = process.env.DB_SSL_CA.replaceAll('\\n', '\n');
  } else if (['127.0.0.1', 'localhost', '::1'].includes(options.host) || process.env.DB_ALLOW_PUBLIC_KEY_RETRIEVAL === 'true') {
    options.allowPublicKeyRetrieval = true;
  }

  return options;
}

let pool;

async function call(procedure, args = []) {
  if (!/^sp_[a-z_]+$/.test(procedure)) throw new Error('Procedimiento desconocido.');
  pool ??= mysql.createPool({
    ...connectionOptions(),
    connectionLimit: 6,
    maxIdle: 1,
    idleTimeout: 15000,
    enableKeepAlive: false,
    queueLimit: 20,
  });
  const placeholders = args.map(() => '?').join(', ');
  const [results] = await pool.execute(`CALL ${procedure}(${placeholders})`, args);
  // Un CALL devuelve sus conjuntos de resultados seguidos de una cabecera final;
  // los procedimientos que solo escriben devuelven únicamente la cabecera.
  return Array.isArray(results) ? results.slice(0, -1) : [];
}

async function close() {
  if (pool) await pool.end();
  pool = undefined;
}

module.exports = { call, close, connectionOptions };
