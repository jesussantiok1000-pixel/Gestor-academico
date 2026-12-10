# Guion de la exposición · Aula Enterprise (14 minutos)

La columna **Muestro** indica qué hay en pantalla y la columna **Digo** es el texto sugerido. No hace falta leerlo: basta con dominar la idea de cada bloque. Las diapositivas están en `diapositivas.md` y los pasos de la demo en `demo.md`.

| Min | Bloque | Muestro | Digo (idea clave) |
| --- | --- | --- | --- |
| 0:00–1:00 | **Problema** | Diapositivas 1–2 | «En un instituto, la matrícula y las notas suelen vivir en hojas de cálculo. Nadie impide matricular a alguien en una sección llena ni modificar una nota después del cierre. Aula Enterprise resuelve eso: es un sistema académico institucional con reglas que el propio sistema hace cumplir.» |
| 1:00–2:30 | **Arquitectura de 3 capas** | Diapositiva 3 (diagrama) | «Presentación: HTML, Bootstrap y JavaScript. Negocio: Sails.js es la API principal y Express.js el servicio de reportes. Datos: MySQL con procedimientos almacenados. El navegador nunca habla con MySQL: todo pasa por Sails, y Sails solo ejecuta `CALL` con parámetros.» |
| 2:30–3:30 | **Organización del código** | VS Code: árbol de carpetas | «`frontend/`, `backend-sails/`, `backend-express/` y `database/`, como pide el proyecto. En Sails: `config/routes.js` define la URL, `config/policies.js` quién puede usarla y `api/controllers/` qué hace. Express separa rutas, controladores, servicios y vistas.» |
| 3:30–5:00 | **Base de datos** | Diapositivas 4–5 y phpMyAdmin (Diseñador) | «12 tablas, 4 vistas y 74 procedimientos. Las reglas académicas están aquí: si mañana se conecta una app móvil, las reglas siguen valiendo. Ejemplo: `sp_registrar_matricula` valida seis reglas dentro de una transacción.» |
| 5:00–6:00 | **Validaciones (3 niveles)** | Diapositiva 7 | «Primero el navegador (`validaciones.js`), para dar respuesta inmediata. Luego Sails con Zod, porque el navegador se puede manipular. Por último MySQL, con `CHECK`, claves únicas y `SIGNAL`. Cada nivel protege al siguiente.» |
| 6:00–11:00 | **Demo en vivo** | `demo.md`, pasos 1–8 | Ver el guion de la demo. Narra *qué regla* se está probando, no qué botón presionas. |
| 11:00–12:00 | **API REST** | Diapositiva 9 y la pestaña Red del navegador | «Cada pantalla consume JSON: `POST /api/matriculas` responde 201 si todo va bien y 409 con el código de la regla si no. GET lista, GET por id, POST, PUT y DELETE, con 64 rutas en total.» |
| 12:00–13:00 | **Hosting** | Diapositiva 11 y la URL pública | «El proyecto se despliega con Docker en Railway: migra la base, verifica `/salud` y entrega HTTPS. También incluye PM2 y Nginx para un VPS, y un instalador SQL para phpMyAdmin.» |
| 13:00–14:00 | **Cierre** | Diapositiva 13 | «Se pedían 4 CRUD: el sistema tiene 8, con roles, auditoría y pruebas automáticas que verifican el CRUD, las reglas y los permisos. Gracias.» → preguntas |

## Frases puente (para no quedarte en blanco)

- De la arquitectura a la base de datos: «Bajemos a la capa donde viven las reglas.»
- De la base de datos a la demo: «Ahora veamos esas reglas funcionando.»
- Si algo falla en la demo: «Justamente por eso existe el plan B», y pasa a la sección «Plan B» de `demo.md`.

## Tiempos de control

- **Minuto 6:** debes estar iniciando la demo. Si vas tarde, salta el paso 2 de la demo (CRUD de docentes).
- **Minuto 11:** debes estar cerrando la demo. Si vas tarde, omite la auditoría (paso 8).
