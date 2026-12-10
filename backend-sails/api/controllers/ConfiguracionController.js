const { z } = require('zod');
const path = require('node:path');
const db = require('../../../database/client');
const { handle } = require('../../lib/controlador-crud');
const { AppError, parse } = require('../services/errores');

const MAX_LOGO = 512 * 1024;
const preferences = z.strictObject({
  tema: z.enum(['oscuro', 'claro', 'sistema']),
  densidad: z.enum(['comoda', 'compacta']),
});
const institution = z.strictObject({
  nombre: z.string().trim().min(2).max(120),
  logo: z.string().max(Math.ceil(MAX_LOGO / 3) * 4).nullish(),
});
const pngSignature = Buffer.from('89504e470d0a1a0a0000000d49484452', 'hex');
const pngEnd = Buffer.from('0000000049454e44ae426082', 'hex');

function readLogo(value) {
  if (value == null) return null;
  const image = Buffer.from(value, 'base64');
  if (
    image.length < 57 || image.length > MAX_LOGO || image.toString('base64') !== value ||
    !image.subarray(0, 16).equals(pngSignature) || !image.subarray(-12).equals(pngEnd) ||
    !image.readUInt32BE(16) || !image.readUInt32BE(20) ||
    image.readUInt32BE(16) > 4096 || image.readUInt32BE(20) > 4096
  ) {
    throw new AppError(400, 'LOGO_INVALIDO', 'Selecciona una imagen PNG de hasta 512 KB y 4096 × 4096 píxeles.');
  }
  return image;
}

module.exports = {
  profile: handle(null, async (req, res) => {
    const { nombre, correo, usuario, rol, rol_nombre, docente_id, estudiante_id } = req.usuario;
    let ficha = null;
    if (rol === 'DOCENTE' && docente_id) {
      const [[docente]] = await db.call('sp_consultar_docente', [docente_id]);
      if (docente) ficha = { nombres: docente.nombres, apellidos: docente.apellidos, especialidad: docente.especialidad };
    } else if (rol === 'ESTUDIANTE' && estudiante_id) {
      const [[estudiante]] = await db.call('sp_consultar_estudiante', [estudiante_id]);
      if (estudiante) ficha = { nombres: estudiante.nombres, apellidos: estudiante.apellidos, carrera: estudiante.carrera, facultad: estudiante.facultad };
    }
    res.json({ datos: { nombre, correo, usuario, rol, rol_nombre, ficha } });
  }),

  preferences: handle(null, async (req, res) => {
    const [[datos]] = await db.call('sp_consultar_preferencias', [req.usuario.id]);
    res.json({ datos });
  }),

  savePreferences: handle(null, async (req, res) => {
    const datos = parse(preferences, req.body);
    await db.call('sp_guardar_preferencias', [req.usuario.id, datos.tema, datos.densidad]);
    res.json({ datos });
  }),

  institution: handle(null, async (_req, res) => {
    const [[datos]] = await db.call('sp_consultar_institucion');
    res.json({ datos });
  }),

  logo: handle(null, async (_req, res) => {
    const [[{ logo }]] = await db.call('sp_consultar_logo_institucional');
    if (logo) return res.type('png').send(logo);
    return res.sendFile(path.resolve(__dirname, '../../../frontend/media/logo-erp.webp'));
  }),

  saveInstitution: handle(null, async (req, res) => {
    const { nombre, logo } = parse(institution, req.body);
    const [[datos]] = await db.call('sp_guardar_institucion', [req.usuario.id, nombre, logo === undefined ? 0 : 1, readLogo(logo)]);
    res.json({ datos });
  }),
};
