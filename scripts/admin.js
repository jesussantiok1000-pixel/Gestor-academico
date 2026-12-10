// Crea un administrador o restablece su contraseña (recuperación de acceso en el servidor).
//   ADMIN_USER=direccion ADMIN_PASSWORD='Clave-Segura-2026' npm run db:admin
// Si la cuenta existe: cambia la contraseña, la desbloquea, la activa y cierra sus sesiones.
// Si no existe: la crea con el rol ADMIN.
const mysql = require('mysql2/promise');
const { connectionOptions } = require('../database/client');
const { hashPassword } = require('../backend-sails/api/services/claves');

async function main() {
  const user = String(process.env.ADMIN_USER || '').trim().toLowerCase();
  const password = process.env.ADMIN_PASSWORD || '';
  if (!/^[a-z0-9._-]{3,40}$/.test(user)) throw new Error('Define ADMIN_USER (3 a 40 caracteres: letras, números, punto, guion).');
  if (password.length < 10 || password.length > 72 || !/[a-z]/i.test(password) || !/\d/.test(password)) {
    throw new Error('Define ADMIN_PASSWORD con 10 a 72 caracteres, letras y números.');
  }

  const connection = await mysql.createConnection(connectionOptions());
  try {
    const hash = await hashPassword(password);
    const [[account]] = await connection.query('SELECT id, rol_id FROM usuarios WHERE usuario = ?', [user]);
    if (!account) {
      const email = process.env.ADMIN_EMAIL || `${user}@aula.local`;
      await connection.query('CALL sp_registrar_usuario(NULL, ?, ?, ?, 1, NULL, NULL, 1, ?)', [user, 'Administrador del sistema', email, hash]);
      console.info(`Administrador «${user}» creado.`);
      return;
    }
    if (account.rol_id !== 1) throw new Error(`«${user}» existe pero no es administrador; usa otro nombre de usuario.`);
    await connection.query('CALL sp_cambiar_clave(NULL, ?, ?, NULL)', [account.id, hash]);
    await connection.query('UPDATE usuarios SET activo = 1 WHERE id = ?', [account.id]);
    console.info(`Contraseña de «${user}» restablecida; la cuenta quedó activa y sin sesiones abiertas.`);
  } finally {
    await connection.end();
  }
}

main().catch((error) => {
  console.error(error.sqlMessage || error.message);
  process.exitCode = 1;
});
