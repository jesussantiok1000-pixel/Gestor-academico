# Aula · Gestión académica

Aplicación web para administrar **estudiantes, docentes, cursos y notas**. Incluye búsqueda, paginación, confirmación de borrado, un panel de indicadores y promedios por estudiante y curso.

## Qué problema resuelve

Aula reúne el registro académico en una sola base. El personal puede encontrar estudiantes por DNI, identificar docentes por especialidad, asignar responsables a los cursos y consultar calificaciones sin cruzar archivos manualmente. Las restricciones de MySQL evitan DNIs, correos o evaluaciones duplicadas y conservan las relaciones al borrar registros. El panel calcula los promedios y muestra la distribución de las notas para el seguimiento académico.

## Instalar en local

Requisitos: Node.js 24, npm y MySQL 8.4. Crea una base vacía y un usuario exclusivo del proyecto. Como administrador, ejecuta estas instrucciones en el cliente MySQL.

```sql
CREATE DATABASE gestion_academica CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER 'aula'@'localhost' IDENTIFIED BY 'reemplaza_por_una_clave_segura';
GRANT ALL PRIVILEGES ON gestion_academica.* TO 'aula'@'localhost';
```

Copia `.env.example` a `.env` y ajusta el puerto, el usuario y la clave de MySQL. Ejecuta desde la raíz del repositorio.

```powershell
Copy-Item .env.example .env
# Edita .env antes de ejecutar los siguientes comandos.
npm ci
npm run db:migrate
npm run db:seed
npm start
```

Abre [Aula en local](http://127.0.0.1:3000). La carga de datos ficticios es opcional y puede repetirse. En desarrollo, Sails y el servicio Express escuchan en la interfaz de bucle local. `npm start` ejecuta ambos en procesos separados y genera un token interno. Para arrancarlos individualmente, define el mismo `REPORT_TOKEN` de 24 caracteres o más en ambos y ejecuta `npm run start:reportes` y `npm run start:api` en terminales distintas.

La migración registra versiones y sumas de verificación. Si necesitas importar con un cliente MySQL, selecciona la base y ejecuta, en orden, `database/gestion_academica.sql`, `database/procedimientos.sql` y `database/002_busqueda.sql`. Para gestionar instalaciones posteriores con versiones, usa `npm run db:migrate` desde el inicio.

## Administrar MySQL con phpMyAdmin

En Windows con XAMPP puedes abrir una instancia local de phpMyAdmin configurada para la base de Aula. El script usa PHP y phpMyAdmin de XAMPP y prepara la configuración en la carpeta `.runtime` del proyecto.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-phpmyadmin.ps1
```

Abre [phpMyAdmin de Aula](http://127.0.0.1:8081) e inicia sesión con `DB_USER` y `DB_PASSWORD` de `.env`. El puerto de MySQL se lee de `DB_PORT`. En el equipo de desarrollo es `13306`. Puedes revisar las tablas, ejecutar SQL y consultar las rutinas de la base. Si XAMPP está en otra carpeta, pasa `-XamppRoot` con su ruta.

## Arquitectura

```mermaid
flowchart LR
    P["Presentación · HTML5, Bootstrap 5 y JavaScript"]
    subgraph N["Lógica de negocio"]
        S["Sails.js · API REST y CRUD"]
        E["Express.js · Reportes"]
        S -->|"HTTP + JSON interno"| E
    end
    D["Datos · MySQL 8.4 y procedimientos almacenados"]
    P -->|"HTTPS + JSON"| S
    S -->|"CALL parametrizado"| D
    E -->|"CALL parametrizado"| D
```

| Capa | Código | Responsabilidad |
| --- | --- | --- |
| Presentación | `frontend/` | Formularios, validación JavaScript, tablas y navegación responsive |
| Negocio | `backend-sails/` | Rutas, controladores MVC, esquemas de entrada, servicios y manejo de errores |
| Negocio | `backend-express/` | API interna para totales, distribución de notas y promedios |
| Datos | `database/` | Tablas, restricciones, procedimientos y cliente MySQL compartido |

Los cursos referencian a un docente y las notas referencian a un estudiante y un curso. Una evaluación solo puede registrarse una vez por pareja de estudiante y curso. La nota admite de 0 a 20 con dos decimales. El promedio general usa todas las evaluaciones individuales, y el promedio por curso usa solamente las evaluaciones de ese curso. MySQL protege las relaciones y evita borrar registros asociados.

Para comprobar la instalación de Sails ejecuta `npm exec -- sails --version`. La búsqueda `GET /api/estudiantes?q=Rivera` entra por `backend-sails/config/routes.js`, recibe los filtros en el controlador y llama al servicio de registros. Este ejecuta `sp_listar_estudiantes` con parámetros mediante el cliente `mysql2`. La acción **Consultar** de cada tabla usa el endpoint de detalle y su procedimiento correspondiente.

## API REST

Las colecciones disponibles son `estudiantes`, `docentes`, `cursos` y `notas`.

| Método y ruta | Resultado |
| --- | --- |
| `GET /api/{coleccion}?q=texto&pagina=1&limite=10` | Lista paginada con búsqueda |
| `GET /api/{coleccion}/{id}` | Detalle |
| `POST /api/{coleccion}` | Creación con respuesta 201 |
| `PUT /api/{coleccion}/{id}` | Actualización de un registro completo |
| `DELETE /api/{coleccion}/{id}` | Borrado con respuesta 204 |
| `GET /api/opciones/{estudiantes,docentes,cursos}` | Opciones para campos relacionados |
| `GET /api/dashboard` | Totales y distribución de calificaciones a través de Express |
| `GET /api/notas/promedios/{idEstudiante}` | Promedios general y por curso a través de Express |
| `GET /salud` | Disponibilidad de Sails, Express y MySQL |

Los resultados usan `datos` y, cuando corresponde, `paginacion`. Los errores devuelven `error.codigo`, `error.mensaje` y los campos inválidos cuando están disponibles. Para crear o actualizar, envía `Content-Type: application/json`. Los identificadores relacionados, créditos y calificaciones se envían como números. El DNI se envía como texto para conservar los ceros iniciales.

## Verificar y exponer

Con MySQL y Aula en ejecución, ejecuta `npm test` y `npm run test:integracion`. La integración crea registros ficticios temporales, realiza el CRUD completo y contrasta los resultados con los reportes. Para una instalación publicada, configura `TEST_BASE_URL` y las credenciales de administración en variables de entorno antes de repetir la prueba. Ejecútala en una base de demostración.

Durante la exposición, registra un docente y asígnale un curso. Registra un estudiante y dos evaluaciones. Abre **Promedios** en el módulo **Notas**, contrasta el cálculo con el panel y muestra las respuestas JSON en la red del navegador. En MySQL puedes comprobar la capa de datos con estas consultas.

```sql
SHOW PROCEDURE STATUS WHERE Db = DATABASE();
CALL sp_listar_estudiantes('', 10, 0);
CALL sp_resumen_academico();
```

## Publicar en Railway

Railway aloja el contenedor Node.js y un servicio MySQL con volumen persistente. En el servicio web, Railway crea un subdominio `*.up.railway.app` con HTTPS. El plan Free ofrece 1 USD mensual de uso. El servicio puede dormir por inactividad y se detiene cuando se agota el crédito. Consulta las condiciones del proveedor. [Plan Free de Railway](https://docs.railway.com/pricing/free-plan)

1. Crea un proyecto, añade un servicio **MySQL** y un servicio web llamado **aula**. Mantén MySQL accesible por la red privada del proyecto. [MySQL en Railway](https://docs.railway.com/databases/mysql)
2. En el servicio web configura las variables de la tabla. Si el servicio de base de datos tiene otro nombre, ajusta la referencia a `MySQL`.
3. Conecta el código al servicio web o inicia sesión con `railway login`, enlaza el proyecto con `railway link` y ejecuta `railway up --service aula`. El `Dockerfile` instala el lockfile. `railway.json` aplica las migraciones antes de arrancar y verifica `/salud`. [Despliegue por CLI](https://docs.railway.com/cli/deploying)
4. En **Settings → Networking → Generate Domain**, genera el subdominio y abre la URL HTTPS. El navegador pedirá las credenciales de administración. Ejecuta la prueba de integración contra esa URL. [Dominios en Railway](https://docs.railway.com/networking/domains/working-with-domains)

| Variable del servicio web | Valor |
| --- | --- |
| `NODE_ENV` | `production` |
| `HOST` | `0.0.0.0` |
| `DATABASE_URL` | `${{MySQL.MYSQL_URL}}` |
| `DB_ALLOW_PUBLIC_KEY_RETRIEVAL` | `true` para la red privada del MySQL de Railway |
| `ADMIN_USER` | Usuario de la cuenta administradora de Aula |
| `ADMIN_PASSWORD` | Clave aleatoria de al menos 16 caracteres |

Railway administra `PORT`. Express usa el puerto interno 3001, accesible únicamente desde el contenedor web. Si conectas otro proveedor MySQL por internet, usa TLS con `DB_SSL=true` y suministra `DB_SSL_CA` cuando el proveedor requiera su propia CA.

## Versiones

- `v0.1.0` · Esquema relacional y procedimientos iniciales.
- `v0.2.0` · Backend Sails, servicio Express y flujo CRUD con interfaz responsive.
- `v1.0.0` · Verificación de integración y configuración de despliegue.
- `v1.1.0` · Consulta individual desde la interfaz y acceso local de administración con phpMyAdmin.
