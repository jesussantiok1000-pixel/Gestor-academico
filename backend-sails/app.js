const path = require('node:path');
const { Sails } = require('sails');
const db = require('../database/client');

function lift() {
  const production = process.env.NODE_ENV === 'production';
  const { REPORT_TOKEN: token } = process.env;
  if (!token || token.length < 24) throw new Error('REPORT_TOKEN debe tener al menos 24 caracteres.');

  const app = new Sails();
  return new Promise((resolve, reject) => app.lift({
    appPath: __dirname,
    port: Number(process.env.PORT || 3000),
    explicitHost: process.env.HOST || (production ? '0.0.0.0' : '127.0.0.1'),
    paths: { public: path.resolve(__dirname, '../frontend') },
    log: { level: 'warn' },
    hooks: {
      grunt: false, orm: false, pubsub: false, sockets: false,
      session: false, views: false, blueprints: false, controllers: false,
      services: false, security: false, i18n: false,
    },
    globals: { sails: false, models: false, services: false, _: false, async: false },
  }, (error) => (error ? reject(error) : resolve(app))));
}

if (require.main === module) {
  lift().then((app) => {
    console.info(`API Sails en ${app.config.explicitHost}:${app.config.port}`);
    for (const signal of ['SIGTERM', 'SIGINT']) {
      process.once(signal, () => app.lower(() => db.close().catch(console.error)));
    }
  }).catch((error) => {
    console.error(error);
    process.exitCode = 1;
  });
}

module.exports = { lift };
