const { randomBytes } = require('node:crypto');
const { fork } = require('node:child_process');
const path = require('node:path');

const env = { ...process.env, REPORT_TOKEN: process.env.REPORT_TOKEN || randomBytes(32).toString('hex') };
const workers = [];
let stopping = false;

function stop(code) {
  if (stopping) return;
  stopping = true;
  process.exitCode = code;
  for (const worker of workers) {
    if (worker.exitCode === null && worker.signalCode === null) worker.kill('SIGTERM');
  }
  const timeout = setTimeout(() => {
    for (const worker of workers) {
      if (worker.exitCode === null && worker.signalCode === null) worker.kill('SIGKILL');
    }
  }, 10000);
  timeout.unref();
}

for (const entry of ['backend-express/server.js', 'backend-sails/app.js']) {
  const worker = fork(path.join(__dirname, '..', entry), { env, stdio: ['inherit', 'inherit', 'inherit', 'ipc'] });
  workers.push(worker);
  worker.on('error', (error) => {
    console.error(error.message);
    stop(1);
  });
  worker.on('exit', (code, signal) => {
    if (!stopping) {
      console.error(`${entry} se detuvo (${code ?? signal}).`);
      stop(1);
    }
  });
}

process.once('SIGINT', () => stop(0));
process.once('SIGTERM', () => stop(0));
