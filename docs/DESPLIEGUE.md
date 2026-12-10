# Instalación y despliegue

| Escenario | Cuándo usarlo | Sección |
| --- | --- | --- |
| Local (Windows, Linux o macOS) | Desarrollo y exposición | [1](#1-instalación-local) |
| Base de datos por phpMyAdmin | El hosting no permite ejecutar `npm run db:migrate` | [2](#2-instalar-la-base-desde-phpmyadmin) |
| Railway (Docker) | URL pública HTTPS gratuita en minutos | [3](#3-railway) |
| VPS con PM2 o systemd + Nginx | Servidor propio de la institución | [4](#4-vps-ubuntu--debian) |

**Requisitos comunes:** Node.js 24 y MySQL 8.0 o superior. MariaDB no es compatible, porque el sistema usa `JSON_TABLE`, CTE recursivos y la colación `utf8mb4_0900_ai_ci`.

## 1. Instalación local

```sql
-- Como administrador de MySQL
CREATE DATABASE gestion_academica CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER 'aula'@'localhost' IDENTIFIED BY 'reemplaza_por_una_clave_segura';
GRANT ALL PRIVILEGES ON gestion_academica.* TO 'aula'@'localhost';
```

```powershell
Copy-Item .env.example .env     # completa DB_USER, DB_PASSWORD y DB_PORT
npm ci
npm run setup                   # migraciones + datos de demostración
npm start                       # http://127.0.0.1:3000
```

| Cuenta de demostración | Usuario | Contraseña |
| --- | --- | --- |
| Administrador | `admin` | `Admin#2026` |
| Secretaría | `secretaria` | `Secretaria#2026` |
| Docente | DNI `91234001` … `91234008` | `Docente#2026` |
| Estudiante | DNI `92345001` … `92345024` | `Alumno#2026` |

Para una instalación sin datos ficticios, define `ADMIN_USER` y `ADMIN_PASSWORD` en `.env` y ejecuta solo `npm run db:migrate`: la migración crea ese primer administrador. Si pierdes el acceso, `npm run db:admin` restablece la contraseña.

### Scripts disponibles

| Comando | Acción |
| --- | --- |
| `npm start` | Arranca Sails (`PORT`) y Express (`REPORT_PORT`, solo local) con un token interno compartido |
| `npm run db:migrate` | Aplica las migraciones pendientes (versionadas con suma de verificación) y crea el primer administrador |
| `npm run db:seed` | Carga los datos de demostración (idempotente) |
| `npm run setup` | `db:migrate` + `db:seed` |
| `npm run db:admin` | Crea o restablece una cuenta ADMIN desde `ADMIN_USER` y `ADMIN_PASSWORD` |
| `npm run db:bundle` | Regenera los instaladores SQL de `database/dist/` |
| `npm test` | Pruebas unitarias (no requieren base de datos) |
| `npm run test:integracion` | Prueba de extremo a extremo contra una instancia en ejecución |
| `npm run verificar` | Las dos pruebas anteriores, más la comprobación de que los instaladores SQL están al día |

### phpMyAdmin local (Windows + XAMPP)

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/start-phpmyadmin.ps1
```

Abre `http://127.0.0.1:8081` e ingresa con `DB_USER` y `DB_PASSWORD`. Qué conviene mirar:
- **Estructura** · 15 tablas de negocio. En **Diseñador** se ven las relaciones entre facultades, carreras, planes y la operación académica.
- **Vistas** · `vw_estudiantes_universidad`, `vw_cursos_universidad`, `vw_plan_estudios`, `vw_secciones_detalle` y las vistas de notas y matrículas.
- **Rutinas** · 94 procedimientos que pueden ejecutarse con sus parámetros.
- **SQL:** por ejemplo, `CALL sp_boleta_estudiante(1, 0);` o `SELECT * FROM vw_secciones_detalle;`.

## 2. Instalar la base desde phpMyAdmin

Útil en hostings compartidos (cPanel, Hostinger y similares) o cuando solo se tiene acceso web a MySQL.

1. Crea la base desde el panel del hosting, con la colación `utf8mb4_0900_ai_ci` si se puede elegir.
2. En phpMyAdmin, selecciona la base, abre **Importar** y sube `database/dist/aula_instalacion.sql`. Crea las tablas, las vistas y los procedimientos, y registra las migraciones.
3. *(Opcional)* Importa `database/dist/aula_datos_demo.sql` para tener datos y cuentas de demostración.

Para actualizar una instalación de Aula Enterprise 2.0 con datos, conserva un respaldo y ejecuta `npm run db:migrate` con la conexión de esa instalación. La migración 004 clasifica las filas previas. El instalador completo se importa en instalaciones nuevas.
4. Sin datos de demostración, genera un administrador en tu equipo e importa el archivo resultante, que no se versiona:

   ```powershell
   $env:ADMIN_USER='direccion'; $env:ADMIN_PASSWORD='Clave-Segura-2026'; npm run db:bundle
   # Importa database/dist/aula_admin.sql y luego bórralo.
   ```

Los instaladores no contienen `CREATE DATABASE` ni `USE`, así que funcionan con cualquier nombre de base. Como registran las migraciones, si después se ejecuta `npm run db:migrate` contra esa base, la reconoce como actualizada. Si cambias algún `.sql` de `database/`, ejecuta `npm run db:bundle`. `npm run verificar` falla si los instaladores quedaron desactualizados.

## 3. Railway

`Dockerfile` y `railway.json` ya están listos. Railway construye la imagen, ejecuta `node scripts/migrate.js` antes de cada despliegue y comprueba `/salud`.

1. Crea un proyecto con un servicio **MySQL** y un servicio web llamado **aula** (desde GitHub o con `railway up --service aula`).
2. Variables del servicio web:

   | Variable | Valor |
   | --- | --- |
   | `NODE_ENV` | `production` |
   | `HOST` | `0.0.0.0` |
   | `DATABASE_URL` | `${{MySQL.MYSQL_URL}}` |
   | `DB_ALLOW_PUBLIC_KEY_RETRIEVAL` | `true` (red privada de Railway) |
   | `ADMIN_USER`, `ADMIN_PASSWORD`, `ADMIN_EMAIL` | Primer administrador; la migración lo crea |

3. En **Settings → Networking → Generate Domain**, crea la URL HTTPS.
4. *(Demo pública opcional)* Carga los datos ficticios desde tu equipo usando la URL pública del MySQL de Railway:

   ```powershell
   $env:DATABASE_URL='<MYSQL_PUBLIC_URL de Railway>'; $env:NODE_ENV='production'; $env:ALLOW_DEMO_SEED='true'; npm run db:seed
   ```

5. Verifica: `$env:TEST_BASE_URL='https://tu-app.up.railway.app'; npm run test:integracion`. La prueba crea y borra sus propios datos.

En producción, la cookie de sesión es `__Host-aula` con el atributo `Secure`: **la aplicación debe servirse por HTTPS**, porque de lo contrario el navegador no guarda la sesión. Railway ya entrega HTTPS.

## 4. VPS (Ubuntu / Debian)

```bash
# Node 24 y MySQL 8
sudo apt install -y mysql-server nginx
curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash - && sudo apt install -y nodejs

# Código
sudo useradd --system --create-home --home-dir /opt/aula aula
sudo -u aula git clone <repositorio> /opt/aula && cd /opt/aula
sudo -u aula npm ci --omit=dev
sudo -u aula cp .env.example .env    # NODE_ENV=production, credenciales MySQL, ADMIN_*
sudo -u aula npm run db:migrate
```

**Opción A · PM2**

```bash
sudo npm install -g pm2
sudo -u aula pm2 start ecosystem.config.js
sudo -u aula pm2 save && sudo pm2 startup systemd -u aula --hp /opt/aula
```

**Opción B · systemd:** `deploy/aula.service` ejecuta las migraciones y luego arranca el sistema.

```bash
sudo cp deploy/aula.service /etc/systemd/system/ && sudo systemctl enable --now aula
```

**Nginx + HTTPS:** `deploy/nginx-aula.conf` redirige HTTP a HTTPS y publica solo el puerto 3000. Express (3001) queda interno.

```bash
sudo cp deploy/nginx-aula.conf /etc/nginx/sites-available/aula   # cambia el dominio
sudo ln -s /etc/nginx/sites-available/aula /etc/nginx/sites-enabled/
sudo certbot --nginx -d aula.midominio.edu && sudo nginx -t && sudo systemctl reload nginx
```

**Respaldo diario de la base** (crontab del usuario `aula`):

```bash
0 2 * * * mysqldump --single-transaction --routines gestion_academica | gzip > /opt/aula/respaldos/aula-$(date +\%F).sql.gz
```

## Variables de entorno

| Variable | Por defecto | Uso |
| --- | --- | --- |
| `NODE_ENV` | `development` | `production` activa la cookie `Secure`, la confianza en el proxy y bloquea los datos de demostración |
| `HOST` / `PORT` | `127.0.0.1` / `3000` | Dirección de Sails. En contenedores, `HOST=0.0.0.0` |
| `REPORT_PORT` | `3001` | Puerto interno de Express (siempre en `127.0.0.1`) |
| `DATABASE_URL` o `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` | — | Conexión MySQL |
| `DB_SSL`, `DB_SSL_CA` | — | TLS para un MySQL remoto por internet |
| `ADMIN_USER`, `ADMIN_PASSWORD`, `ADMIN_EMAIL` | — | Primer administrador (`db:migrate`) o recuperación (`db:admin`) |
| `ALLOW_DEMO_SEED` | — | `true` permite `db:seed` en producción |
| `REPORT_TOKEN` | aleatorio | Token Sails → Express. Solo hace falta definirlo si se arrancan los procesos por separado |

## Despliegue gratuito en Render + MySQL externo

1. Crea una base MySQL gratuita (Aiven o TiDB Cloud) y copia su URL `mysql://usuario:clave@host:puerto/base`.
2. En render.com: **New → Blueprint**, elige este repositorio y la rama `main`.
3. Al pedirlo, completa `DATABASE_URL`, `ADMIN_PASSWORD` (10 a 72 caracteres, con letras y números) y `ADMIN_EMAIL`.
4. Render construye la imagen, aplica las migraciones y crea el administrador `direccion`.
5. La dirección pública es `https://erp-academico.onrender.com` (HTTPS incluido). Con el plan gratuito el servicio se duerme tras unos 15 minutos sin uso y tarda cerca de un minuto en despertar.

No cargues los datos de demostración en producción: sus contraseñas están publicadas en el repositorio.
