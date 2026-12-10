// Arranque para hosting: aplica las migraciones pendientes y luego inicia Sails y Express.
const { spawnSync } = require('node:child_process');
const path = require('node:path');

const migrate = spawnSync(process.execPath, [path.join(__dirname, 'migrate.js')], { stdio: 'inherit' });
if (migrate.status !== 0) {
  console.error('Las migraciones fallaron; el servicio no arranca.');
  process.exit(migrate.status || 1);
}
require('./start.js');
