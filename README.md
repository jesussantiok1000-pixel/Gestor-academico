# Aula Enterprise · Sistema académico institucional

Sistema web de gestión académica con **arquitectura de tres capas**: interfaz responsive con Bootstrap 5, **Sails.js** como API REST principal, **Express.js** como servicio complementario de reportes y **MySQL** con procedimientos almacenados para todo el CRUD y las reglas del negocio.

Cubre el ciclo académico completo:

```text
Periodo → Secciones (docente, aula, horario, cupo) → Matrícula (6 reglas) → Evaluaciones con pesos
        → Registro de notas → Cierre de acta (promedio ponderado, APROBADO / DESAPROBADO) → Boleta e historial
```

## Funcionalidades

| Rol | Puede |
| --- | --- |
| **Administrador** | Todo, incluidos periodos, cuentas de usuario, reapertura de actas y bitácora de auditoría |
| **Secretaría** | Estudiantes, docentes, cursos, secciones, matrículas, boletas y ranking |
| **Docente** | Solo sus secciones: evaluaciones, registro de notas, cierre de acta e impresión del acta |
| **Estudiante** | Su panel, su boleta imprimible y su historial |

El sistema incluye ocho módulos con CRUD, un panel por rol, búsqueda y paginación, validación en el navegador y en el servidor, y un acta exportable a CSV. Además, cada cambio queda auditado.

## Inicio rápido

Requisitos: Node.js 24 y MySQL 8.0 o superior. Primero crea la base y el usuario (ver [docs/DESPLIEGUE.md](docs/DESPLIEGUE.md#1-instalación-local)).

```powershell
Copy-Item .env.example .env   # completa la conexión a MySQL
npm ci
npm run setup                 # migraciones + datos de demostración
npm start                     # http://127.0.0.1:3000
```

| Cuenta de demostración | Usuario | Contraseña |
| --- | --- | --- |
| Administrador | `admin` | `Admin#2026` |
| Secretaría | `secretaria` | `Secretaria#2026` |
| Docente | `91234001` … `91234008` | `Docente#2026` |
| Estudiante | `92345001` … `92345025` | `Alumno#2026` |

¿Solo tienes phpMyAdmin? Importa `database/dist/aula_instalacion.sql` y, si quieres datos de prueba, `database/dist/aula_datos_demo.sql`.

## Arquitectura

```mermaid
flowchart LR
    P["Presentación<br/>HTML5 · Bootstrap 5 · JS"] -->|"HTTPS + JSON"| S["Sails.js<br/>API REST · políticas por rol"]
    S -->|"HTTP + JSON interno"| E["Express.js<br/>boletas · actas · indicadores"]
    S -->|"CALL sp_…"| D[("MySQL 8<br/>74 procedimientos")]
    E -->|"CALL sp_…"| D
```

| Carpeta | Contenido |
| --- | --- |
| `frontend/` | SPA sin compilación: `login.html`, `index.html`, módulos ES y validaciones |
| `backend-sails/` | Rutas, políticas, controladores, esquemas Zod y servicios |
| `backend-express/` | Servicio de reportes: rutas → controladores → servicios → vistas (HTML y CSV) |
| `database/` | Migraciones SQL versionadas, datos de demostración e instaladores para phpMyAdmin |
| `scripts/` | Arranque, migración, carga de datos, administrador, exportación SQL y pruebas |
| `deploy/` · `Dockerfile` · `railway.json` · `ecosystem.config.js` | Publicación en Railway, Docker, PM2, systemd y Nginx |

## Documentación

- [docs/ARQUITECTURA.md](docs/ARQUITECTURA.md): capas, recorrido de una petición, modelo entidad-relación, reglas en procedimientos, roles y seguridad.
- [docs/API.md](docs/API.md): todas las rutas REST, formatos, códigos de error y ejemplos con curl.
- [docs/DESPLIEGUE.md](docs/DESPLIEGUE.md): instalación local, importación por phpMyAdmin, Railway y VPS (PM2, systemd y Nginx).
- [docs/EXPOSICION.md](docs/EXPOSICION.md): puntos fuertes, casos preparados para la demo y cifras verificadas.
- [docs/exposicion/](docs/exposicion/): guion, diapositivas, demo, preguntas y hoja de respaldo.

## Verificación

```powershell
npm test                  # 10 pruebas unitarias (sin base de datos)
npm run test:integracion  # 14 bloques de extremo a extremo contra la instancia en ejecución
npm run verificar         # ambas pruebas + instaladores SQL al día
```

La prueba de integración cubre:
- el CRUD de todos los módulos;
- las reglas de matrícula y de horario;
- notas, cierre de acta y reportes;
- permisos por rol.

Crea sus propios datos y los elimina al final. Para probar una instalación publicada, usa `TEST_BASE_URL=https://…`.

## Versiones

- `v1.1.0`: CRUD de estudiantes, docentes, cursos y notas con panel y reportes.
- `v2.0.0`: Aula Enterprise. Incluye:
  - roles y sesiones, periodos, secciones, matrículas con reglas, evaluaciones ponderadas, actas, boletas y auditoría;
  - instalador para phpMyAdmin y despliegue con PM2 y Nginx.
