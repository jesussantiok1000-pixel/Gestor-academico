# Diapositivas · Aula Enterprise (13)

Una idea por diapositiva. Los diagramas Mermaid se pueden pegar en [mermaid.live](https://mermaid.live) para exportarlos como imagen.

---

## 1 · Portada

**Aula Enterprise**
Sistema académico institucional con arquitectura de tres capas.
Sails.js · Express.js · MySQL
*Nombre del estudiante · Unidad didáctica · Fecha*

---

## 2 · El problema

- Matrículas en secciones llenas o con cruces de horario.
- Notas modificadas después del cierre, sin rastro de quién lo hizo.
- Cada persona ve más de lo que necesita.

**Solución:** un sistema en el que las reglas no dependen de que el usuario «se acuerde».

---

## 3 · Arquitectura de tres capas

```mermaid
flowchart LR
    P["Presentación<br/>HTML5 · Bootstrap 5 · JS"] -->|"HTTPS + JSON"| S["Sails.js<br/>API REST"]
    S -->|"HTTP + JSON interno"| E["Express.js<br/>Reportes"]
    S -->|"CALL sp_…"| D[("MySQL<br/>procedimientos")]
    E -->|"CALL sp_…"| D
```

Cada capa tiene una sola responsabilidad. El navegador nunca toca la base de datos.

---

## 4 · Modelo de datos

```mermaid
erDiagram
    facultades ||--o{ carreras : agrupa
    facultades ||--o{ cursos : ofrece
    carreras ||--o{ estudiantes : registra
    carreras ||--o{ plan_estudios : define
    cursos ||--o{ plan_estudios : integra
    periodos ||--o{ secciones : agrupa
    cursos ||--o{ secciones : "se dicta en"
    docentes ||--o{ secciones : dicta
    cursos |o--o{ cursos : prerrequisito
    secciones ||--o{ matriculas : recibe
    estudiantes ||--o{ matriculas : realiza
    secciones ||--o{ evaluaciones : define
    matriculas ||--o{ notas : tiene
    evaluaciones ||--o{ notas : califica
```

15 tablas · 8 vistas · 12 `CHECK` · 21 claves foráneas

---

## 5 · Las reglas viven en MySQL

`sp_registrar_matricula` valida, en una transacción:

1. El periodo y el acta están abiertos.
2. No repite el curso en el periodo.
3. Hay vacantes (con `SELECT … FOR UPDATE`).
4. Aprobó el prerrequisito.
5. No hay cruce de horario.
6. No supera el tope de créditos.
7. El curso pertenece al plan de estudios de la carrera.

Si una regla falla, lanza `SIGNAL '45000'` con `'SIN_VACANTES|La sección no tiene vacantes.'`.

---

## 6 · Flujo de una matrícula

```mermaid
sequenceDiagram
    participant N as Navegador
    participant S as Sails.js
    participant M as MySQL
    N->>S: POST /api/matriculas {estudiante_id, seccion_id}
    S->>S: ¿Sesión? ¿Rol? ¿Datos válidos (Zod)?
    S->>M: CALL sp_registrar_matricula(actor, est, sec)
    M-->>S: fila creada o SIGNAL
    S-->>N: 201 {datos} o 409 {error:{codigo, mensaje}}
```

---

## 7 · Validación en tres niveles

| Nivel | Dónde | Ejemplo |
| --- | --- | --- |
| Navegador | `frontend/js/validaciones.js` | DNI de 8 dígitos, nota de 0 a 20 |
| Servidor | `backend-sails/api/models/recursos.js` (Zod) | Rechaza campos extra y tipos incorrectos |
| Base de datos | `CHECK`, `UNIQUE`, `SIGNAL` | `hora_fin > hora_inicio`, DNI único, cupo |

---

## 8 · Ciclo del acta de notas

Evaluaciones con pesos (suma 100 %) → el docente registra las notas en lote → **cierra el acta** → promedio ponderado → APROBADO (≥ 11) o DESAPROBADO → boleta.

Solo el administrador puede reabrir un acta, y la acción queda en la auditoría.

---

## 9 · API REST

| Verbo | Ruta | Respuesta |
| --- | --- | --- |
| GET | `/api/estudiantes?q=Rivera` | 200 con lista paginada |
| GET | `/api/estudiantes/1` | 200 con el detalle |
| POST | `/api/estudiantes` | 201 · 400 datos inválidos · 409 duplicado |
| PUT | `/api/estudiantes/1` | 200 |
| DELETE | `/api/estudiantes/1` | 204 · 409 si tiene matrículas |

81 rutas en total. Sails expone la API y Express genera la boleta, el acta en HTML o CSV y los indicadores.

---

## 10 · Seguridad por rol

| | Admin | Secretaría | Docente | Estudiante |
| --- | :-: | :-: | :-: | :-: |
| Personas, cursos, matrículas | ✓ | ✓ | — | — |
| Notas y acta | ✓ | ver | sus secciones | — |
| Boleta | todas | todas | — | la suya |
| Usuarios y auditoría | ✓ | — | — | — |

Contraseñas con scrypt · sesión en cookie `HttpOnly` · bloqueo tras 5 intentos · solo `CALL` parametrizados.

---

## 11 · Publicación

- **Railway:** Docker + MySQL, migración automática, `/salud` y HTTPS.
- **VPS:** `ecosystem.config.js` (PM2) o `deploy/aula.service` (systemd), más `deploy/nginx-aula.conf`.
- **phpMyAdmin:** `database/dist/aula_instalacion.sql`, un solo archivo.

URL: `https://<tu-app>.up.railway.app`

---

## 12 · Calidad verificable

- `npm test`: 10 pruebas unitarias.
- `npm run test:integracion`: 14 bloques de extremo a extremo (CRUD, reglas de matrícula, notas, actas, permisos y limpieza).
- Auditoría de cada escritura en la base.

---

## 13 · Cierre

Se pedían 4 CRUD; el sistema entrega:
- **10 módulos**, 4 roles y 94 procedimientos, con planes editables por carrera;
- reglas académicas reales;
- reportes imprimibles y despliegue reproducible.

**¿Preguntas?**
