# Arquitectura de Aula Enterprise

Aula Enterprise es un sistema académico institucional organizado en **tres capas**. Cada capa tiene una sola responsabilidad y se comunica con la siguiente mediante un contrato explícito.

```mermaid
flowchart LR
    subgraph P["1 · Presentación (frontend/)"]
        UI["HTML5 + Bootstrap 5<br/>Módulos ES y validación JS"]
    end
    subgraph N["2 · Lógica de negocio"]
        S["Sails.js · API REST<br/>rutas → políticas → controladores → servicios"]
        E["Express.js · Servicio de reportes<br/>solo 127.0.0.1 + token Bearer"]
        S -->|"HTTP + JSON interno"| E
    end
    subgraph D["3 · Datos (database/)"]
        M[("MySQL 8<br/>15 tablas · 8 vistas<br/>94 procedimientos")]
    end
    UI -->|"HTTPS + JSON<br/>cookie de sesión HttpOnly"| S
    S -->|"CALL sp_… parametrizado"| M
    E -->|"CALL sp_… parametrizado"| M
```

| Capa | Carpeta | Tecnología | Responsabilidad |
| --- | --- | --- | --- |
| Presentación | `frontend/` | HTML5, Bootstrap 5, JavaScript (módulos ES) | Inicio de sesión, menú por rol, tablas, formularios con validación en vivo, registro de notas, impresión |
| Negocio (principal) | `backend-sails/` | Sails.js 1.5 + Zod | API REST, sesiones, políticas por rol, reglas de propiedad, validación del servidor, traducción de errores |
| Negocio (complementario) | `backend-express/` | Express.js 5 | Indicadores, boleta, historial, ranking y acta en JSON, HTML imprimible y CSV |
| Datos | `database/` | MySQL 8 | Tablas con restricciones, vistas, **todo el CRUD y las reglas académicas en procedimientos almacenados**, auditoría |

## Recorrido de una petición

Ejemplo: secretaría matricula a un estudiante.

```mermaid
sequenceDiagram
    actor U as Secretaría
    participant F as Frontend (editor.js)
    participant S as Sails (MatriculasController)
    participant DB as MySQL (sp_registrar_matricula)
    U->>F: Completa el formulario
    F->>F: validaciones.js: campos obligatorios
    F->>S: POST /api/matriculas {estudiante_id, seccion_id}
    S->>S: cargarSesion → política «gestion» → Zod
    S->>DB: CALL sp_registrar_matricula(actor, estudiante, seccion)
    DB->>DB: Bloquea la sección y valida el plan y las reglas de matrícula
    alt Regla incumplida
        DB-->>S: SIGNAL 45000 'SIN_VACANTES|La sección no tiene vacantes.'
        S-->>F: 409 {error:{codigo:'SIN_VACANTES', mensaje}}
        F-->>U: Aviso con el mensaje de negocio
    else Correcto
        DB->>DB: INSERT + sp_auditar(...) + COMMIT
        DB-->>S: Fila creada
        S-->>F: 201 {datos:{...}}
    end
```

Cada regla se valida **dos veces**. El navegador valida para dar respuesta inmediata y el servidor vuelve a validar, porque el navegador puede ser manipulado. Las reglas que dependen de los datos (vacantes, cruces de horario, prerrequisitos) se validan **dentro de una transacción en MySQL**, donde no pueden saltarse ni sufrir condiciones de carrera.

## Modelo de datos

```mermaid
erDiagram
    roles ||--o{ usuarios : asigna
    docentes |o--o| usuarios : "cuenta de"
    estudiantes |o--o| usuarios : "cuenta de"
    usuarios ||--o{ sesiones : abre
    usuarios ||--o{ auditoria : registra
    facultades ||--o{ carreras : agrupa
    facultades ||--o{ cursos : ofrece
    carreras ||--o{ estudiantes : registra
    carreras ||--o{ plan_estudios : define
    cursos ||--o{ plan_estudios : integra
    docentes ||--o{ cursos : coordina
    cursos |o--o{ cursos : "prerrequisito de"
    cursos ||--o{ secciones : "se dicta en"
    periodos ||--o{ secciones : agrupa
    docentes ||--o{ secciones : dicta
    secciones ||--o{ evaluaciones : define
    secciones ||--o{ matriculas : recibe
    estudiantes ||--o{ matriculas : realiza
    matriculas ||--o{ notas : tiene
    evaluaciones ||--o{ notas : califica

    periodos { varchar codigo UK  enum estado  tinyint max_creditos }
    secciones { char codigo  varchar aula  tinyint dia  time hora_inicio  time hora_fin  smallint cupo  datetime acta_cerrada_en }
    matriculas { enum estado  decimal promedio_final }
    evaluaciones { varchar nombre  decimal peso }
    notas { decimal calificacion }
    usuarios { varchar usuario UK  varchar clave_hash  tinyint intentos_fallidos  datetime bloqueado_hasta }
```

| Tabla | Contenido | Restricciones destacadas |
| --- | --- | --- |
| `facultades`, `carreras` | Catálogos universitarios | Código único, facultad de la carrera y duración de 1 a 16 ciclos |
| `plan_estudios` | Unidades de cada carrera | Un curso por carrera, ciclo dentro de su duración y tipo obligatorio o electivo |
| `estudiantes`, `docentes` | Personas (DNI de 8 dígitos) | DNI y correo únicos (el formato de 8 dígitos lo validan el navegador y Zod) |
| `cursos` | Unidades didácticas | Facultad propietaria, especialidad, código único, créditos 1–12 y prerrequisito sin ciclos |
| `periodos` | Semestres académicos | Estado `PLANIFICADO → ABIERTO → CERRADO`, tope de créditos |
| `secciones` | Curso dictado en un periodo: docente, aula, día, horario y cupo | Sección única por curso y periodo, `hora_fin > hora_inicio` |
| `matriculas` | Estudiante inscrito en una sección | Estado `MATRICULADO / RETIRADO / APROBADO / DESAPROBADO`, promedio final |
| `evaluaciones` | Componentes de la nota con su peso (%) | Nombre único por sección, peso de 0 a 100 |
| `notas` | Calificación por matrícula y evaluación | 0 a 20 con dos decimales, una por evaluación |
| `roles`, `usuarios`, `sesiones` | Seguridad | Una cuenta por persona, hash scrypt, sesiones con vencimiento |
| `auditoria` | Quién hizo qué y cuándo | Se escribe desde cada procedimiento que modifica datos |

**Vistas para consulta (phpMyAdmin):** `vw_secciones_detalle` (horario legible, matriculados, vacantes), `vw_matriculas_detalle`, `vw_notas_detalle` y `vw_promedios_matricula` (promedio ponderado parcial y acumulado).

## Reglas de negocio en procedimientos almacenados

| Procedimiento | Regla |
| --- | --- |
| `sp_registrar_matricula` | Curso en el plan de la carrera, periodo y acta abiertos, cupo, matrícula única, prerrequisito aprobado, horario y créditos |
| `sp_validar_docente_curso` | El docente de una sección comparte la especialidad del curso |
| `sp_validar_horario_seccion` | Un docente o un aula no pueden tener dos secciones a la misma hora |
| `sp_validar_prerrequisito` | Detecta ciclos con un CTE recursivo (A → B → A) |
| `sp_registrar_evaluacion` / `sp_validar_pesos` | La suma de pesos de una sección no supera 100 % |
| `sp_guardar_notas_seccion` | Guarda un lote JSON (`JSON_TABLE`) de forma atómica; `null` borra la nota |
| `sp_cerrar_acta` | Exige pesos que sumen 100 %, calcula el promedio ponderado y marca APROBADO (≥ 11) o DESAPROBADO |
| `sp_reabrir_acta` | Solo ADMIN; revierte la condición a MATRICULADO |
| `sp_actualizar_periodo` | Un periodo solo se cierra con todas sus actas cerradas |
| `sp_auditar` | Registro de auditoría llamado desde cada escritura |

Convenciones comunes:
- Cada escritura recibe `p_actor` (usuario que la ejecuta) y llama a `sp_auditar`.
- Las reglas incumplidas lanzan `SIGNAL SQLSTATE '45000'` con el texto `CODIGO|Mensaje`. Sails lo traduce a HTTP 409, o 400 si el dato es inválido.
- Las operaciones de varios pasos usan `START TRANSACTION` con `DECLARE EXIT HANDLER … ROLLBACK; RESIGNAL`. `SELECT … FOR UPDATE` evita que dos matrículas simultáneas ocupen la última vacante.
- Los listados devuelven dos conjuntos de resultados (filas y total) para la paginación.

**Cálculo del promedio:** `promedio = Σ (nota × peso) / 100`. Una evaluación sin nota cuenta como 0 al cerrar el acta. El estudiante aprueba con 11 o más.

## Roles y permisos

| Recurso | ADMIN | SECRETARIA | DOCENTE | ESTUDIANTE |
| --- | :-: | :-: | :-: | :-: |
| Estudiantes, docentes, cursos | CRUD | CRUD | — | — |
| Periodos | CRUD | consulta | consulta | consulta |
| Secciones | CRUD | CRUD | sus secciones | — |
| Matrículas | registrar, retirar, eliminar | registrar, retirar | — | — |
| Evaluaciones y notas | todo | consulta | sus secciones | — |
| Cerrar acta | ✓ | — | sus secciones | — |
| Reabrir acta | ✓ | — | — | — |
| Boleta e historial | todos | todos | — | solo los propios |
| Usuarios y auditoría | ✓ | — | — | — |

Los permisos se aplican en tres niveles:
1. `config/policies.js` deniega todo por defecto (`'*': 'autenticado'`) y asigna una política a cada acción.
2. `api/services/acceso.js` comprueba la propiedad: un docente solo ve y edita sus secciones, y un estudiante solo su boleta.
3. El menú del frontend oculta lo que el rol no puede usar. Es solo comodidad: la seguridad real está en el servidor.

## Seguridad

- **Contraseñas:** hash **scrypt** con sal aleatoria (`claves.js`). Nunca se guardan ni registran en texto plano.
- **Sesiones:** un token aleatorio de 256 bits viaja en una cookie `HttpOnly` y `SameSite=Strict` (`__Host-` y `Secure` en producción). MySQL solo guarda su SHA-256. La sesión vence a las 8 horas y se revoca al cerrar sesión o cambiar la contraseña.
- **Fuerza bruta:**
  - la cuenta se bloquea 15 minutos tras 5 intentos fallidos;
  - cada IP admite 20 intentos fallidos cada 15 minutos;
  - si la cuenta no existe, se verifica igual un hash ficticio, para no revelar qué usuarios existen por el tiempo de respuesta.
- **Inyección SQL:** solo se ejecutan `CALL` parametrizados. El nombre del procedimiento se valida con una lista blanca de formato.
- **CSRF:** cookie `SameSite=Strict` y rechazo de peticiones con `Sec-Fetch-Site: cross-site`. Solo se acepta JSON.
- **Cabeceras:** Helmet con CSP estricta. El frontend no usa scripts en línea.
- **Express interno:** escucha solo en `127.0.0.1`, exige un token Bearer compartido y no se publica.
- **CSV:** neutraliza fórmulas (`=`, `+`, `-`, `@`) para evitar inyección en Excel.
- **Auditoría:** toda escritura queda registrada con el usuario, la acción, la entidad y la fecha.

## Estructura de carpetas

```text
frontend/                 Interfaz (SPA sin compilación)
  index.html, login.html  Páginas
  js/app.js               Enrutador por hash y menú por rol
  js/modulos.js           Definición declarativa de los módulos CRUD
  js/validaciones.js      Reglas de validación del navegador
  js/calificaciones.js    Registro de notas y cierre de acta
backend-sails/            API principal
  config/routes.js        Rutas REST
  config/policies.js      Permisos por acción
  api/controllers/        Un controlador por recurso
  api/models/recursos.js  Esquemas Zod (validación del servidor)
  api/services/           Sesiones, acceso, errores, registros, reportes
  api/policies/           autenticado, gestion, academico, soloAdmin
backend-express/          Servicio de reportes (rutas → controladores → servicios → vistas)
database/                 SQL versionado y cliente mysql2
  dist/                   Instaladores para phpMyAdmin (generados)
scripts/                  Arranque, migración, datos demo, exportación SQL, pruebas
deploy/                   Nginx y systemd para VPS
docs/                     Esta documentación
```
