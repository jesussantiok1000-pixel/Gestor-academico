# API REST de Aula Enterprise

- **Base:** `/api`.
- **Formato:** JSON en ambos sentidos. Para crear o actualizar envía `Content-Type: application/json`.
- **Autenticación:** cookie de sesión `HttpOnly`, obtenida con `POST /api/auth/login`.
- **Rutas:** 64 en `/api` más `/salud`, definidas en `backend-sails/config/routes.js` y protegidas por `backend-sails/config/policies.js`.

## Convenciones

| Situación | Respuesta |
| --- | --- |
| Lista | `200 { datos: [...], paginacion: { total, pagina, limite } }` |
| Detalle, actualización | `200 { datos: {...} }` |
| Creación | `201 { datos: {...} }` |
| Borrado, cierre de sesión, cambio de clave | `204` sin cuerpo |
| Datos inválidos (Zod o restricción) | `400 { error: { codigo: 'VALIDACION', mensaje, campos: { campo: 'mensaje' } } }` |
| Sin sesión | `401 { error: { codigo: 'NO_AUTENTICADO' } }` |
| Sin permiso para el rol o el registro | `403 { error: { codigo: 'ACCESO_DENEGADO' } }` |
| No existe | `404 { error: { codigo: 'NO_ENCONTRADO' } }` |
| Regla de negocio incumplida | `409 { error: { codigo: 'SIN_VACANTES', mensaje: 'La sección no tiene vacantes.' } }` |
| Demasiados intentos de acceso | `429` · cuenta bloqueada: `423` |

Parámetros de lista: `q` (búsqueda), `pagina` (≥ 1), `limite` (1–50) y, según el recurso, `periodo_id`, `seccion_id` o `docente_id`.

**Tipos de datos:**
- Los identificadores, créditos y notas se envían como números.
- El DNI se envía como texto, para conservar los ceros iniciales.
- Las fechas van como `AAAA-MM-DD` y las horas como `HH:MM`.

## Salud y autenticación

| Método y ruta | Acceso | Descripción |
| --- | --- | --- |
| `GET /salud` | público | Sails y Express en línea (lo usa el hosting) |
| `GET /api/salud` | público | Conexión con MySQL |
| `POST /api/auth/login` | público | `{ usuario, clave }` (usuario o correo) → crea la sesión. Errores: 401, 423 cuenta bloqueada, 429 límite por IP. |
| `POST /api/auth/logout` | público | Cierra la sesión actual |
| `GET /api/auth/sesion` | sesión | Usuario actual: rol, nombre, `docente_id` o `estudiante_id` |
| `PUT /api/auth/clave` | sesión | `{ actual, nueva }`. Cierra las demás sesiones del usuario. |

## CRUD estándar

Siete recursos tienen las cinco operaciones `GET /api/{recurso}`, `GET /api/{recurso}/:id`, `POST`, `PUT /:id` y `DELETE /:id`.

| Recurso | Acceso | Cuerpo de `POST` y `PUT` |
| --- | --- | --- |
| `estudiantes` | ADMIN, SECRETARIA | `dni, nombres, apellidos, correo` |
| `docentes` | ADMIN, SECRETARIA | `dni, nombres, apellidos, correo, especialidad` |
| `cursos` | ADMIN, SECRETARIA | `codigo, nombre, creditos, docente_id, prerrequisito_id \| null` |
| `periodos` | escritura ADMIN · lectura todos | `codigo, nombre, fecha_inicio, fecha_fin, estado, max_creditos` |
| `secciones` | escritura ADMIN, SECRETARIA · lectura también DOCENTE (solo las suyas) | `curso_id, periodo_id, codigo, docente_id, aula, dia (1–6), hora_inicio, hora_fin, cupo` |
| `notas` | ADMIN, DOCENTE (sus secciones) · SECRETARIA lectura | `matricula_id, evaluacion_id, calificacion` |
| `usuarios` | ADMIN | `usuario, nombre, correo, rol_id, docente_id, estudiante_id, activo` (+ `clave` al crear) |

Listas cortas para los selectores: `GET /api/opciones/{estudiantes|docentes|cursos|periodos|secciones}`. Secciones acepta `?matricula=1` para mostrar solo las que admiten matrícula.

## Flujo académico

| Método y ruta | Acceso | Descripción |
| --- | --- | --- |
| `GET /api/matriculas` | ADMIN, SECRETARIA | Lista con filtros `periodo_id`, `seccion_id` |
| `GET /api/matriculas/:id` | ADMIN, SECRETARIA | Detalle con estado y promedio final |
| `POST /api/matriculas` | ADMIN, SECRETARIA | `{ estudiante_id, seccion_id }` · valida las 6 reglas de matrícula |
| `POST /api/matriculas/:id/retiro` | ADMIN, SECRETARIA | Retira al estudiante y libera la vacante |
| `DELETE /api/matriculas/:id` | ADMIN | Elimina una matrícula registrada por error |
| `GET /api/secciones/:id/registro` | ADMIN, SECRETARIA, docente de la sección | Registro auxiliar: evaluaciones, estudiantes, notas y permisos |
| `POST /api/secciones/:id/evaluaciones` | ADMIN, docente de la sección | `{ nombre, peso }` · la suma de pesos no supera 100 |
| `PUT /api/evaluaciones/:id` · `DELETE /api/evaluaciones/:id` | ADMIN, docente de la sección | Edita o elimina una evaluación (y sus notas) |
| `PUT /api/secciones/:id/notas` | ADMIN, docente de la sección | `{ notas: [{ matricula_id, evaluacion_id, calificacion \| null }] }` · lote atómico |
| `POST /api/secciones/:id/cerrar-acta` | ADMIN, docente de la sección | Calcula promedios y fija APROBADO / DESAPROBADO |
| `POST /api/secciones/:id/reabrir-acta` | ADMIN | Permite corregir notas tras el cierre |
| `GET /api/secciones/:id/acta?formato=json\|html\|csv` | ADMIN, SECRETARIA, docente de la sección | Acta oficial (generada por Express) |

## Reportes (generados por Express)

| Método y ruta | Acceso | Descripción |
| --- | --- | --- |
| `GET /api/dashboard?periodo_id=` | sesión | Panel según el rol: institucional, del docente o del estudiante |
| `GET /api/reportes/ranking?periodo_id=` | ADMIN, SECRETARIA | Mejores promedios del periodo |
| `GET /api/estudiantes/:id/boleta?periodo_id=&formato=json\|html` | ADMIN, SECRETARIA, el propio estudiante | Boleta de notas imprimible |
| `GET /api/estudiantes/:id/historial` | ADMIN, SECRETARIA, el propio estudiante | Historial por periodo y promedio ponderado por créditos |
| `GET /api/auditoria?entidad=&q=` | ADMIN | Bitácora de cambios |
| `PUT /api/usuarios/:id/clave` | ADMIN | `{ clave }` · restablece la contraseña de una cuenta |

Sails consulta a Express por HTTP interno con un token Bearer. Express no es accesible desde fuera:

| Ruta interna de Express | Uso |
| --- | --- |
| `GET /reportes/salud` | Estado del servicio |
| `GET /reportes/resumen` | Indicadores institucionales |
| `GET /reportes/ranking` | Ranking del periodo |
| `GET /reportes/docentes/:id/resumen` | Panel del docente |
| `GET /reportes/estudiantes/:id/boleta` | Boleta (JSON o HTML) |
| `GET /reportes/estudiantes/:id/historial` | Historial académico |
| `GET /reportes/secciones/:id/acta` | Acta (JSON, HTML o CSV) |

## Códigos de reglas de negocio

| Código | Significado |
| --- | --- |
| `SIN_VACANTES` | La sección llegó a su cupo |
| `YA_MATRICULADO` | El estudiante ya lleva ese curso en el periodo |
| `PRERREQUISITO_PENDIENTE` | No aprobó el curso prerrequisito |
| `CRUCE_HORARIO` | Choca con otra sección en la que está matriculado |
| `LIMITE_CREDITOS` | Supera el tope de créditos del periodo |
| `PERIODO_NO_ABIERTO` · `PERIODO_CERRADO` | El periodo no admite el cambio |
| `CRUCE_DOCENTE` · `CRUCE_AULA` | El docente o el aula ya tienen clase a esa hora |
| `CUPO_INSUFICIENTE` | Se intentó bajar el cupo por debajo de los matriculados |
| `PESO_EXCEDIDO` · `PESOS_INCOMPLETOS` | Los pesos superan 100 % o no suman 100 % al cerrar |
| `ACTA_CERRADA` · `ACTA_ABIERTA` | El acta no admite la operación en su estado actual |
| `ACTAS_PENDIENTES` | No se cierra el periodo con actas abiertas |
| `PRERREQUISITO_INVALIDO` | Ciclo de prerrequisitos o curso que se requiere a sí mismo |
| `VINCULO_INVALIDO` | Rol DOCENTE o ESTUDIANTE sin la persona vinculada |
| `DUPLICADO` · `REGISTRO_EN_USO` | Valor único repetido · registro con información asociada |

## Ejemplo con curl

```bash
# 1. Iniciar sesión y guardar la cookie
curl -c cookie.txt -H "Content-Type: application/json" \
     -d '{"usuario":"secretaria","clave":"Secretaria#2026"}' http://127.0.0.1:3000/api/auth/login

# 2. Buscar estudiantes
curl -b cookie.txt "http://127.0.0.1:3000/api/estudiantes?q=Rivera&limite=5"

# 3. Matricular (regla de cupo, prerrequisito, horario y créditos en sp_registrar_matricula)
curl -b cookie.txt -H "Content-Type: application/json" \
     -d '{"estudiante_id":3,"seccion_id":5}' http://127.0.0.1:3000/api/matriculas
```
