# Guion de la demo en vivo (5 minutos)

## Preparación (10 minutos antes)

1. `npm start` (o abre la URL pública **2 minutos antes**, porque el hosting gratuito «duerme»).
2. `npm run db:seed` para asegurar los datos de demostración. Se puede ejecutar varias veces.
3. Prepara las pestañas:
   - **A:** la aplicación en una ventana normal.
   - **B:** la aplicación en una ventana privada, para el segundo rol.
   - **C:** phpMyAdmin (`http://127.0.0.1:8081`).
   - **D:** VS Code con `database/004_facultades_procedimientos.sql` abierto.
4. En la pestaña A, abre las herramientas de desarrollo (F12 → Red) para mostrar el JSON.
5. Si ensayaste antes, revisa en **Matrículas** que *Nadia Quispe* no esté matriculada en PRO-101 A. Si lo está, retira o elimina esa matrícula.

| Cuenta | Usuario | Contraseña |
| --- | --- | --- |
| Secretaría | `secretaria` | `Secretaria#2026` |
| Docente | `91234001` | `Docente#2026` |
| Estudiante | `92345001` | `Alumno#2026` |
| Administrador | `admin` | `Admin#2026` |

## Pasos

| # | Acción | Resultado esperado | Qué remarcar |
| --- | --- | --- | --- |
| 1 | Pestaña A: inicia sesión como `secretaria` | Panel de control con indicadores del periodo 2026-II y la ocupación de secciones | El menú solo muestra lo que su rol puede usar |
| 2 | **Docentes → Registrar docente.** Escribe el DNI `123` y un correo sin `@` | El formulario marca los campos en rojo y no envía nada | **Validación en el navegador** |
| 3 | En la pestaña Red, muestra que no hubo petición. Si te preguntan por el servidor, usa la variante de la sección siguiente | — | El servidor valida de nuevo con Zod (400 `VALIDACION`) |
| 4 | Completa el docente correctamente → **Guardar**. Luego **Consultar**, **Editar** (cambia la especialidad) y **Eliminar** | 201 → detalle → 200 → 204 en la pestaña Red | **CRUD completo** con su respuesta JSON |
| 5 | **Matrículas → Registrar matrícula**: estudiante *92345025 Nadia Quispe*, sección *Servicios web A* | Aviso: «Primero debe aprobar PRO-101 · Programación web.» | Regla **prerrequisito** en `sp_registrar_matricula` (409) |
| 6 | Misma estudiante, sección *Programación web B* | «La sección no tiene vacantes (cupo de 3).» | Regla **cupo**, con bloqueo `FOR UPDATE` |
| 7 | Estudiante *92345001 Ana Rivera*, sección *Redes y seguridad B* | «El horario se cruza con Programación web (lunes 08:00–10:00).» | Regla **cruce de horario** |
| 8 | Pestaña B (privada): inicia sesión como docente `91234001` → **Notas y actas** → *Programación web A* | Registro de notas: escribe una nota y el promedio se recalcula al instante → **Guardar** | El lote se guarda de forma atómica (`sp_guardar_notas_seccion` con `JSON_TABLE`) |
| 9 | Escribe `25` en una nota | La celda queda inválida y no se guarda | Nota de 0 a 20 con dos decimales |
| 10 | **Cerrar acta** → confirmar. Luego los botones **Acta** (imprimible) y **Excel (CSV)** | El acta queda cerrada, con promedios y condición; el acta imprimible la genera Express | Las notas quedan bloqueadas (409 `ACTA_CERRADA`) |
| 11 | Pestaña B: cierra sesión e ingresa como estudiante `92345001` | «Mi avance»: promedio, cursos e historial. Botón **Boleta imprimible** | Solo ve sus datos; con el id de otro estudiante en la URL de la API recibe 403 |
| 12 | Pestaña A: cierra sesión e ingresa como `admin` → **Auditoría** | Aparece `CERRAR_ACTA` con el usuario docente y la hora | Toda escritura queda registrada por `sp_auditar` |
| 13 | Pestaña C: phpMyAdmin → `gestion_academica` → **Rutinas** → `sp_registrar_matricula` | Se ve el código con las reglas. En **SQL**: `SELECT * FROM vw_secciones_detalle;` | Los procedimientos y las vistas existen en MySQL, no solo en el código |
| 14 | **Carreras → Enfermería → Plan de estudios**. Identifica una unidad exclusiva de Enfermería. En **Matrículas**, elige un alumno de Computación e Informática y una sección abierta de esa unidad. | La API devuelve `CURSO_FUERA_DEL_PLAN`. | La carrera del alumno determina las unidades habilitadas. |

> El cierre de acta del paso 10 modifica los datos de demostración. Después de la exposición, el administrador puede usar **Reabrir acta** en *Programación web A*.

### Variante: validación del backend (si el docente lo pide)

En la consola del navegador (F12), con la sesión de secretaría abierta:

```js
await fetch('/api/estudiantes', { method: 'POST', headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ dni: '123', nombres: 'X', apellidos: 'Y', correo: 'no-es-correo' }) }).then(r => r.json())
```

Respuesta: `400 { error: { codigo: 'VALIDACION', campos: { dni, correo, ... } } }`. Esto demuestra que aunque alguien salte el formulario, el servidor rechaza los datos.

## Plan B

| Falla | Qué hacer |
| --- | --- |
| No hay internet o el hosting no responde | Usa la instancia local (`npm start`); los datos son los mismos |
| La base local no arranca | Muestra las capturas de `docs/exposicion/` si las preparaste, y el código de `sp_registrar_matricula` en VS Code |
| Un caso ya no da el error esperado (por ensayos previos) | Usa otro de la tabla de casos de `docs/EXPOSICION.md`, o `YA_MATRICULADO`: *Ana Rivera* en *Programación web B* |
| Olvidaste una contraseña de demostración | `npm run db:seed` no cambia contraseñas existentes; usa `ADMIN_USER=admin ADMIN_PASSWORD=… npm run db:admin` |
| Te quedas sin tiempo | Pasos mínimos: 1, 5, 8, 10 y 13 |
