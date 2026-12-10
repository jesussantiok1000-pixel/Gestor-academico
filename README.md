# Aula Enterprise · Sistema académico institucional

Sistema web de gestión académica con **arquitectura de tres capas**: interfaz responsive con Bootstrap 5, **Sails.js** como API REST principal, **Express.js** como servicio complementario de reportes y **MySQL** con procedimientos almacenados para todo el CRUD y las reglas del negocio.

Cubre el ciclo académico completo:

```text
Facultades → Carreras → Plan de estudios → Secciones (docente, aula, horario, cupo)
        → Matrícula validada contra el plan → Evaluaciones con pesos
        → Registro de notas → Cierre de acta (promedio ponderado, APROBADO / DESAPROBADO) → Boleta e historial
```

## Funcionalidades

| Rol | Puede |
| --- | --- |
| **Administrador** | Todo, incluidos periodos, cuentas de usuario, reapertura de actas y bitácora de auditoría |
| **Secretaría** | Estudiantes, docentes, cursos, secciones, matrículas, boletas y ranking |
| **Docente** | Solo sus secciones: evaluaciones, registro de notas, cierre de acta e impresión del acta |
| **Estudiante** | Su panel, su boleta imprimible y su historial |

El sistema incluye catálogos de facultades y carreras, planes de estudios editables, un panel por rol, búsqueda y paginación, y actas exportables a CSV. Las escrituras de la API quedan auditadas.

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

## Facultad, carrera y plan de estudios

Cada estudiante pertenece a una carrera. La facultad propietaria de un curso puede ofrecerlo a varias carreras con ciclos distintos. Para asociarlo, abre **Carreras → Plan de estudios** y registra la unidad como obligatoria o electiva. Si el curso queda fuera del plan del estudiante, la API devuelve `CURSO_FUERA_DEL_PLAN`.

El coordinador determina la especialidad de la unidad al registrarla. Las secciones pueden usar otro docente de la misma especialidad. Los listados de estudiantes y cursos, el panel institucional y el ranking admiten filtros académicos.

`npm run db:seed` incorpora una universidad ficticia reproducible. En una base vacía incluye 6 facultades, 13 carreras, 2.545 estudiantes, 95 docentes, 157 cursos, 616 secciones, 21.135 matrículas y 59.262 notas. Los planes ficticios ampliados ilustran los tres primeros ciclos y conservan las cuentas y escenarios de la exposición original.

En una base de la versión 2.0, ejecuta `npm run db:migrate`. Los estudiantes y cursos previos se clasifican inicialmente en Ingeniería y en el plan de Ingeniería de Computación e Informática. Sus matrículas y notas conservan las relaciones existentes.

## Arquitectura

```mermaid
flowchart LR
    P["Presentación<br/>HTML5 · Bootstrap 5 · JS"] -->|"HTTPS + JSON"| S["Sails.js<br/>API REST · políticas por rol"]
    S -->|"HTTP + JSON interno"| E["Express.js<br/>boletas · actas · indicadores"]
    S -->|"CALL sp_…"| D[("MySQL 8<br/>94 procedimientos")]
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

- `v2.2.0` · Interfaz oscura, iconos propios y buscador de módulos con `Ctrl+K` o `⌘+K`.
- `v2.1.0` · Facultades, carreras, planes y datos ficticios a escala universitaria.
- `v1.1.0`: CRUD de estudiantes, docentes, cursos y notas con panel y reportes.
- `v2.0.0`: Aula Enterprise. Incluye:
  - roles y sesiones, periodos, secciones, matrículas con reglas, evaluaciones ponderadas, actas, boletas y auditoría;
  - instalador para phpMyAdmin y despliegue con PM2 y Nginx.
