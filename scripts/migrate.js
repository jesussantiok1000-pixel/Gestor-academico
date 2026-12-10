const fs = require('node:fs/promises');
const path = require('node:path');
const { createHash } = require('node:crypto');
const { setTimeout: delay } = require('node:timers/promises');
const mysql = require('mysql2/promise');
const { connectionOptions } = require('../database/client');
const { hashPassword } = require('../backend-sails/api/services/claves');

const migrations = [
  { version: '001_initial_schema', files: ['gestion_academica.sql', 'procedimientos.sql'] },
  { version: '002_busqueda', files: ['002_busqueda.sql'] },
  { version: '003_enterprise', files: ['003_enterprise_esquema.sql', '003_enterprise_procedimientos.sql'] },
  { version: '004_facultades', files: ['004_facultades_esquema.sql', '004_facultades_procedimientos.sql'] },
  { version: '005_configuracion', files: ['005_configuracion.sql'] },
  { version: '006_bloqueo_progresivo', files: ['006_bloqueo_progresivo.sql'] },
];

// Crea la primera cuenta de administrador si se definen ADMIN_USER y ADMIN_PASSWORD
// y aún no existe ningún administrador. Nunca sobrescribe una cuenta existente.
async function ensureAdmin(connection) {
  const { ADMIN_USER: user, ADMIN_PASSWORD: password, ADMIN_EMAIL: email } = process.env;
  if (!user || !password) return;
  if (!/^[a-z0-9._-]{3,40}$/i.test(user) || password.length < 10) {
    throw new Error('ADMIN_USER (3 a 40 caracteres) y ADMIN_PASSWORD (mínimo 10) no son válidos.');
  }
  const [[existing]] = await connection.query('SELECT COUNT(*) AS total FROM usuarios WHERE rol_id = 1');
  if (existing.total > 0) return;
  await connection.query('CALL sp_registrar_usuario(NULL, ?, ?, ?, 1, NULL, NULL, 1, ?)', [
    user, 'Administrador del sistema', email || `${user.toLowerCase()}@aula.local`, await hashPassword(password),
  ]);
  console.info(`Administrador «${user}» creado.`);
}

function parseSql(sql) {
  let delimiter = ';';
  let buffer = '';
  const statements = [];

  for (const line of sql.split(/\r?\n/)) {
    const content = line.trim();
    if (!content || content.startsWith('--')) continue;
    if (content.startsWith('DELIMITER ')) {
      if (buffer) throw new Error('Delimitador fuera de una sentencia.');
      delimiter = content.slice('DELIMITER '.length);
      continue;
    }
    buffer += line + '\n';
    if (content.endsWith(delimiter)) {
      statements.push(buffer.trimEnd().slice(0, -delimiter.length));
      buffer = '';
    }
  }

  if (buffer) throw new Error('El SQL termina con una sentencia incompleta.');
  return statements;
}

const MIGRATIONS_TABLE = `CREATE TABLE IF NOT EXISTS schema_migrations (
  version VARCHAR(100) PRIMARY KEY,
  checksum CHAR(64) NOT NULL,
  applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB`;

// Lee los archivos de una migración y calcula su huella (independiente de CRLF/LF).
async function readMigration(migration) {
  const scripts = await Promise.all(migration.files.map(
    (file) => fs.readFile(path.join(__dirname, '../database', file), 'utf8'),
  ));
  const checksum = createHash('sha256').update(scripts.join('\n').replaceAll('\r\n', '\n')).digest('hex');
  return { scripts, checksum };
}

async function connect() {
  for (let attempt = 1; ; attempt += 1) {
    try {
      return await mysql.createConnection(connectionOptions());
    } catch (error) {
      const transient = ['ENOTFOUND', 'EAI_AGAIN', 'ECONNREFUSED', 'ETIMEDOUT', 'ECONNRESET'];
      if (attempt === 6 || !transient.includes(error.code)) throw error;
      await delay(2000);
    }
  }
}

async function migrate() {
  const connection = await connect();
  try {
    const [[{ acquired }]] = await connection.query(
      "SELECT GET_LOCK(CONCAT('aula:', MD5(DATABASE())), 30) AS acquired",
    );
    if (acquired !== 1) throw new Error('No se obtuvo el bloqueo de migración.');

    await connection.query(MIGRATIONS_TABLE);

    for (const migration of migrations) {
      const { scripts, checksum } = await readMigration(migration);
      const [[previous]] = await connection.execute(
        'SELECT checksum FROM schema_migrations WHERE version = ?', [migration.version],
      );
      if (previous) {
        if (previous.checksum !== checksum) throw new Error(`La migración ${migration.version} cambió.`);
        console.info(`${migration.version} ya aplicada`);
        continue;
      }
      for (const sql of scripts) {
        for (const statement of parseSql(sql)) await connection.query(statement);
      }
      await connection.execute('INSERT INTO schema_migrations (version, checksum) VALUES (?, ?)', [
        migration.version, checksum,
      ]);
      console.info(`${migration.version} aplicada`);
    }
    await ensureAdmin(connection);
  } finally {
    await connection.end();
  }
}

if (require.main === module) {
  migrate().catch((error) => {
    console.error(`Migración fallida: ${[error.code, error.sqlMessage || error.message].filter(Boolean).join(' · ')}`);
    process.exitCode = 1;
  });
}

module.exports = { MIGRATIONS_TABLE, migrations, parseSql, readMigration };
