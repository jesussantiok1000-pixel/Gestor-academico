// PM2 · despliegue en un VPS (Ubuntu/Debian) detrás de Nginx.
//   npm ci --omit=dev && npm run db:migrate
//   pm2 start ecosystem.config.js && pm2 save && pm2 startup
// scripts/start.js levanta Sails (API + interfaz, PORT) y Express (reportes, REPORT_PORT,
// solo en 127.0.0.1) y comparte entre ambos un REPORT_TOKEN aleatorio si no se define.
module.exports = {
  apps: [
    {
      name: 'aula-enterprise',
      script: 'scripts/start.js',
      node_args: '--env-file-if-exists=.env',
      cwd: __dirname,
      instances: 1, // Las sesiones viven en MySQL, pero el limitador de acceso es en memoria: una sola instancia.
      exec_mode: 'fork',
      max_memory_restart: '400M',
      kill_timeout: 12000,
      env: {
        NODE_ENV: 'production',
        HOST: '127.0.0.1',
        PORT: 3000,
        REPORT_PORT: 3001,
      },
      out_file: 'logs/aula.out.log',
      error_file: 'logs/aula.err.log',
      time: true,
    },
  ],
};
