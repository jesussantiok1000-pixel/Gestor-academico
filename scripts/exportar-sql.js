// Genera los archivos SQL de instalación para importar desde phpMyAdmin (o la consola mysql)
// en un hosting donde no se puede ejecutar `npm run db:migrate`:
//
//   database/dist/aula_instalacion.sql  Esquema, vistas y procedimientos (migraciones 001-004)
//                                       y su registro en schema_migrations.
//   database/dist/aula_datos_demo.sql   Datos ficticios con cuentas de prueba (opcional).
//   database/dist/aula_admin.sql        Solo si se definen ADMIN_USER y ADMIN_PASSWORD:
//                                       crea el primer administrador (no se versiona).
//
//   npm run db:bundle            Regenera los archivos.
//   npm run db:bundle -- --check Falla si los archivos versionados están desactualizados.
//
// Los archivos no incluyen CREATE DATABASE ni USE: se importan sobre la base que el hosting
// ya creó (en phpMyAdmin, selecciona la base y usa «Importar»). Requieren MySQL 8.0 o superior.
const fs = require('node:fs/promises');
const path = require('node:path');
const { MIGRATIONS_TABLE, migrations, readMigration } = require('./migrate');
const { buildUniversitySeed } = require('./datos-universidad');

const root = path.join(__dirname, '..');
const dist = path.join(root, 'database', 'dist');
const normalize = (text) => text.replaceAll('\r\n', '\n').trimEnd();
const quote = (value) => `'${String(value).replaceAll('\\', '\\\\').replaceAll("'", "''")}'`;

async function buildInstall() {
  const parts = [
    '-- Aula Enterprise · instalación completa de la base de datos (MySQL 8.0+).',
    '-- Generado por scripts/exportar-sql.js a partir de database/*.sql. No editar a mano.',
    '-- Importa este archivo sobre una base vacía (phpMyAdmin → Importar, o mysql < archivo).',
    '-- Luego, opcionalmente, aula_datos_demo.sql para cargar datos de demostración.',
    '',
    'SET NAMES utf8mb4;',
    '',
    `${MIGRATIONS_TABLE};`,
  ];
  for (const migration of migrations) {
    const { scripts, checksum } = await readMigration(migration);
    migration.files.forEach((file, index) => {
      parts.push('', `-- ${'='.repeat(76)}`, `-- ${migration.version} · ${file}`, `-- ${'='.repeat(76)}`, '', normalize(scripts[index]));
    });
    parts.push('', `INSERT INTO schema_migrations (version, checksum) VALUES (${quote(migration.version)}, ${quote(checksum)});`);
  }
  return `${parts.join('\n')}\n`;
}

async function buildDemo() {
  const sql = await fs.readFile(path.join(root, 'database', 'datos_demo.sql'), 'utf8');
  return [
    '-- Aula Enterprise · datos de demostración. Importar después de aula_instalacion.sql.',
    '-- Generado por scripts/exportar-sql.js. No editar a mano.',
    '',
    'SET NAMES utf8mb4;',
    'START TRANSACTION;',
    '',
    normalize(sql),
    normalize(buildUniversitySeed()).trimStart(),
    '',
    'COMMIT;',
    '',
  ].join('\n');
}

async function buildAdmin() {
  const { ADMIN_USER: user, ADMIN_PASSWORD: password, ADMIN_EMAIL: email } = process.env;
  if (!user || !password) return null;
  if (!/^[a-z0-9._-]{3,40}$/i.test(user) || password.length < 10 || !/[a-z]/i.test(password) || !/\d/.test(password)) {
    throw new Error('ADMIN_USER (3 a 40 caracteres) y ADMIN_PASSWORD (10+ caracteres con letras y números) no son válidos.');
  }
  const { hashPassword } = require('../backend-sails/api/services/claves');
  return [
    '-- Aula Enterprise · primer administrador. Contiene un hash de contraseña: no lo compartas ni lo versiones.',
    'SET NAMES utf8mb4;',
    `CALL sp_registrar_usuario(NULL, ${quote(user.toLowerCase())}, 'Administrador del sistema', ${quote(email || `${user.toLowerCase()}@aula.local`)}, 1, NULL, NULL, 1, ${quote(await hashPassword(password))});`,
    '',
  ].join('\n');
}

async function main() {
  const check = process.argv.includes('--check');
  const files = { 'aula_instalacion.sql': await buildInstall(), 'aula_datos_demo.sql': await buildDemo() };
  if (check) {
    const stale = [];
    for (const [name, content] of Object.entries(files)) {
      const current = await fs.readFile(path.join(dist, name), 'utf8').catch(() => '');
      if (normalize(current) !== normalize(content)) stale.push(name);
    }
    if (stale.length) throw new Error(`Desactualizado: ${stale.join(', ')}. Ejecuta npm run db:bundle.`);
    console.info('Los archivos SQL de instalación están al día.');
    return;
  }
  const admin = await buildAdmin();
  if (admin) files['aula_admin.sql'] = admin;
  await fs.mkdir(dist, { recursive: true });
  for (const [name, content] of Object.entries(files)) {
    await fs.writeFile(path.join(dist, name), content, 'utf8');
    console.info(`database/dist/${name} (${(Buffer.byteLength(content) / 1024).toFixed(0)} KB)`);
  }
}

if (require.main === module) {
  main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
  });
}

module.exports = { buildDemo, buildInstall };
