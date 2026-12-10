# Preguntas probables del docente

Respuestas cortas. Cada una incluye un ejemplo concreto del propio proyecto.

### Arquitectura

**1. ¿Por qué usar Sails y Express a la vez?**
Sails es la API principal: rutas, políticas por rol y controladores MVC (`backend-sails/`). Express es un servicio pequeño y especializado en reportes (boleta, acta en HTML y CSV, indicadores). Separarlos permite escalar o reemplazar los reportes sin tocar la API, y demuestra la comunicación entre servicios por HTTP + JSON.

**2. ¿Cómo se comunican Sails y Express?**
Por HTTP interno: `api/services/reportes.js` llama a `http://127.0.0.1:3001/reportes/...` con un token Bearer. Express solo escucha en `127.0.0.1`, así que desde internet no se puede llamar directamente.

**3. ¿Dónde está cada capa?**
- Presentación: `frontend/`.
- Negocio: `backend-sails/` y `backend-express/`.
- Datos: `database/`, con los scripts SQL y el cliente `mysql2`.

**4. ¿Por qué el frontend no usa React o Angular?**
No hacía falta compilar nada. Son módulos ES nativos más Bootstrap 5. El foco del proyecto es la arquitectura de tres capas, no un framework de interfaz.

### Base de datos

**5. ¿Por qué poner la lógica en procedimientos almacenados?**
Las reglas quedan junto a los datos y valen para cualquier cliente. Además, se ejecutan dentro de una transacción. Ejemplo: `sp_registrar_matricula` revisa el cupo con `SELECT … FOR UPDATE`, así que dos secretarias no pueden ocupar a la vez la última vacante.

**6. ¿Qué pasa si una regla falla dentro del procedimiento?**
Se ejecuta `SIGNAL SQLSTATE '45000'` con el texto `'SIN_VACANTES|La sección no tiene vacantes.'`. El handler hace `ROLLBACK` y Sails traduce el error en `errores.js` a HTTP 409 con `{ codigo, mensaje }`, que la interfaz muestra tal cual.

**7. ¿Cómo se calcula el promedio?**
`Σ (nota × peso) / 100`. Los pesos deben sumar 100 % para poder cerrar el acta. Con 11 o más, el estudiante queda APROBADO. Está en `sp_cerrar_acta` y en la vista `vw_promedios_matricula`.

**8. ¿Cómo evitan los prerrequisitos circulares?**
`sp_validar_prerrequisito` recorre la cadena con un CTE recursivo (`WITH RECURSIVE`). Si el curso aparece en su propia cadena, rechaza con `PRERREQUISITO_INVALIDO`.

**9. ¿Para qué sirven las vistas?**
Para consultar en phpMyAdmin o en reportes sin repetir los JOIN. Por ejemplo, `vw_secciones_detalle` ya calcula los matriculados, las vacantes y el horario legible.

### Validaciones y seguridad

**10. ¿Qué pasa si desactivo JavaScript o uso Postman?**
Se salta la primera capa, pero no las otras dos. Sails valida con Zod (400 `VALIDACION`, rechazando incluso campos que no existen) y MySQL tiene `CHECK`, `UNIQUE` y las reglas de los procedimientos.

**11. ¿Cómo evitan la inyección SQL?**
Nunca se concatena SQL con datos del usuario. Solo se ejecuta `CALL sp_x(?, ?, ?)` con parámetros (`database/client.js`). El nombre del procedimiento se valida con una expresión regular.

**12. ¿Cómo guardan las contraseñas?**
Con un hash **scrypt** con sal aleatoria (`api/services/claves.js`); no se pueden revertir. La sesión es un token aleatorio en una cookie `HttpOnly` (JavaScript no puede leerla), y la base solo guarda su SHA-256.

**13. ¿Qué impide que un docente edite notas de otro curso?**
La política `academico` le permite entrar al módulo, y `acceso.seccionEditable` verifica que la sección sea suya. Si no lo es, responde 403. La prueba de integración lo comprueba.

**14. ¿Y si alguien prueba muchas contraseñas?**
La cuenta se bloquea 15 minutos tras 5 intentos fallidos, y cada IP tiene un límite de intentos fallidos. Si el usuario no existe, se calcula igual un hash ficticio para no revelar qué cuentas existen.

### API y funcionamiento

**15. ¿Qué hace que la API sea REST?**
Recursos con sustantivos (`/api/matriculas`), verbos HTTP con significado (GET lee, POST crea, PUT reemplaza, DELETE borra), códigos de estado correctos (200, 201, 204, 400, 401, 403, 404 y 409) y JSON en ambos sentidos.

**16. ¿Por qué una matrícula no se edita con PUT?**
Porque en la realidad no se «edita» una matrícula: se registra o se retira (`POST /api/matriculas/:id/retiro`). Así queda la historia, y el retiro libera la vacante.

**17. ¿Cómo saben que todo funciona?**
`npm test` ejecuta 10 pruebas unitarias. `npm run test:integracion` recorre 14 bloques reales contra la API (CRUD, las reglas de matrícula, notas, cierre de acta, permisos por rol) y al final borra sus datos.

### Hosting

**18. ¿Cómo se despliega?**
En Railway, con el `Dockerfile`. `railway.json` ejecuta las migraciones antes de arrancar y verifica `/salud`. En un VPS se usa PM2 (`ecosystem.config.js`) o systemd, con Nginx y HTTPS (`deploy/`).

**19. ¿Y si el hosting solo tiene phpMyAdmin?**
Se importa `database/dist/aula_instalacion.sql`, que crea las tablas, las vistas y los procedimientos y registra las migraciones. Se genera con `npm run db:bundle`.

**20. ¿Qué mejorarías?**
- Notificaciones por correo al cerrar actas.
- Un horario semanal visual.
- Un límite de intentos compartido entre varios servidores (hoy está en memoria, así que se usa una sola instancia).
