# Registro para la exposición

Este documento es la fuente del material de exposición. El agente `.claude/agents/disenador-exposicion.md` lo lee para generar `docs/exposicion/`. Si el sistema cambia, actualiza este registro y vuelve a generar el material. Desde Claude Code: *«usa el agente disenador-exposicion para regenerar el material»*.

## Mensaje central

> Aula Enterprise no es un CRUD con cuatro tablas: es un **sistema académico institucional** (periodos, secciones, matrículas, actas y boletas) en el que **las reglas del negocio viven en MySQL**. Sails.js las expone como API REST segura por rol, y Express.js genera los reportes oficiales.

## Evidencia por criterio de la rúbrica

| Criterio (peso) | Qué demostrar | Evidencia en el proyecto |
| --- | --- | --- |
| Arquitectura de tres capas (15 %) | Cada capa con una sola responsabilidad; se comunican por HTTP + JSON y `CALL` | Carpetas `frontend/`, `backend-sails/`, `backend-express/`, `database/`. Diagrama en `docs/ARQUITECTURA.md` |
| Cuatro módulos CRUD (25 %) | Catálogos y flujo académico | Facultades, carreras, planes, estudiantes, docentes, cursos, periodos, secciones, notas, usuarios y matrículas |
| Validaciones JS y backend (15 %) | Doble validación y mensajes por campo | `frontend/js/validaciones.js` (en vivo) → `backend-sails/api/models/recursos.js` (Zod, `strictObject`) → `CHECK` y `SIGNAL` en MySQL |
| Procedimientos y MySQL (20 %) | Todo el CRUD pasa por procedimientos; reglas transaccionales | 94 procedimientos, 8 vistas, 12 `CHECK`, 21 claves foráneas, auditoría, `FOR UPDATE`, `JSON_TABLE`, CTE recursivo |
| API REST, Sails y Express (10 %) | Verbos y códigos HTTP correctos; Sails principal y Express complementario | 81 rutas `/api` (`config/routes.js`), políticas (`config/policies.js`), Express con 7 rutas internas de reportes |
| Hosting y exposición (15 %) | URL pública, reproducible | `Dockerfile`, `railway.json`, `ecosystem.config.js` (PM2), `deploy/` (Nginx, systemd), instalador SQL para phpMyAdmin |

## Puntos fuertes que hay que mencionar

1. **Reglas de matrícula en un solo procedimiento** (`sp_registrar_matricula`):
   - curso incluido en el plan de estudios de la carrera;
   - periodo abierto;
   - no repetir el curso en el periodo;
   - cupo, protegido con `SELECT … FOR UPDATE` para que dos matrículas simultáneas no ocupen la última vacante;
   - prerrequisito aprobado;
   - sin cruce de horario;
   - tope de créditos.
2. **Acta de notas con ciclo de vida.** Se definen las evaluaciones con pesos, que deben sumar 100. El docente registra las notas en lote (`sp_guardar_notas_seccion` con `JSON_TABLE`, todo o nada). Al cerrar el acta se calcula el promedio ponderado y queda fijada la condición APROBADO o DESAPROBADO. Solo el administrador puede reabrirla.
3. **Cuatro roles con mínimo privilegio:**
   - las políticas de Sails deniegan todo por defecto;
   - un docente solo ve sus secciones;
   - un estudiante solo su boleta;
   - se prueba con 403 reales.
4. **Seguridad profesional:**
   - contraseñas con scrypt;
   - sesión en cookie `HttpOnly` y `SameSite=Strict` (la base solo guarda su SHA-256);
   - bloqueo tras 5 intentos fallidos;
   - CSP con Helmet;
   - solo `CALL` parametrizados, lo que evita la inyección SQL;
   - CSV sin inyección de fórmulas.
5. **Auditoría:** cada escritura llama a `sp_auditar`. El módulo **Auditoría** muestra quién cerró qué acta y cuándo.
6. **Express con un papel real:** genera la boleta, el acta (HTML imprimible y CSV para Excel), el ranking y los paneles por rol. Escucha solo en `127.0.0.1` y exige un token. Sails actúa como puerta de entrada única.
7. **Errores de negocio legibles:** `SIGNAL SQLSTATE '45000'` con `CODIGO|Mensaje` llega a la interfaz como HTTP 409 y un mensaje claro. Ejemplo: *«El horario se cruza con Programación web (lunes 08:00–10:00)»*.
8. **Calidad verificable:** `npm test` (10 pruebas unitarias) y `npm run test:integracion` (14 bloques de extremo a extremo, que crean y borran sus propios datos). `npm run verificar` ejecuta ambas.
9. **phpMyAdmin:** tablas y columnas con comentarios, vistas legibles e instalador de un solo archivo (`database/dist/aula_instalacion.sql`).

## Casos preparados en los datos de demostración (periodo 2026-II)

| Acción (como `secretaria`) | Resultado |
| --- | --- |
| Matricular a **92345025 Nadia Quispe** en *Servicios web A* | 409 `PRERREQUISITO_PENDIENTE` · «Primero debe aprobar PRO-101 · Programación web.» |
| Matricular a **92345025** en *Programación web B* | 409 `SIN_VACANTES` · «La sección no tiene vacantes (cupo de 3).» |
| Matricular a **92345001 Ana Rivera** en *Redes y seguridad B* | 409 `CRUCE_HORARIO` · «El horario se cruza con Programación web (lunes 08:00–10:00).» |
| Matricular a **92345001** en *Programación web B* | 409 `YA_MATRICULADO` |
| Matricular a **92345025** en *Programación web A* | 201 · matrícula correcta (luego se puede retirar) |
| Docente **91234001** (Lucía Mendoza) abre *Programación web A* | Registro de notas editable, con recálculo en vivo |
| Estudiante **92345001** inicia sesión | Panel «Mi avance» con promedio, cursos e historial |

| Cuenta | Usuario | Contraseña |
| --- | --- | --- |
| Administrador | `admin` | `Admin#2026` |
| Secretaría | `secretaria` | `Secretaria#2026` |
| Docente | `91234001` … `91234008` | `Docente#2026` |
| Estudiante | `92345001` … `92345025` | `Alumno#2026` |

## Cifras verificadas (diciembre de 2026)

- 15 tablas de negocio (más `schema_migrations`), 8 vistas, 94 procedimientos almacenados, 12 restricciones `CHECK` y 21 claves foráneas.
- 81 rutas REST en `/api` y 4 políticas de rol.
- Diez módulos en la interfaz, además del plan de estudios, el panel, el registro de notas y los reportes.
- Demo en una base nueva con 6 facultades, 13 carreras, 95 docentes, 2.545 estudiantes, 157 cursos, 3 periodos y 616 secciones.

## Riesgos y respuestas

- **Sin internet:** la demo funciona en local (`npm start` y phpMyAdmin en `127.0.0.1:8081`).
- **El hosting gratuito «duerme»:** abre la URL 2 minutos antes de empezar.
- **Datos alterados por ensayos:** `npm run db:seed` es idempotente. Para restaurar los casos exactos, retira las matrículas de prueba desde el módulo **Matrículas**.
