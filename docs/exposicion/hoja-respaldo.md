# Hoja de respaldo · Aula Enterprise

**URLs**
- Pública: `https://<tu-app>.up.railway.app` *(complétala tras desplegar)*
- Local: `http://127.0.0.1:3000`
- phpMyAdmin: `http://127.0.0.1:8081`

| Rol | Usuario | Contraseña |
| --- | --- | --- |
| Administrador | `admin` | `Admin#2026` |
| Secretaría | `secretaria` | `Secretaria#2026` |
| Docente | `91234001` (Lucía Mendoza, PRO-101) | `Docente#2026` |
| Estudiante | `92345001` (Ana Rivera) · `92345025` (Nadia Quispe, ingresante) | `Alumno#2026` |

**Casos de matrícula (como secretaría, periodo 2026-II)**

| Estudiante | Sección | Resultado |
| --- | --- | --- |
| 92345025 | Servicios web A | Prerrequisito pendiente |
| 92345025 | Programación web B | Sin vacantes |
| 92345001 | Redes y seguridad B | Cruce de horario |
| 92345001 | Programación web B | Ya matriculado |

**Comandos**

```powershell
npm start                   # arrancar (Sails 3000 + Express 3001)
npm run db:seed             # restaurar los datos de demostración
npm test                    # 10 pruebas unitarias
npm run test:integracion    # 14 bloques de extremo a extremo
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-phpmyadmin.ps1
```

**SQL para phpMyAdmin**

```sql
SHOW PROCEDURE STATUS WHERE Db = DATABASE();        -- 94 procedimientos
SELECT * FROM vw_secciones_detalle;                 -- horario, matriculados, vacantes
CALL sp_boleta_estudiante(1, 0);                    -- boleta del periodo vigente
SELECT * FROM auditoria ORDER BY id DESC LIMIT 10;  -- últimos cambios
```

**Archivos clave**

| Qué | Dónde |
| --- | --- |
| Rutas REST | `backend-sails/config/routes.js` |
| Permisos por rol | `backend-sails/config/policies.js` |
| Validación del servidor | `backend-sails/api/models/recursos.js` |
| Validación del navegador | `frontend/js/validaciones.js` |
| Reglas de matrícula | `database/003_enterprise_procedimientos.sql` → `sp_registrar_matricula` |
| Reportes Express | `backend-express/routes/reportes.js` |

**Cifras**
- 15 tablas de negocio, 8 vistas y 94 procedimientos.
- 81 rutas `/api`.
- 10 módulos y 4 roles.
- 6 facultades y 13 carreras en la base de demostración.
- Errores: 400 datos inválidos · 401 sin sesión · 403 sin permiso · 409 regla de negocio.
