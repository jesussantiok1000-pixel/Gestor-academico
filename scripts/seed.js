// Carga los datos ficticios de database/datos_demo.sql (idempotente).
const fs = require('node:fs/promises');
const path = require('node:path');
const mysql = require('mysql2/promise');
const { connectionOptions } = require('../database/client');
const { parseSql } = require('./migrate');
const { buildUniversitySeed } = require('./datos-universidad');

async function seed() {
  if (process.env.NODE_ENV === 'production' && process.env.ALLOW_DEMO_SEED !== 'true') {
    throw new Error('Define ALLOW_DEMO_SEED=true si deseas cargar datos ficticios en producción.');
  }
  const sql = await fs.readFile(path.join(__dirname, '../database/datos_demo.sql'), 'utf8');
  const connection = await mysql.createConnection(connectionOptions());
  try {
    await connection.beginTransaction();
    for (const statement of parseSql(`${sql}\n${buildUniversitySeed()}`)) await connection.query(statement);
    await connection.commit();
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    await connection.end();
  }
  console.info('Datos ficticios disponibles. Usuarios de prueba: admin / Admin#2026, secretaria / Secretaria#2026,');
  console.info('docentes y estudiantes con su DNI y las claves Docente#2026 y Alumno#2026.');
  console.info('El conjunto universitario incluye facultades, carreras, planes, secciones, matrículas y notas.');
}

seed().catch((error) => {
  console.error(`Carga fallida: ${[error.code, error.sqlMessage || error.message].filter(Boolean).join(' · ')}`);
  process.exitCode = 1;
});
