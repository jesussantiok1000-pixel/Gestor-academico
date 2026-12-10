-- Aula Enterprise · instalación completa de la base de datos (MySQL 8.0+).
-- Generado por scripts/exportar-sql.js a partir de database/*.sql. No editar a mano.
-- Importa este archivo sobre una base vacía (phpMyAdmin → Importar, o mysql < archivo).
-- Luego, opcionalmente, aula_datos_demo.sql para cargar datos de demostración.

SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS schema_migrations (
  version VARCHAR(100) PRIMARY KEY,
  checksum CHAR(64) NOT NULL,
  applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ============================================================================
-- 001_initial_schema · gestion_academica.sql
-- ============================================================================

CREATE TABLE IF NOT EXISTS estudiantes (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  dni CHAR(8) NOT NULL UNIQUE,
  nombres VARCHAR(100) NOT NULL,
  apellidos VARCHAR(100) NOT NULL,
  correo VARCHAR(150) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS docentes (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  dni CHAR(8) NOT NULL UNIQUE,
  nombres VARCHAR(100) NOT NULL,
  apellidos VARCHAR(100) NOT NULL,
  correo VARCHAR(150) NOT NULL UNIQUE,
  especialidad VARCHAR(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS cursos (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(16) NOT NULL UNIQUE,
  nombre VARCHAR(100) NOT NULL,
  creditos TINYINT UNSIGNED NOT NULL,
  docente_id INT UNSIGNED NOT NULL,
  CONSTRAINT ck_cursos_creditos CHECK (creditos BETWEEN 1 AND 12),
  CONSTRAINT fk_cursos_docente FOREIGN KEY (docente_id) REFERENCES docentes(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS notas (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  estudiante_id INT UNSIGNED NOT NULL,
  curso_id INT UNSIGNED NOT NULL,
  evaluacion VARCHAR(80) NOT NULL,
  calificacion DECIMAL(4,2) NOT NULL,
  CONSTRAINT ck_notas_calificacion CHECK (calificacion BETWEEN 0 AND 20),
  CONSTRAINT uq_notas_evaluacion UNIQUE (estudiante_id, curso_id, evaluacion),
  CONSTRAINT fk_notas_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON DELETE RESTRICT,
  CONSTRAINT fk_notas_curso FOREIGN KEY (curso_id) REFERENCES cursos(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ============================================================================
-- 001_initial_schema · procedimientos.sql
-- ============================================================================

-- Migración inicial. Ejecutar sobre la base de datos seleccionada.

DELIMITER $$

-- Estudiantes

DROP PROCEDURE IF EXISTS sp_listar_estudiantes$$
CREATE PROCEDURE sp_listar_estudiantes(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT e.* FROM estudiantes e
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', e.dni, e.nombres, e.apellidos)) > 0
  ORDER BY e.apellidos, e.nombres, e.id ASC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM estudiantes e
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', e.dni, e.nombres, e.apellidos)) > 0;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_consultar_estudiante$$
CREATE PROCEDURE sp_consultar_estudiante(IN p_id INT UNSIGNED)
BEGIN
  SELECT e.* FROM estudiantes e
  WHERE e.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_estudiante$$
CREATE PROCEDURE sp_registrar_estudiante(IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  INSERT INTO estudiantes (dni, nombres, apellidos, correo)
  VALUES (p_dni, p_nombres, p_apellidos, p_correo);

  SELECT e.* FROM estudiantes e
  WHERE e.id = LAST_INSERT_ID();
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_estudiante$$
CREATE PROCEDURE sp_actualizar_estudiante(IN p_id INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  UPDATE estudiantes
  SET dni = p_dni,
      nombres = p_nombres,
      apellidos = p_apellidos,
      correo = p_correo
  WHERE id = p_id;

  SELECT e.* FROM estudiantes e
  WHERE e.id = p_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_estudiante$$
CREATE PROCEDURE sp_eliminar_estudiante(IN p_id INT UNSIGNED)
BEGIN
  DELETE FROM estudiantes WHERE id = p_id;
  SELECT ROW_COUNT() AS eliminados;
END$$

DROP PROCEDURE IF EXISTS sp_opciones_estudiantes$$
CREATE PROCEDURE sp_opciones_estudiantes()
BEGIN
  SELECT id, CONCAT_WS(' ', nombres, apellidos) AS etiqueta
  FROM estudiantes
  ORDER BY apellidos, nombres, id;
END$$

-- Docentes

DROP PROCEDURE IF EXISTS sp_listar_docentes$$
CREATE PROCEDURE sp_listar_docentes(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT d.* FROM docentes d
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', d.dni, d.nombres, d.apellidos, d.especialidad)) > 0
  ORDER BY d.apellidos, d.nombres, d.id ASC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM docentes d
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', d.dni, d.nombres, d.apellidos, d.especialidad)) > 0;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_consultar_docente$$
CREATE PROCEDURE sp_consultar_docente(IN p_id INT UNSIGNED)
BEGIN
  SELECT d.* FROM docentes d
  WHERE d.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_docente$$
CREATE PROCEDURE sp_registrar_docente(IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150), IN p_especialidad VARCHAR(100))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  INSERT INTO docentes (dni, nombres, apellidos, correo, especialidad)
  VALUES (p_dni, p_nombres, p_apellidos, p_correo, p_especialidad);

  SELECT d.* FROM docentes d
  WHERE d.id = LAST_INSERT_ID();
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_docente$$
CREATE PROCEDURE sp_actualizar_docente(IN p_id INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150), IN p_especialidad VARCHAR(100))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  UPDATE docentes
  SET dni = p_dni,
      nombres = p_nombres,
      apellidos = p_apellidos,
      correo = p_correo,
      especialidad = p_especialidad
  WHERE id = p_id;

  SELECT d.* FROM docentes d
  WHERE d.id = p_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_docente$$
CREATE PROCEDURE sp_eliminar_docente(IN p_id INT UNSIGNED)
BEGIN
  DELETE FROM docentes WHERE id = p_id;
  SELECT ROW_COUNT() AS eliminados;
END$$

DROP PROCEDURE IF EXISTS sp_opciones_docentes$$
CREATE PROCEDURE sp_opciones_docentes()
BEGIN
  SELECT id, CONCAT_WS(' ', nombres, apellidos) AS etiqueta
  FROM docentes
  ORDER BY apellidos, nombres, id;
END$$

-- Cursos

DROP PROCEDURE IF EXISTS sp_listar_cursos$$
CREATE PROCEDURE sp_listar_cursos(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT c.*, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', c.codigo, c.nombre, d.nombres, d.apellidos)) > 0
  ORDER BY c.nombre, c.id ASC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', c.codigo, c.nombre, d.nombres, d.apellidos)) > 0;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_consultar_curso$$
CREATE PROCEDURE sp_consultar_curso(IN p_id INT UNSIGNED)
BEGIN
  SELECT c.*, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  WHERE c.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_curso$$
CREATE PROCEDURE sp_registrar_curso(IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(100), IN p_creditos TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  INSERT INTO cursos (codigo, nombre, creditos, docente_id)
  VALUES (p_codigo, p_nombre, p_creditos, p_docente_id);

  SELECT c.*, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  WHERE c.id = LAST_INSERT_ID();
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_curso$$
CREATE PROCEDURE sp_actualizar_curso(IN p_id INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(100), IN p_creditos TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  UPDATE cursos
  SET codigo = p_codigo,
      nombre = p_nombre,
      creditos = p_creditos,
      docente_id = p_docente_id
  WHERE id = p_id;

  SELECT c.*, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  WHERE c.id = p_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_curso$$
CREATE PROCEDURE sp_eliminar_curso(IN p_id INT UNSIGNED)
BEGIN
  DELETE FROM cursos WHERE id = p_id;
  SELECT ROW_COUNT() AS eliminados;
END$$

DROP PROCEDURE IF EXISTS sp_opciones_cursos$$
CREATE PROCEDURE sp_opciones_cursos()
BEGIN
  SELECT id, CONCAT(codigo, ' · ', nombre) AS etiqueta
  FROM cursos
  ORDER BY nombre, codigo, id;
END$$

-- Notas

DROP PROCEDURE IF EXISTS sp_listar_notas$$
CREATE PROCEDURE sp_listar_notas(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT n.*, CONCAT_WS(' ', e.nombres, e.apellidos) AS estudiante, c.nombre AS curso FROM notas n
  JOIN estudiantes e ON e.id = n.estudiante_id
  JOIN cursos c ON c.id = n.curso_id
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', e.dni, e.nombres, e.apellidos, c.nombre, n.evaluacion)) > 0
  ORDER BY n.id DESC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM notas n
  JOIN estudiantes e ON e.id = n.estudiante_id
  JOIN cursos c ON c.id = n.curso_id
  WHERE p_busqueda = '' OR LOCATE(p_busqueda, CONCAT_WS(' ', e.dni, e.nombres, e.apellidos, c.nombre, n.evaluacion)) > 0;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_consultar_nota$$
CREATE PROCEDURE sp_consultar_nota(IN p_id INT UNSIGNED)
BEGIN
  SELECT n.*, CONCAT_WS(' ', e.nombres, e.apellidos) AS estudiante, c.nombre AS curso FROM notas n
  JOIN estudiantes e ON e.id = n.estudiante_id
  JOIN cursos c ON c.id = n.curso_id
  WHERE n.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_nota$$
CREATE PROCEDURE sp_registrar_nota(IN p_estudiante_id INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_evaluacion VARCHAR(80), IN p_calificacion DECIMAL(4,2))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  INSERT INTO notas (estudiante_id, curso_id, evaluacion, calificacion)
  VALUES (p_estudiante_id, p_curso_id, p_evaluacion, p_calificacion);

  SELECT n.*, CONCAT_WS(' ', e.nombres, e.apellidos) AS estudiante, c.nombre AS curso FROM notas n
  JOIN estudiantes e ON e.id = n.estudiante_id
  JOIN cursos c ON c.id = n.curso_id
  WHERE n.id = LAST_INSERT_ID();
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_nota$$
CREATE PROCEDURE sp_actualizar_nota(IN p_id INT UNSIGNED, IN p_estudiante_id INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_evaluacion VARCHAR(80), IN p_calificacion DECIMAL(4,2))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  UPDATE notas
  SET estudiante_id = p_estudiante_id,
      curso_id = p_curso_id,
      evaluacion = p_evaluacion,
      calificacion = p_calificacion
  WHERE id = p_id;

  SELECT n.*, CONCAT_WS(' ', e.nombres, e.apellidos) AS estudiante, c.nombre AS curso FROM notas n
  JOIN estudiantes e ON e.id = n.estudiante_id
  JOIN cursos c ON c.id = n.curso_id
  WHERE n.id = p_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_nota$$
CREATE PROCEDURE sp_eliminar_nota(IN p_id INT UNSIGNED)
BEGIN
  DELETE FROM notas WHERE id = p_id;
  SELECT ROW_COUNT() AS eliminados;
END$$

DROP PROCEDURE IF EXISTS sp_resumen_academico$$
CREATE PROCEDURE sp_resumen_academico()
BEGIN
  SELECT
    (SELECT COUNT(*) FROM estudiantes) AS estudiantes,
    (SELECT COUNT(*) FROM docentes) AS docentes,
    (SELECT COUNT(*) FROM cursos) AS cursos,
    COUNT(*) AS notas,
    ROUND(AVG(calificacion), 2) AS promedio,
    COUNT(CASE WHEN calificacion < 11 THEN 1 END) AS en_riesgo,
    COUNT(CASE WHEN calificacion >= 11 AND calificacion < 14 THEN 1 END) AS suficiente,
    COUNT(CASE WHEN calificacion >= 14 AND calificacion < 17 THEN 1 END) AS bueno,
    COUNT(CASE WHEN calificacion >= 17 THEN 1 END) AS destacado
  FROM notas;
END$$

DROP PROCEDURE IF EXISTS sp_promedios_notas$$
CREATE PROCEDURE sp_promedios_notas(IN p_estudiante_id INT UNSIGNED)
BEGIN
  SELECT c.id AS curso_id, c.nombre AS curso, COUNT(*) AS evaluaciones,
    ROUND(AVG(n.calificacion), 2) AS promedio
  FROM notas n
  JOIN cursos c ON c.id = n.curso_id
  WHERE n.estudiante_id = p_estudiante_id
  GROUP BY c.id, c.nombre
  ORDER BY c.nombre, c.id;

  SELECT COUNT(*) AS evaluaciones, ROUND(AVG(calificacion), 2) AS promedio
  FROM notas WHERE estudiante_id = p_estudiante_id;
END$$

DELIMITER ;

INSERT INTO schema_migrations (version, checksum) VALUES ('001_initial_schema', '018ce5d0df06e75e922118adb4118fb870662fb3ffe4803892bb3b7fe9a36cb3');

-- ============================================================================
-- 002_busqueda · 002_busqueda.sql
-- ============================================================================

-- Búsqueda parcial sin distinción de tildes; los comodines se tratan como texto.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_listar_estudiantes$$
CREATE PROCEDURE sp_listar_estudiantes(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT e.* FROM estudiantes e
  WHERE p_busqueda = '' OR CONCAT_WS(' ', e.dni, e.nombres, e.apellidos) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!'
  ORDER BY e.apellidos, e.nombres, e.id ASC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM estudiantes e
  WHERE p_busqueda = '' OR CONCAT_WS(' ', e.dni, e.nombres, e.apellidos) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!';
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_listar_docentes$$
CREATE PROCEDURE sp_listar_docentes(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT d.* FROM docentes d
  WHERE p_busqueda = '' OR CONCAT_WS(' ', d.dni, d.nombres, d.apellidos, d.especialidad) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!'
  ORDER BY d.apellidos, d.nombres, d.id ASC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM docentes d
  WHERE p_busqueda = '' OR CONCAT_WS(' ', d.dni, d.nombres, d.apellidos, d.especialidad) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!';
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_listar_cursos$$
CREATE PROCEDURE sp_listar_cursos(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT c.*, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', c.codigo, c.nombre, d.nombres, d.apellidos) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!'
  ORDER BY c.nombre, c.id ASC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', c.codigo, c.nombre, d.nombres, d.apellidos) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!';
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_listar_notas$$
CREATE PROCEDURE sp_listar_notas(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT n.*, CONCAT_WS(' ', e.nombres, e.apellidos) AS estudiante, c.nombre AS curso FROM notas n
  JOIN estudiantes e ON e.id = n.estudiante_id
  JOIN cursos c ON c.id = n.curso_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', e.dni, e.nombres, e.apellidos, c.nombre, n.evaluacion) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!'
  ORDER BY n.id DESC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM notas n
  JOIN estudiantes e ON e.id = n.estudiante_id
  JOIN cursos c ON c.id = n.curso_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', e.dni, e.nombres, e.apellidos, c.nombre, n.evaluacion) LIKE CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%') ESCAPE '!';
  COMMIT;
END$$

DELIMITER ;

INSERT INTO schema_migrations (version, checksum) VALUES ('002_busqueda', '23f3951f51217b065d070af1c61164e7f58833639b384925df203ac88b5c3c75');

-- ============================================================================
-- 003_enterprise · 003_enterprise_esquema.sql
-- ============================================================================

-- Aula Enterprise · esquema institucional.
-- Añade seguridad (roles, usuarios, sesiones), periodos, secciones con horario y cupo,
-- matrículas, evaluaciones ponderadas, notas por evaluación y auditoría.
-- Las notas de la versión 1 se trasladan al nuevo modelo sin pérdida de datos.

ALTER TABLE estudiantes
  ADD COLUMN creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de registro',
  ADD COLUMN actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Última modificación',
  COMMENT = 'Estudiantes de la institución';

ALTER TABLE docentes
  ADD COLUMN creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de registro',
  ADD COLUMN actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Última modificación',
  COMMENT = 'Plana docente';

ALTER TABLE cursos
  ADD COLUMN prerrequisito_id INT UNSIGNED NULL COMMENT 'Curso que debe aprobarse antes' AFTER docente_id,
  ADD COLUMN creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de registro',
  ADD COLUMN actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Última modificación',
  ADD CONSTRAINT fk_cursos_prerrequisito FOREIGN KEY (prerrequisito_id) REFERENCES cursos(id) ON DELETE RESTRICT,
  MODIFY docente_id INT UNSIGNED NOT NULL COMMENT 'Docente coordinador del curso',
  COMMENT = 'Catálogo de cursos (plan de estudios)';

CREATE TABLE roles (
  id TINYINT UNSIGNED PRIMARY KEY,
  codigo VARCHAR(20) NOT NULL UNIQUE,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(200) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Roles de acceso al sistema';

INSERT INTO roles (id, codigo, nombre, descripcion) VALUES
  (1, 'ADMIN', 'Administrador', 'Control total: usuarios, periodos, actas y auditoría.'),
  (2, 'SECRETARIA', 'Secretaría académica', 'Registro de estudiantes, docentes, cursos, secciones y matrículas.'),
  (3, 'DOCENTE', 'Docente', 'Registro de notas y cierre de actas de sus secciones.'),
  (4, 'ESTUDIANTE', 'Estudiante', 'Consulta de matrícula, notas y boleta propias.');

CREATE TABLE usuarios (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario VARCHAR(40) NOT NULL UNIQUE COMMENT 'Nombre de inicio de sesión',
  nombre VARCHAR(120) NOT NULL COMMENT 'Nombre visible',
  correo VARCHAR(150) NOT NULL UNIQUE,
  clave_hash VARCHAR(255) NOT NULL COMMENT 'scrypt$N$r$p$sal$hash; nunca la contraseña',
  rol_id TINYINT UNSIGNED NOT NULL,
  docente_id INT UNSIGNED NULL UNIQUE COMMENT 'Obligatorio para el rol DOCENTE',
  estudiante_id INT UNSIGNED NULL UNIQUE COMMENT 'Obligatorio para el rol ESTUDIANTE',
  activo TINYINT(1) NOT NULL DEFAULT 1,
  intentos_fallidos TINYINT UNSIGNED NOT NULL DEFAULT 0,
  bloqueado_hasta DATETIME NULL COMMENT 'UTC; bloqueo temporal tras 5 intentos fallidos',
  ultimo_acceso DATETIME NULL COMMENT 'UTC',
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT ck_usuarios_vinculo CHECK (
    (rol_id IN (1, 2) AND docente_id IS NULL AND estudiante_id IS NULL)
    OR (rol_id = 3 AND docente_id IS NOT NULL AND estudiante_id IS NULL)
    OR (rol_id = 4 AND estudiante_id IS NOT NULL AND docente_id IS NULL)
  ),
  CONSTRAINT fk_usuarios_rol FOREIGN KEY (rol_id) REFERENCES roles(id) ON DELETE RESTRICT,
  CONSTRAINT fk_usuarios_docente FOREIGN KEY (docente_id) REFERENCES docentes(id) ON DELETE RESTRICT,
  CONSTRAINT fk_usuarios_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Cuentas de acceso';

CREATE TABLE sesiones (
  token_hash CHAR(64) PRIMARY KEY COMMENT 'SHA-256 del token; el token real solo vive en la cookie',
  usuario_id INT UNSIGNED NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT (UTC_TIMESTAMP()),
  expira_en DATETIME NOT NULL COMMENT 'UTC',
  ip VARCHAR(45) NULL,
  agente VARCHAR(255) NULL,
  INDEX ix_sesiones_usuario (usuario_id),
  INDEX ix_sesiones_expira (expira_en),
  CONSTRAINT fk_sesiones_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Sesiones activas del servidor';

CREATE TABLE periodos (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(10) NOT NULL UNIQUE COMMENT 'Ejemplo: 2026-II',
  nombre VARCHAR(60) NOT NULL,
  fecha_inicio DATE NOT NULL,
  fecha_fin DATE NOT NULL,
  estado ENUM('PLANIFICADO', 'ABIERTO', 'CERRADO') NOT NULL DEFAULT 'PLANIFICADO' COMMENT 'La matrícula solo procede en periodos ABIERTO',
  max_creditos TINYINT UNSIGNED NOT NULL DEFAULT 22 COMMENT 'Tope de créditos por estudiante',
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT ck_periodos_fechas CHECK (fecha_fin > fecha_inicio),
  CONSTRAINT ck_periodos_creditos CHECK (max_creditos BETWEEN 1 AND 40)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Periodos académicos';

CREATE TABLE secciones (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  curso_id INT UNSIGNED NOT NULL,
  periodo_id INT UNSIGNED NOT NULL,
  codigo VARCHAR(4) NOT NULL COMMENT 'Ejemplo: A, B',
  docente_id INT UNSIGNED NOT NULL COMMENT 'Docente que dicta la sección',
  aula VARCHAR(30) NOT NULL,
  dia TINYINT UNSIGNED NOT NULL COMMENT '1 = lunes … 6 = sábado',
  hora_inicio TIME NOT NULL,
  hora_fin TIME NOT NULL,
  cupo SMALLINT UNSIGNED NOT NULL,
  acta_cerrada_en DATETIME NULL COMMENT 'UTC; con acta cerrada las notas quedan bloqueadas',
  acta_cerrada_por INT UNSIGNED NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_secciones_curso_periodo UNIQUE (curso_id, periodo_id, codigo),
  CONSTRAINT ck_secciones_dia CHECK (dia BETWEEN 1 AND 6),
  CONSTRAINT ck_secciones_horas CHECK (hora_fin > hora_inicio),
  CONSTRAINT ck_secciones_cupo CHECK (cupo BETWEEN 1 AND 200),
  INDEX ix_secciones_horario (periodo_id, dia, hora_inicio),
  CONSTRAINT fk_secciones_curso FOREIGN KEY (curso_id) REFERENCES cursos(id) ON DELETE RESTRICT,
  CONSTRAINT fk_secciones_periodo FOREIGN KEY (periodo_id) REFERENCES periodos(id) ON DELETE RESTRICT,
  CONSTRAINT fk_secciones_docente FOREIGN KEY (docente_id) REFERENCES docentes(id) ON DELETE RESTRICT,
  CONSTRAINT fk_secciones_cierre FOREIGN KEY (acta_cerrada_por) REFERENCES usuarios(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Oferta de un curso en un periodo';

CREATE TABLE matriculas (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  estudiante_id INT UNSIGNED NOT NULL,
  seccion_id INT UNSIGNED NOT NULL,
  estado ENUM('MATRICULADO', 'RETIRADO', 'APROBADO', 'DESAPROBADO') NOT NULL DEFAULT 'MATRICULADO',
  promedio_final DECIMAL(4,2) NULL COMMENT 'Se fija al cerrar el acta',
  matriculado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  retirado_en DATETIME NULL,
  CONSTRAINT uq_matriculas_estudiante_seccion UNIQUE (estudiante_id, seccion_id),
  CONSTRAINT ck_matriculas_promedio CHECK (promedio_final IS NULL OR promedio_final BETWEEN 0 AND 20),
  INDEX ix_matriculas_seccion (seccion_id, estado),
  CONSTRAINT fk_matriculas_estudiante FOREIGN KEY (estudiante_id) REFERENCES estudiantes(id) ON DELETE RESTRICT,
  CONSTRAINT fk_matriculas_seccion FOREIGN KEY (seccion_id) REFERENCES secciones(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Inscripción de un estudiante en una sección';

CREATE TABLE evaluaciones (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  seccion_id INT UNSIGNED NOT NULL,
  nombre VARCHAR(80) NOT NULL COMMENT 'Ejemplo: Examen parcial',
  peso DECIMAL(5,2) NOT NULL COMMENT 'Porcentaje; los pesos de una sección suman 100',
  orden TINYINT UNSIGNED NOT NULL DEFAULT 1,
  CONSTRAINT uq_evaluaciones_nombre UNIQUE (seccion_id, nombre),
  CONSTRAINT ck_evaluaciones_peso CHECK (peso > 0 AND peso <= 100),
  CONSTRAINT fk_evaluaciones_seccion FOREIGN KEY (seccion_id) REFERENCES secciones(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Componentes de evaluación de una sección';

RENAME TABLE notas TO notas_v1;

CREATE TABLE notas (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  matricula_id INT UNSIGNED NOT NULL,
  evaluacion_id INT UNSIGNED NOT NULL,
  calificacion DECIMAL(4,2) NOT NULL COMMENT 'Escala vigesimal de 0 a 20',
  registrado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT uq_nota_matricula_evaluacion UNIQUE (matricula_id, evaluacion_id),
  CONSTRAINT ck_nota_calificacion CHECK (calificacion BETWEEN 0 AND 20),
  CONSTRAINT fk_nota_matricula FOREIGN KEY (matricula_id) REFERENCES matriculas(id) ON DELETE RESTRICT,
  CONSTRAINT fk_nota_evaluacion FOREIGN KEY (evaluacion_id) REFERENCES evaluaciones(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Calificación de una matrícula en una evaluación';

CREATE TABLE auditoria (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  usuario_id INT UNSIGNED NULL,
  usuario VARCHAR(40) NULL COMMENT 'Copia del nombre de usuario al momento de la acción',
  accion VARCHAR(30) NOT NULL,
  entidad VARCHAR(30) NOT NULL,
  entidad_id INT UNSIGNED NULL,
  detalle JSON NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX ix_auditoria_entidad (entidad, entidad_id),
  INDEX ix_auditoria_fecha (creado_en),
  CONSTRAINT fk_auditoria_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Bitácora de operaciones';

-- Traslado de las notas de la versión 1: un periodo, una sección A por curso con notas,
-- una matrícula por estudiante y curso, y evaluaciones con pesos iguales que suman 100.

INSERT INTO periodos (codigo, nombre, fecha_inicio, fecha_fin, estado)
SELECT '2026-II', 'Semestre académico 2026-II', '2026-08-17', '2026-12-18', 'ABIERTO'
FROM DUAL WHERE EXISTS (SELECT 1 FROM notas_v1);

INSERT INTO secciones (curso_id, periodo_id, codigo, docente_id, aula, dia, hora_inicio, hora_fin, cupo)
SELECT c.id, p.id, 'A', c.docente_id, CONCAT('Aula ', 100 + t.n), 1 + MOD(t.n - 1, 5),
  ADDTIME('08:00:00', SEC_TO_TIME(7200 * FLOOR((t.n - 1) / 5))),
  ADDTIME('10:00:00', SEC_TO_TIME(7200 * FLOOR((t.n - 1) / 5))),
  GREATEST(30, t.inscritos)
FROM (
  SELECT curso_id, COUNT(DISTINCT estudiante_id) AS inscritos, ROW_NUMBER() OVER (ORDER BY curso_id) AS n
  FROM notas_v1 GROUP BY curso_id
) t
JOIN cursos c ON c.id = t.curso_id
JOIN periodos p ON p.codigo = '2026-II';

INSERT INTO matriculas (estudiante_id, seccion_id)
SELECT DISTINCT n.estudiante_id, s.id
FROM notas_v1 n
JOIN secciones s ON s.curso_id = n.curso_id AND s.codigo = 'A'
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-II';

INSERT INTO evaluaciones (seccion_id, nombre, peso, orden)
SELECT s.id, x.evaluacion, TRUNCATE(100 / x.total, 2), x.orden
FROM (
  SELECT curso_id, evaluacion,
    ROW_NUMBER() OVER (PARTITION BY curso_id ORDER BY MIN(id)) AS orden,
    COUNT(*) OVER (PARTITION BY curso_id) AS total
  FROM notas_v1 GROUP BY curso_id, evaluacion
) x
JOIN secciones s ON s.curso_id = x.curso_id AND s.codigo = 'A'
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-II';

UPDATE evaluaciones e
JOIN (SELECT seccion_id, MAX(id) AS ultima, 100 - SUM(peso) AS resto FROM evaluaciones GROUP BY seccion_id) r
  ON r.ultima = e.id
SET e.peso = e.peso + r.resto;

INSERT INTO notas (matricula_id, evaluacion_id, calificacion)
SELECT m.id, e.id, n.calificacion
FROM notas_v1 n
JOIN secciones s ON s.curso_id = n.curso_id AND s.codigo = 'A'
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-II'
JOIN matriculas m ON m.seccion_id = s.id AND m.estudiante_id = n.estudiante_id
JOIN evaluaciones e ON e.seccion_id = s.id AND e.nombre = n.evaluacion;

DROP TABLE notas_v1;

-- Vistas de consulta: las usan los procedimientos y facilitan la revisión en phpMyAdmin.

CREATE OR REPLACE VIEW vw_secciones_detalle AS
SELECT s.id, s.curso_id, c.codigo AS curso_codigo, c.nombre AS curso, c.creditos,
  s.periodo_id, p.codigo AS periodo, p.estado AS periodo_estado,
  s.codigo, s.docente_id, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente,
  s.aula, s.dia, ELT(s.dia, 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado') AS dia_nombre,
  TIME_FORMAT(s.hora_inicio, '%H:%i') AS hora_inicio, TIME_FORMAT(s.hora_fin, '%H:%i') AS hora_fin,
  s.cupo, COALESCE(m.matriculados, 0) AS matriculados, s.cupo - COALESCE(m.matriculados, 0) AS vacantes,
  s.acta_cerrada_en, s.acta_cerrada_en IS NOT NULL AS acta_cerrada
FROM secciones s
JOIN cursos c ON c.id = s.curso_id
JOIN periodos p ON p.id = s.periodo_id
JOIN docentes d ON d.id = s.docente_id
LEFT JOIN (
  SELECT seccion_id, COUNT(*) AS matriculados FROM matriculas WHERE estado <> 'RETIRADO' GROUP BY seccion_id
) m ON m.seccion_id = s.id;

CREATE OR REPLACE VIEW vw_promedios_matricula AS
SELECT m.id AS matricula_id, m.estudiante_id, m.seccion_id, m.estado, m.promedio_final,
  COUNT(n.id) AS notas_registradas,
  COALESCE(SUM(e.peso), 0) AS peso_evaluado,
  ROUND(SUM(n.calificacion * e.peso) / NULLIF(SUM(e.peso), 0), 2) AS promedio_parcial,
  ROUND(COALESCE(SUM(n.calificacion * e.peso), 0) / 100, 2) AS promedio_acumulado
FROM matriculas m
LEFT JOIN notas n ON n.matricula_id = m.id
LEFT JOIN evaluaciones e ON e.id = n.evaluacion_id
GROUP BY m.id;

CREATE OR REPLACE VIEW vw_matriculas_detalle AS
SELECT m.id, m.estudiante_id, e.dni, CONCAT_WS(' ', e.nombres, e.apellidos) AS estudiante,
  m.seccion_id, s.curso_id, s.curso_codigo, s.curso, s.creditos, s.codigo AS seccion,
  s.periodo_id, s.periodo, s.periodo_estado, s.docente_id, s.docente, s.aula,
  CONCAT(s.dia_nombre, ' ', s.hora_inicio, '–', s.hora_fin) AS horario,
  m.estado, m.promedio_final, v.promedio_parcial, v.notas_registradas, s.acta_cerrada,
  m.matriculado_en, m.retirado_en
FROM matriculas m
JOIN estudiantes e ON e.id = m.estudiante_id
JOIN vw_secciones_detalle s ON s.id = m.seccion_id
JOIN vw_promedios_matricula v ON v.matricula_id = m.id;

CREATE OR REPLACE VIEW vw_notas_detalle AS
SELECT n.id, n.matricula_id, n.evaluacion_id, ev.nombre AS evaluacion, ev.peso, n.calificacion,
  m.estudiante_id, CONCAT_WS(' ', e.nombres, e.apellidos) AS estudiante, e.dni,
  m.seccion_id, c.codigo AS curso_codigo, c.nombre AS curso, s.codigo AS seccion,
  p.codigo AS periodo, s.docente_id, s.acta_cerrada_en IS NOT NULL AS acta_cerrada,
  n.actualizado_en
FROM notas n
JOIN evaluaciones ev ON ev.id = n.evaluacion_id
JOIN matriculas m ON m.id = n.matricula_id
JOIN estudiantes e ON e.id = m.estudiante_id
JOIN secciones s ON s.id = m.seccion_id
JOIN cursos c ON c.id = s.curso_id
JOIN periodos p ON p.id = s.periodo_id;

-- ============================================================================
-- 003_enterprise · 003_enterprise_procedimientos.sql
-- ============================================================================

-- Aula Enterprise · procedimientos almacenados.
-- Convenciones:
--   * Toda escritura recibe p_actor (usuario que opera) y deja un registro en auditoria.
--   * Las reglas de negocio se rechazan con SIGNAL SQLSTATE '45000' y el texto 'CODIGO|Mensaje'.
--   * Los listados devuelven dos resultados: filas de la página y total.

DELIMITER $$

-- ---------------------------------------------------------------------------
-- Auditoría
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_auditar$$
CREATE PROCEDURE sp_auditar(IN p_actor INT UNSIGNED, IN p_accion VARCHAR(30), IN p_entidad VARCHAR(30), IN p_entidad_id INT UNSIGNED, IN p_detalle JSON)
BEGIN
  INSERT INTO auditoria (usuario_id, usuario, accion, entidad, entidad_id, detalle)
  VALUES (p_actor, (SELECT usuario FROM usuarios WHERE id = p_actor), p_accion, p_entidad, p_entidad_id, p_detalle);
END$$

DROP PROCEDURE IF EXISTS sp_listar_auditoria$$
CREATE PROCEDURE sp_listar_auditoria(IN p_busqueda VARCHAR(100), IN p_entidad VARCHAR(30), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT a.id, a.usuario, a.accion, a.entidad, a.entidad_id, a.detalle, a.creado_en
  FROM auditoria a
  WHERE (p_entidad = '' OR a.entidad = p_entidad)
    AND (p_busqueda = '' OR CONCAT_WS(' ', a.usuario, a.accion, a.entidad, a.entidad_id) LIKE v_patron ESCAPE '!')
  ORDER BY a.id DESC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM auditoria a
  WHERE (p_entidad = '' OR a.entidad = p_entidad)
    AND (p_busqueda = '' OR CONCAT_WS(' ', a.usuario, a.accion, a.entidad, a.entidad_id) LIKE v_patron ESCAPE '!');
END$$

-- ---------------------------------------------------------------------------
-- Autenticación y sesiones
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_usuario_para_login$$
CREATE PROCEDURE sp_usuario_para_login(IN p_usuario VARCHAR(150))
BEGIN
  SELECT u.id, u.usuario, u.clave_hash, u.activo,
    u.bloqueado_hasta IS NOT NULL AND u.bloqueado_hasta > UTC_TIMESTAMP() AS bloqueado
  FROM usuarios u
  WHERE u.usuario = p_usuario OR u.correo = p_usuario
  LIMIT 1;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_intento$$
CREATE PROCEDURE sp_registrar_intento(IN p_usuario_id INT UNSIGNED, IN p_exito TINYINT, IN p_ip VARCHAR(45))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  IF p_exito THEN
    UPDATE usuarios SET intentos_fallidos = 0, bloqueado_hasta = NULL, ultimo_acceso = UTC_TIMESTAMP()
    WHERE id = p_usuario_id;
    CALL sp_auditar(p_usuario_id, 'INICIAR_SESION', 'usuarios', p_usuario_id, JSON_OBJECT('ip', p_ip));
  ELSE
    UPDATE usuarios
    SET bloqueado_hasta = IF(intentos_fallidos + 1 >= 5, UTC_TIMESTAMP() + INTERVAL 15 MINUTE, bloqueado_hasta),
        intentos_fallidos = IF(intentos_fallidos + 1 >= 5, 0, intentos_fallidos + 1)
    WHERE id = p_usuario_id;
    CALL sp_auditar(NULL, 'ACCESO_FALLIDO', 'usuarios', p_usuario_id, JSON_OBJECT('ip', p_ip));
  END IF;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_crear_sesion$$
CREATE PROCEDURE sp_crear_sesion(IN p_usuario_id INT UNSIGNED, IN p_token_hash CHAR(64), IN p_horas TINYINT UNSIGNED, IN p_ip VARCHAR(45), IN p_agente VARCHAR(255))
BEGIN
  DELETE FROM sesiones WHERE expira_en <= UTC_TIMESTAMP();
  INSERT INTO sesiones (token_hash, usuario_id, expira_en, ip, agente)
  VALUES (p_token_hash, p_usuario_id, UTC_TIMESTAMP() + INTERVAL p_horas HOUR, p_ip, LEFT(p_agente, 255));
END$$

DROP PROCEDURE IF EXISTS sp_validar_sesion$$
CREATE PROCEDURE sp_validar_sesion(IN p_token_hash CHAR(64))
BEGIN
  SELECT u.id, u.usuario, u.nombre, u.correo, r.codigo AS rol, r.nombre AS rol_nombre,
    u.docente_id, u.estudiante_id
  FROM sesiones s
  JOIN usuarios u ON u.id = s.usuario_id
  JOIN roles r ON r.id = u.rol_id
  WHERE s.token_hash = p_token_hash AND s.expira_en > UTC_TIMESTAMP() AND u.activo = 1;
END$$

DROP PROCEDURE IF EXISTS sp_cerrar_sesion$$
CREATE PROCEDURE sp_cerrar_sesion(IN p_token_hash CHAR(64))
BEGIN
  DECLARE v_usuario INT UNSIGNED;
  SELECT usuario_id INTO v_usuario FROM sesiones WHERE token_hash = p_token_hash;
  DELETE FROM sesiones WHERE token_hash = p_token_hash;
  IF v_usuario IS NOT NULL THEN
    CALL sp_auditar(v_usuario, 'CERRAR_SESION', 'usuarios', v_usuario, NULL);
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_clave_usuario$$
CREATE PROCEDURE sp_clave_usuario(IN p_id INT UNSIGNED)
BEGIN
  SELECT id, clave_hash FROM usuarios WHERE id = p_id AND activo = 1;
END$$

DROP PROCEDURE IF EXISTS sp_cambiar_clave$$
CREATE PROCEDURE sp_cambiar_clave(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_clave_hash VARCHAR(255), IN p_conservar_sesion CHAR(64))
BEGIN
  DECLARE v_filas INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  UPDATE usuarios SET clave_hash = p_clave_hash, intentos_fallidos = 0, bloqueado_hasta = NULL WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN
    DELETE FROM sesiones WHERE usuario_id = p_id AND token_hash <> COALESCE(p_conservar_sesion, '');
    CALL sp_auditar(p_actor, 'CAMBIAR_CLAVE', 'usuarios', p_id, NULL);
  END IF;
  SELECT v_filas AS actualizados;
  COMMIT;
END$$

-- ---------------------------------------------------------------------------
-- Usuarios
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_validar_vinculo_usuario$$
CREATE PROCEDURE sp_validar_vinculo_usuario(IN p_rol_id TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_estudiante_id INT UNSIGNED)
BEGIN
  IF p_rol_id = 3 AND (p_docente_id IS NULL OR p_estudiante_id IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VINCULO_INVALIDO|Una cuenta de docente debe vincularse solo a un docente.';
  ELSEIF p_rol_id = 4 AND (p_estudiante_id IS NULL OR p_docente_id IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VINCULO_INVALIDO|Una cuenta de estudiante debe vincularse solo a un estudiante.';
  ELSEIF p_rol_id IN (1, 2) AND (p_docente_id IS NOT NULL OR p_estudiante_id IS NOT NULL) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'VINCULO_INVALIDO|Las cuentas administrativas no se vinculan a docentes ni estudiantes.';
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_listar_usuarios$$
CREATE PROCEDURE sp_listar_usuarios(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT u.id, u.usuario, u.nombre, u.correo, u.rol_id, r.codigo AS rol, r.nombre AS rol_nombre,
    u.docente_id, u.estudiante_id, u.activo, u.ultimo_acceso,
    u.bloqueado_hasta IS NOT NULL AND u.bloqueado_hasta > UTC_TIMESTAMP() AS bloqueado
  FROM usuarios u JOIN roles r ON r.id = u.rol_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', u.usuario, u.nombre, u.correo, r.nombre) LIKE v_patron ESCAPE '!'
  ORDER BY u.rol_id, u.nombre, u.id
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM usuarios u JOIN roles r ON r.id = u.rol_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', u.usuario, u.nombre, u.correo, r.nombre) LIKE v_patron ESCAPE '!';
END$$

DROP PROCEDURE IF EXISTS sp_consultar_usuario$$
CREATE PROCEDURE sp_consultar_usuario(IN p_id INT UNSIGNED)
BEGIN
  SELECT u.id, u.usuario, u.nombre, u.correo, u.rol_id, r.codigo AS rol, r.nombre AS rol_nombre,
    u.docente_id, u.estudiante_id, u.activo, u.ultimo_acceso,
    u.bloqueado_hasta IS NOT NULL AND u.bloqueado_hasta > UTC_TIMESTAMP() AS bloqueado
  FROM usuarios u JOIN roles r ON r.id = u.rol_id
  WHERE u.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_usuario$$
CREATE PROCEDURE sp_registrar_usuario(IN p_actor INT UNSIGNED, IN p_usuario VARCHAR(40), IN p_nombre VARCHAR(120), IN p_correo VARCHAR(150),
  IN p_rol_id TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_estudiante_id INT UNSIGNED, IN p_activo TINYINT, IN p_clave_hash VARCHAR(255))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  CALL sp_validar_vinculo_usuario(p_rol_id, p_docente_id, p_estudiante_id);
  START TRANSACTION;
  INSERT INTO usuarios (usuario, nombre, correo, clave_hash, rol_id, docente_id, estudiante_id, activo)
  VALUES (p_usuario, p_nombre, p_correo, p_clave_hash, p_rol_id, p_docente_id, p_estudiante_id, p_activo);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'usuarios', v_id, JSON_OBJECT('usuario', p_usuario, 'rol_id', p_rol_id));
  COMMIT;
  CALL sp_consultar_usuario(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_usuario$$
CREATE PROCEDURE sp_actualizar_usuario(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_usuario VARCHAR(40), IN p_nombre VARCHAR(120), IN p_correo VARCHAR(150),
  IN p_rol_id TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_estudiante_id INT UNSIGNED, IN p_activo TINYINT)
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  CALL sp_validar_vinculo_usuario(p_rol_id, p_docente_id, p_estudiante_id);
  IF p_actor = p_id AND (p_activo = 0 OR p_rol_id <> 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OPERACION_NO_PERMITIDA|No puedes desactivar tu propia cuenta ni quitarte el rol de administrador.';
  END IF;
  START TRANSACTION;
  SELECT JSON_OBJECT('usuario', usuario, 'rol_id', rol_id, 'activo', activo) INTO v_antes
  FROM usuarios WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    UPDATE usuarios
    SET usuario = p_usuario, nombre = p_nombre, correo = p_correo, rol_id = p_rol_id,
        docente_id = p_docente_id, estudiante_id = p_estudiante_id, activo = p_activo
    WHERE id = p_id;
    IF p_activo = 0 THEN DELETE FROM sesiones WHERE usuario_id = p_id; END IF;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'usuarios', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('usuario', p_usuario, 'rol_id', p_rol_id, 'activo', p_activo)));
  END IF;
  COMMIT;
  CALL sp_consultar_usuario(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_usuario$$
CREATE PROCEDURE sp_eliminar_usuario(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  IF p_actor = p_id THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'OPERACION_NO_PERMITIDA|No puedes eliminar tu propia cuenta.';
  END IF;
  START TRANSACTION;
  SELECT JSON_OBJECT('usuario', usuario, 'nombre', nombre, 'rol_id', rol_id) INTO v_antes FROM usuarios WHERE id = p_id FOR UPDATE;
  DELETE FROM usuarios WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN CALL sp_auditar(p_actor, 'ELIMINAR', 'usuarios', p_id, v_antes); END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

-- ---------------------------------------------------------------------------
-- Estudiantes (listado y consulta vienen de 001/002)
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_registrar_estudiante$$
CREATE PROCEDURE sp_registrar_estudiante(IN p_actor INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO estudiantes (dni, nombres, apellidos, correo) VALUES (p_dni, p_nombres, p_apellidos, p_correo);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'estudiantes', v_id, JSON_OBJECT('dni', p_dni, 'nombres', p_nombres, 'apellidos', p_apellidos));
  SELECT e.* FROM estudiantes e WHERE e.id = v_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_estudiante$$
CREATE PROCEDURE sp_actualizar_estudiante(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150))
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('dni', dni, 'nombres', nombres, 'apellidos', apellidos, 'correo', correo) INTO v_antes
  FROM estudiantes WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    UPDATE estudiantes SET dni = p_dni, nombres = p_nombres, apellidos = p_apellidos, correo = p_correo WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'estudiantes', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('dni', p_dni, 'nombres', p_nombres, 'apellidos', p_apellidos, 'correo', p_correo)));
  END IF;
  SELECT e.* FROM estudiantes e WHERE e.id = p_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_estudiante$$
CREATE PROCEDURE sp_eliminar_estudiante(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('dni', dni, 'nombres', nombres, 'apellidos', apellidos, 'correo', correo) INTO v_antes
  FROM estudiantes WHERE id = p_id FOR UPDATE;
  DELETE FROM estudiantes WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN CALL sp_auditar(p_actor, 'ELIMINAR', 'estudiantes', p_id, v_antes); END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

-- ---------------------------------------------------------------------------
-- Docentes
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_registrar_docente$$
CREATE PROCEDURE sp_registrar_docente(IN p_actor INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150), IN p_especialidad VARCHAR(100))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO docentes (dni, nombres, apellidos, correo, especialidad) VALUES (p_dni, p_nombres, p_apellidos, p_correo, p_especialidad);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'docentes', v_id, JSON_OBJECT('dni', p_dni, 'nombres', p_nombres, 'apellidos', p_apellidos, 'especialidad', p_especialidad));
  SELECT d.* FROM docentes d WHERE d.id = v_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_docente$$
CREATE PROCEDURE sp_actualizar_docente(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150), IN p_especialidad VARCHAR(100))
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('dni', dni, 'nombres', nombres, 'apellidos', apellidos, 'correo', correo, 'especialidad', especialidad) INTO v_antes
  FROM docentes WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    UPDATE docentes SET dni = p_dni, nombres = p_nombres, apellidos = p_apellidos, correo = p_correo, especialidad = p_especialidad WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'docentes', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('dni', p_dni, 'nombres', p_nombres, 'apellidos', p_apellidos, 'correo', p_correo, 'especialidad', p_especialidad)));
  END IF;
  SELECT d.* FROM docentes d WHERE d.id = p_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_docente$$
CREATE PROCEDURE sp_eliminar_docente(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('dni', dni, 'nombres', nombres, 'apellidos', apellidos, 'especialidad', especialidad) INTO v_antes
  FROM docentes WHERE id = p_id FOR UPDATE;
  DELETE FROM docentes WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN CALL sp_auditar(p_actor, 'ELIMINAR', 'docentes', p_id, v_antes); END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

-- ---------------------------------------------------------------------------
-- Cursos (con prerrequisito)
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_listar_cursos$$
CREATE PROCEDURE sp_listar_cursos(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT c.*, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente, pr.nombre AS prerrequisito
  FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  LEFT JOIN cursos pr ON pr.id = c.prerrequisito_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', c.codigo, c.nombre, d.nombres, d.apellidos) LIKE v_patron ESCAPE '!'
  ORDER BY c.nombre, c.id
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM cursos c JOIN docentes d ON d.id = c.docente_id
  WHERE p_busqueda = '' OR CONCAT_WS(' ', c.codigo, c.nombre, d.nombres, d.apellidos) LIKE v_patron ESCAPE '!';
END$$

DROP PROCEDURE IF EXISTS sp_consultar_curso$$
CREATE PROCEDURE sp_consultar_curso(IN p_id INT UNSIGNED)
BEGIN
  SELECT c.*, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente, pr.nombre AS prerrequisito
  FROM cursos c
  JOIN docentes d ON d.id = c.docente_id
  LEFT JOIN cursos pr ON pr.id = c.prerrequisito_id
  WHERE c.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_validar_prerrequisito$$
CREATE PROCEDURE sp_validar_prerrequisito(IN p_id INT UNSIGNED, IN p_prerrequisito_id INT UNSIGNED)
BEGIN
  IF p_prerrequisito_id IS NOT NULL AND p_id IS NOT NULL THEN
    IF p_prerrequisito_id = p_id THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PRERREQUISITO_INVALIDO|Un curso no puede ser prerrequisito de sí mismo.';
    END IF;
    -- Recorre la cadena de prerrequisitos para impedir ciclos (A→B→A).
    IF EXISTS (
      WITH RECURSIVE cadena (id, nivel) AS (
        SELECT prerrequisito_id, 1 FROM cursos WHERE id = p_prerrequisito_id AND prerrequisito_id IS NOT NULL
        UNION ALL
        SELECT c.prerrequisito_id, cadena.nivel + 1 FROM cursos c JOIN cadena ON c.id = cadena.id
        WHERE c.prerrequisito_id IS NOT NULL AND cadena.nivel < 50
      )
      SELECT 1 FROM cadena WHERE id = p_id
    ) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PRERREQUISITO_INVALIDO|Ese prerrequisito crearía un ciclo entre cursos.';
    END IF;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_curso$$
CREATE PROCEDURE sp_registrar_curso(IN p_actor INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(100), IN p_creditos TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_prerrequisito_id INT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO cursos (codigo, nombre, creditos, docente_id, prerrequisito_id) VALUES (p_codigo, p_nombre, p_creditos, p_docente_id, p_prerrequisito_id);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'cursos', v_id, JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'creditos', p_creditos, 'prerrequisito_id', p_prerrequisito_id));
  COMMIT;
  CALL sp_consultar_curso(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_curso$$
CREATE PROCEDURE sp_actualizar_curso(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(100), IN p_creditos TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_prerrequisito_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  CALL sp_validar_prerrequisito(p_id, p_prerrequisito_id);
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'creditos', creditos, 'docente_id', docente_id, 'prerrequisito_id', prerrequisito_id) INTO v_antes
  FROM cursos WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    UPDATE cursos SET codigo = p_codigo, nombre = p_nombre, creditos = p_creditos, docente_id = p_docente_id, prerrequisito_id = p_prerrequisito_id
    WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'cursos', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'creditos', p_creditos, 'docente_id', p_docente_id, 'prerrequisito_id', p_prerrequisito_id)));
  END IF;
  COMMIT;
  CALL sp_consultar_curso(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_curso$$
CREATE PROCEDURE sp_eliminar_curso(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'creditos', creditos) INTO v_antes FROM cursos WHERE id = p_id FOR UPDATE;
  DELETE FROM cursos WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN CALL sp_auditar(p_actor, 'ELIMINAR', 'cursos', p_id, v_antes); END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

-- ---------------------------------------------------------------------------
-- Periodos académicos
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_listar_periodos$$
CREATE PROCEDURE sp_listar_periodos(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT p.*, (SELECT COUNT(*) FROM secciones s WHERE s.periodo_id = p.id) AS secciones
  FROM periodos p
  WHERE p_busqueda = '' OR CONCAT_WS(' ', p.codigo, p.nombre, p.estado) LIKE v_patron ESCAPE '!'
  ORDER BY p.fecha_inicio DESC, p.id DESC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM periodos p
  WHERE p_busqueda = '' OR CONCAT_WS(' ', p.codigo, p.nombre, p.estado) LIKE v_patron ESCAPE '!';
END$$

DROP PROCEDURE IF EXISTS sp_consultar_periodo$$
CREATE PROCEDURE sp_consultar_periodo(IN p_id INT UNSIGNED)
BEGIN
  SELECT p.*, (SELECT COUNT(*) FROM secciones s WHERE s.periodo_id = p.id) AS secciones FROM periodos p WHERE p.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_periodo$$
CREATE PROCEDURE sp_registrar_periodo(IN p_actor INT UNSIGNED, IN p_codigo VARCHAR(10), IN p_nombre VARCHAR(60), IN p_fecha_inicio DATE, IN p_fecha_fin DATE,
  IN p_estado VARCHAR(12), IN p_max_creditos TINYINT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO periodos (codigo, nombre, fecha_inicio, fecha_fin, estado, max_creditos)
  VALUES (p_codigo, p_nombre, p_fecha_inicio, p_fecha_fin, p_estado, p_max_creditos);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'periodos', v_id, JSON_OBJECT('codigo', p_codigo, 'estado', p_estado));
  COMMIT;
  CALL sp_consultar_periodo(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_periodo$$
CREATE PROCEDURE sp_actualizar_periodo(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_codigo VARCHAR(10), IN p_nombre VARCHAR(60), IN p_fecha_inicio DATE, IN p_fecha_fin DATE,
  IN p_estado VARCHAR(12), IN p_max_creditos TINYINT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_abiertas INT DEFAULT 0;
  DECLARE v_mensaje VARCHAR(255);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'estado', estado, 'fecha_inicio', fecha_inicio, 'fecha_fin', fecha_fin, 'max_creditos', max_creditos)
  INTO v_antes FROM periodos WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    IF p_estado = 'CERRADO' THEN
      SELECT COUNT(*) INTO v_abiertas FROM secciones s
      WHERE s.periodo_id = p_id AND s.acta_cerrada_en IS NULL
        AND EXISTS (SELECT 1 FROM matriculas m WHERE m.seccion_id = s.id AND m.estado <> 'RETIRADO');
      IF v_abiertas > 0 THEN
        SET v_mensaje = CONCAT('ACTAS_PENDIENTES|No se puede cerrar el periodo: ', v_abiertas, ' sección(es) con estudiantes tienen el acta abierta.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
      END IF;
    END IF;
    UPDATE periodos SET codigo = p_codigo, nombre = p_nombre, fecha_inicio = p_fecha_inicio, fecha_fin = p_fecha_fin,
      estado = p_estado, max_creditos = p_max_creditos
    WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'periodos', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'estado', p_estado, 'fecha_inicio', p_fecha_inicio, 'fecha_fin', p_fecha_fin, 'max_creditos', p_max_creditos)));
  END IF;
  COMMIT;
  CALL sp_consultar_periodo(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_periodo$$
CREATE PROCEDURE sp_eliminar_periodo(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'estado', estado) INTO v_antes FROM periodos WHERE id = p_id FOR UPDATE;
  DELETE FROM periodos WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN CALL sp_auditar(p_actor, 'ELIMINAR', 'periodos', p_id, v_antes); END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_opciones_periodos$$
CREATE PROCEDURE sp_opciones_periodos()
BEGIN
  SELECT id, CONCAT(codigo, ' · ', LOWER(estado)) AS etiqueta, estado
  FROM periodos ORDER BY fecha_inicio DESC, id DESC;
END$$

-- ---------------------------------------------------------------------------
-- Secciones
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_listar_secciones$$
CREATE PROCEDURE sp_listar_secciones(IN p_busqueda VARCHAR(100), IN p_periodo_id INT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT s.* FROM vw_secciones_detalle s
  WHERE (p_periodo_id = 0 OR s.periodo_id = p_periodo_id)
    AND (p_docente_id = 0 OR s.docente_id = p_docente_id)
    AND (p_busqueda = '' OR CONCAT_WS(' ', s.curso_codigo, s.curso, s.codigo, s.docente, s.aula, s.periodo) LIKE v_patron ESCAPE '!')
  ORDER BY s.periodo_id DESC, s.curso, s.codigo
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM vw_secciones_detalle s
  WHERE (p_periodo_id = 0 OR s.periodo_id = p_periodo_id)
    AND (p_docente_id = 0 OR s.docente_id = p_docente_id)
    AND (p_busqueda = '' OR CONCAT_WS(' ', s.curso_codigo, s.curso, s.codigo, s.docente, s.aula, s.periodo) LIKE v_patron ESCAPE '!');
END$$

DROP PROCEDURE IF EXISTS sp_consultar_seccion$$
CREATE PROCEDURE sp_consultar_seccion(IN p_id INT UNSIGNED)
BEGIN
  SELECT s.* FROM vw_secciones_detalle s WHERE s.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_validar_horario_seccion$$
CREATE PROCEDURE sp_validar_horario_seccion(IN p_id INT UNSIGNED, IN p_periodo_id INT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_aula VARCHAR(30),
  IN p_dia TINYINT UNSIGNED, IN p_hora_inicio TIME, IN p_hora_fin TIME)
BEGIN
  DECLARE v_choque VARCHAR(160);
  DECLARE v_mensaje VARCHAR(255);
  IF (SELECT estado FROM periodos WHERE id = p_periodo_id) = 'CERRADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PERIODO_CERRADO|No se pueden programar secciones en un periodo cerrado.';
  END IF;
  SELECT CONCAT(c.nombre, ' (', s.codigo, ')') INTO v_choque
  FROM secciones s JOIN cursos c ON c.id = s.curso_id
  WHERE s.periodo_id = p_periodo_id AND s.dia = p_dia AND s.id <> COALESCE(p_id, 0)
    AND s.docente_id = p_docente_id AND s.hora_inicio < p_hora_fin AND p_hora_inicio < s.hora_fin
  LIMIT 1;
  IF v_choque IS NOT NULL THEN
    SET v_mensaje = CONCAT('CRUCE_DOCENTE|El docente ya dicta ', v_choque, ' en ese horario.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;
  SELECT CONCAT(c.nombre, ' (', s.codigo, ')') INTO v_choque
  FROM secciones s JOIN cursos c ON c.id = s.curso_id
  WHERE s.periodo_id = p_periodo_id AND s.dia = p_dia AND s.id <> COALESCE(p_id, 0)
    AND s.aula = p_aula AND s.hora_inicio < p_hora_fin AND p_hora_inicio < s.hora_fin
  LIMIT 1;
  IF v_choque IS NOT NULL THEN
    SET v_mensaje = CONCAT('CRUCE_AULA|El aula ya está ocupada por ', v_choque, ' en ese horario.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_seccion$$
CREATE PROCEDURE sp_registrar_seccion(IN p_actor INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_periodo_id INT UNSIGNED, IN p_codigo VARCHAR(4),
  IN p_docente_id INT UNSIGNED, IN p_aula VARCHAR(30), IN p_dia TINYINT UNSIGNED, IN p_hora_inicio TIME, IN p_hora_fin TIME, IN p_cupo SMALLINT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  CALL sp_validar_horario_seccion(NULL, p_periodo_id, p_docente_id, p_aula, p_dia, p_hora_inicio, p_hora_fin);
  INSERT INTO secciones (curso_id, periodo_id, codigo, docente_id, aula, dia, hora_inicio, hora_fin, cupo)
  VALUES (p_curso_id, p_periodo_id, p_codigo, p_docente_id, p_aula, p_dia, p_hora_inicio, p_hora_fin, p_cupo);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'secciones', v_id, JSON_OBJECT('curso_id', p_curso_id, 'periodo_id', p_periodo_id, 'codigo', p_codigo, 'docente_id', p_docente_id));
  COMMIT;
  CALL sp_consultar_seccion(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_seccion$$
CREATE PROCEDURE sp_actualizar_seccion(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_periodo_id INT UNSIGNED, IN p_codigo VARCHAR(4),
  IN p_docente_id INT UNSIGNED, IN p_aula VARCHAR(30), IN p_dia TINYINT UNSIGNED, IN p_hora_inicio TIME, IN p_hora_fin TIME, IN p_cupo SMALLINT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_cerrada DATETIME;
  DECLARE v_matriculados INT DEFAULT 0;
  DECLARE v_mensaje VARCHAR(255);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('curso_id', curso_id, 'periodo_id', periodo_id, 'codigo', codigo, 'docente_id', docente_id, 'aula', aula,
      'dia', dia, 'hora_inicio', hora_inicio, 'hora_fin', hora_fin, 'cupo', cupo), acta_cerrada_en
  INTO v_antes, v_cerrada FROM secciones WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    IF v_cerrada IS NOT NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_CERRADA|La sección tiene el acta cerrada y no admite cambios.';
    END IF;
    SELECT COUNT(*) INTO v_matriculados FROM matriculas WHERE seccion_id = p_id AND estado <> 'RETIRADO';
    IF v_matriculados > 0 AND (JSON_EXTRACT(v_antes, '$.curso_id') <> p_curso_id OR JSON_EXTRACT(v_antes, '$.periodo_id') <> p_periodo_id) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SECCION_CON_MATRICULAS|No se puede cambiar el curso ni el periodo de una sección con estudiantes matriculados.';
    END IF;
    IF p_cupo < v_matriculados THEN
      SET v_mensaje = CONCAT('CUPO_INSUFICIENTE|El cupo no puede ser menor que los ', v_matriculados, ' estudiantes matriculados.');
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    CALL sp_validar_horario_seccion(p_id, p_periodo_id, p_docente_id, p_aula, p_dia, p_hora_inicio, p_hora_fin);
    UPDATE secciones SET curso_id = p_curso_id, periodo_id = p_periodo_id, codigo = p_codigo, docente_id = p_docente_id, aula = p_aula,
      dia = p_dia, hora_inicio = p_hora_inicio, hora_fin = p_hora_fin, cupo = p_cupo
    WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'secciones', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('curso_id', p_curso_id, 'periodo_id', p_periodo_id, 'codigo', p_codigo, 'docente_id', p_docente_id, 'aula', p_aula,
        'dia', p_dia, 'hora_inicio', p_hora_inicio, 'hora_fin', p_hora_fin, 'cupo', p_cupo)));
  END IF;
  COMMIT;
  CALL sp_consultar_seccion(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_seccion$$
CREATE PROCEDURE sp_eliminar_seccion(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('curso_id', curso_id, 'periodo_id', periodo_id, 'codigo', codigo) INTO v_antes FROM secciones WHERE id = p_id FOR UPDATE;
  DELETE FROM secciones WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN CALL sp_auditar(p_actor, 'ELIMINAR', 'secciones', p_id, v_antes); END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_opciones_secciones$$
CREATE PROCEDURE sp_opciones_secciones(IN p_docente_id INT UNSIGNED, IN p_solo_matricula TINYINT)
BEGIN
  SELECT s.id,
    CONCAT(s.curso_codigo, ' · ', s.curso, ' · ', s.codigo, ' · ', LEFT(s.dia_nombre, 3), ' ', s.hora_inicio, '–', s.hora_fin,
      ' · ', s.periodo, IF(p_solo_matricula, CONCAT(' (', s.vacantes, ' vacantes)'), '')) AS etiqueta,
    s.periodo_id, s.acta_cerrada
  FROM vw_secciones_detalle s
  WHERE (p_docente_id = 0 OR s.docente_id = p_docente_id)
    AND (NOT p_solo_matricula OR (s.periodo_estado = 'ABIERTO' AND NOT s.acta_cerrada))
  ORDER BY s.periodo_id DESC, s.curso, s.codigo;
END$$

-- ---------------------------------------------------------------------------
-- Matrículas
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_listar_matriculas$$
CREATE PROCEDURE sp_listar_matriculas(IN p_busqueda VARCHAR(100), IN p_periodo_id INT UNSIGNED, IN p_seccion_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT m.* FROM vw_matriculas_detalle m
  WHERE (p_periodo_id = 0 OR m.periodo_id = p_periodo_id)
    AND (p_seccion_id = 0 OR m.seccion_id = p_seccion_id)
    AND (p_busqueda = '' OR CONCAT_WS(' ', m.dni, m.estudiante, m.curso_codigo, m.curso, m.estado) LIKE v_patron ESCAPE '!')
  ORDER BY m.id DESC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM vw_matriculas_detalle m
  WHERE (p_periodo_id = 0 OR m.periodo_id = p_periodo_id)
    AND (p_seccion_id = 0 OR m.seccion_id = p_seccion_id)
    AND (p_busqueda = '' OR CONCAT_WS(' ', m.dni, m.estudiante, m.curso_codigo, m.curso, m.estado) LIKE v_patron ESCAPE '!');
END$$

DROP PROCEDURE IF EXISTS sp_consultar_matricula$$
CREATE PROCEDURE sp_consultar_matricula(IN p_id INT UNSIGNED)
BEGIN
  SELECT m.* FROM vw_matriculas_detalle m WHERE m.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_matricula$$
CREATE PROCEDURE sp_registrar_matricula(IN p_actor INT UNSIGNED, IN p_estudiante_id INT UNSIGNED, IN p_seccion_id INT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE v_estudiante INT UNSIGNED;
  DECLARE v_periodo INT UNSIGNED;
  DECLARE v_periodo_estado VARCHAR(12);
  DECLARE v_cerrada DATETIME;
  DECLARE v_curso INT UNSIGNED;
  DECLARE v_cupo SMALLINT UNSIGNED;
  DECLARE v_dia TINYINT UNSIGNED;
  DECLARE v_inicio TIME;
  DECLARE v_fin TIME;
  DECLARE v_creditos TINYINT UNSIGNED;
  DECLARE v_max_creditos TINYINT UNSIGNED;
  DECLARE v_prerrequisito INT UNSIGNED;
  DECLARE v_ocupados INT DEFAULT 0;
  DECLARE v_creditos_actuales INT DEFAULT 0;
  DECLARE v_choque VARCHAR(160);
  DECLARE v_existente INT UNSIGNED;
  DECLARE v_mensaje VARCHAR(255);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  -- Bloqueos: la sección (cupo) y el estudiante (cruces y créditos) se serializan.
  SELECT id INTO v_estudiante FROM estudiantes WHERE id = p_estudiante_id FOR UPDATE;
  IF v_estudiante IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|El estudiante seleccionado no existe.';
  END IF;
  SELECT s.periodo_id, p.estado, s.acta_cerrada_en, s.curso_id, s.cupo, s.dia, s.hora_inicio, s.hora_fin, c.creditos, p.max_creditos, c.prerrequisito_id
  INTO v_periodo, v_periodo_estado, v_cerrada, v_curso, v_cupo, v_dia, v_inicio, v_fin, v_creditos, v_max_creditos, v_prerrequisito
  FROM secciones s JOIN periodos p ON p.id = s.periodo_id JOIN cursos c ON c.id = s.curso_id
  WHERE s.id = p_seccion_id FOR UPDATE;
  IF v_periodo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|La sección seleccionada no existe.';
  END IF;

  -- Regla 1: solo en periodos abiertos y con acta abierta.
  IF v_periodo_estado <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PERIODO_NO_ABIERTO|La matrícula solo procede en periodos con estado ABIERTO.';
  END IF;
  IF v_cerrada IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_CERRADA|La sección ya cerró su acta de notas.';
  END IF;

  -- Regla 2: un curso una sola vez por periodo.
  IF EXISTS (
    SELECT 1 FROM matriculas m JOIN secciones s ON s.id = m.seccion_id
    WHERE m.estudiante_id = p_estudiante_id AND m.estado <> 'RETIRADO' AND s.periodo_id = v_periodo AND s.curso_id = v_curso
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'YA_MATRICULADO|El estudiante ya está matriculado en este curso durante el periodo.';
  END IF;

  -- Regla 3: vacantes disponibles.
  SELECT COUNT(*) INTO v_ocupados FROM matriculas WHERE seccion_id = p_seccion_id AND estado <> 'RETIRADO';
  IF v_ocupados >= v_cupo THEN
    SET v_mensaje = CONCAT('SIN_VACANTES|La sección no tiene vacantes (cupo de ', v_cupo, ').');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- Regla 4: prerrequisito aprobado en un acta cerrada.
  IF v_prerrequisito IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM matriculas m JOIN secciones s ON s.id = m.seccion_id
    WHERE m.estudiante_id = p_estudiante_id AND s.curso_id = v_prerrequisito AND m.estado = 'APROBADO'
  ) THEN
    SELECT CONCAT('PRERREQUISITO_PENDIENTE|Primero debe aprobar ', codigo, ' · ', nombre, '.') INTO v_mensaje FROM cursos WHERE id = v_prerrequisito;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- Regla 5: sin cruce de horario con otras matrículas del periodo.
  SELECT CONCAT(c.nombre, ' (', ELT(s.dia, 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'), ' ',
      TIME_FORMAT(s.hora_inicio, '%H:%i'), '–', TIME_FORMAT(s.hora_fin, '%H:%i'), ')') INTO v_choque
  FROM matriculas m JOIN secciones s ON s.id = m.seccion_id JOIN cursos c ON c.id = s.curso_id
  WHERE m.estudiante_id = p_estudiante_id AND m.estado <> 'RETIRADO' AND s.periodo_id = v_periodo
    AND s.dia = v_dia AND s.hora_inicio < v_fin AND v_inicio < s.hora_fin
  LIMIT 1;
  IF v_choque IS NOT NULL THEN
    SET v_mensaje = CONCAT('CRUCE_HORARIO|El horario se cruza con ', v_choque, '.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- Regla 6: tope de créditos del periodo.
  SELECT COALESCE(SUM(c.creditos), 0) INTO v_creditos_actuales
  FROM matriculas m JOIN secciones s ON s.id = m.seccion_id JOIN cursos c ON c.id = s.curso_id
  WHERE m.estudiante_id = p_estudiante_id AND m.estado <> 'RETIRADO' AND s.periodo_id = v_periodo;
  IF v_creditos_actuales + v_creditos > v_max_creditos THEN
    SET v_mensaje = CONCAT('LIMITE_CREDITOS|Con este curso sumaría ', v_creditos_actuales + v_creditos, ' créditos; el máximo del periodo es ', v_max_creditos, '.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  SELECT id INTO v_existente FROM matriculas WHERE estudiante_id = p_estudiante_id AND seccion_id = p_seccion_id;
  IF v_existente IS NULL THEN
    INSERT INTO matriculas (estudiante_id, seccion_id) VALUES (p_estudiante_id, p_seccion_id);
    SET v_id = LAST_INSERT_ID();
  ELSE
    UPDATE matriculas SET estado = 'MATRICULADO', retirado_en = NULL, promedio_final = NULL WHERE id = v_existente;
    SET v_id = v_existente;
  END IF;
  CALL sp_auditar(p_actor, 'MATRICULAR', 'matriculas', v_id, JSON_OBJECT('estudiante_id', p_estudiante_id, 'seccion_id', p_seccion_id));
  COMMIT;
  CALL sp_consultar_matricula(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_retirar_matricula$$
CREATE PROCEDURE sp_retirar_matricula(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_estado VARCHAR(12);
  DECLARE v_cerrada DATETIME;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT m.estado, s.acta_cerrada_en INTO v_estado, v_cerrada
  FROM matriculas m JOIN secciones s ON s.id = m.seccion_id WHERE m.id = p_id FOR UPDATE;
  IF v_estado IS NOT NULL THEN
    IF v_cerrada IS NOT NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_CERRADA|No se puede retirar: el acta de la sección está cerrada.';
    END IF;
    IF v_estado <> 'MATRICULADO' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'YA_RETIRADO|La matrícula ya figura como retirada.';
    END IF;
    UPDATE matriculas SET estado = 'RETIRADO', retirado_en = UTC_TIMESTAMP() WHERE id = p_id;
    CALL sp_auditar(p_actor, 'RETIRAR', 'matriculas', p_id, NULL);
  END IF;
  COMMIT;
  CALL sp_consultar_matricula(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_matricula$$
CREATE PROCEDURE sp_eliminar_matricula(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('estudiante_id', estudiante_id, 'seccion_id', seccion_id, 'estado', estado) INTO v_antes FROM matriculas WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL AND JSON_UNQUOTE(JSON_EXTRACT(v_antes, '$.estado')) IN ('APROBADO', 'DESAPROBADO') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_CERRADA|Una matrícula con nota final forma parte del historial y no se elimina.';
  END IF;
  DELETE FROM matriculas WHERE id = p_id;
  SET v_filas = ROW_COUNT();
  IF v_filas > 0 THEN CALL sp_auditar(p_actor, 'ELIMINAR', 'matriculas', p_id, v_antes); END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

-- ---------------------------------------------------------------------------
-- Evaluaciones de una sección
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_validar_acta_abierta$$
CREATE PROCEDURE sp_validar_acta_abierta(IN p_seccion_id INT UNSIGNED)
BEGIN
  DECLARE v_cerrada DATETIME;
  DECLARE v_estado VARCHAR(12);
  SELECT s.acta_cerrada_en, p.estado INTO v_cerrada, v_estado
  FROM secciones s JOIN periodos p ON p.id = s.periodo_id WHERE s.id = p_seccion_id;
  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|La sección no existe.';
  ELSEIF v_cerrada IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_CERRADA|El acta de la sección está cerrada; las notas ya no se modifican.';
  ELSEIF v_estado = 'CERRADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PERIODO_CERRADO|El periodo está cerrado.';
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_consultar_evaluacion$$
CREATE PROCEDURE sp_consultar_evaluacion(IN p_id INT UNSIGNED)
BEGIN
  SELECT e.*, s.docente_id FROM evaluaciones e JOIN secciones s ON s.id = e.seccion_id WHERE e.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_validar_pesos$$
CREATE PROCEDURE sp_validar_pesos(IN p_seccion_id INT UNSIGNED, IN p_excluir_id INT UNSIGNED, IN p_peso DECIMAL(5,2))
BEGIN
  DECLARE v_total DECIMAL(6,2);
  DECLARE v_mensaje VARCHAR(255);
  SELECT COALESCE(SUM(peso), 0) + p_peso INTO v_total FROM evaluaciones WHERE seccion_id = p_seccion_id AND id <> COALESCE(p_excluir_id, 0);
  IF v_total > 100 THEN
    SET v_mensaje = CONCAT('PESO_EXCEDIDO|Los pesos sumarían ', TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM v_total)), ' %; el máximo es 100 %.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_evaluacion$$
CREATE PROCEDURE sp_registrar_evaluacion(IN p_actor INT UNSIGNED, IN p_seccion_id INT UNSIGNED, IN p_nombre VARCHAR(80), IN p_peso DECIMAL(5,2))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT id INTO v_id FROM secciones WHERE id = p_seccion_id FOR UPDATE;
  CALL sp_validar_acta_abierta(p_seccion_id);
  CALL sp_validar_pesos(p_seccion_id, NULL, p_peso);
  INSERT INTO evaluaciones (seccion_id, nombre, peso, orden)
  SELECT p_seccion_id, p_nombre, p_peso, COALESCE(MAX(orden), 0) + 1 FROM evaluaciones WHERE seccion_id = p_seccion_id;
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'evaluaciones', v_id, JSON_OBJECT('seccion_id', p_seccion_id, 'nombre', p_nombre, 'peso', p_peso));
  COMMIT;
  CALL sp_consultar_evaluacion(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_evaluacion$$
CREATE PROCEDURE sp_actualizar_evaluacion(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_nombre VARCHAR(80), IN p_peso DECIMAL(5,2))
BEGIN
  DECLARE v_seccion INT UNSIGNED;
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT seccion_id, JSON_OBJECT('nombre', nombre, 'peso', peso) INTO v_seccion, v_antes FROM evaluaciones WHERE id = p_id FOR UPDATE;
  IF v_seccion IS NOT NULL THEN
    CALL sp_validar_acta_abierta(v_seccion);
    CALL sp_validar_pesos(v_seccion, p_id, p_peso);
    UPDATE evaluaciones SET nombre = p_nombre, peso = p_peso WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'evaluaciones', p_id, JSON_OBJECT('antes', v_antes, 'despues', JSON_OBJECT('nombre', p_nombre, 'peso', p_peso)));
  END IF;
  COMMIT;
  CALL sp_consultar_evaluacion(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_evaluacion$$
CREATE PROCEDURE sp_eliminar_evaluacion(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_seccion INT UNSIGNED;
  DECLARE v_antes JSON;
  DECLARE v_notas INT DEFAULT 0;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT seccion_id, JSON_OBJECT('seccion_id', seccion_id, 'nombre', nombre, 'peso', peso) INTO v_seccion, v_antes FROM evaluaciones WHERE id = p_id FOR UPDATE;
  IF v_seccion IS NOT NULL THEN
    CALL sp_validar_acta_abierta(v_seccion);
    DELETE FROM notas WHERE evaluacion_id = p_id;
    SET v_notas = ROW_COUNT();
    DELETE FROM evaluaciones WHERE id = p_id;
    SET v_filas = ROW_COUNT();
    CALL sp_auditar(p_actor, 'ELIMINAR', 'evaluaciones', p_id, JSON_SET(v_antes, '$.notas_eliminadas', v_notas));
  END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

-- ---------------------------------------------------------------------------
-- Notas
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_listar_notas$$
CREATE PROCEDURE sp_listar_notas(IN p_busqueda VARCHAR(100), IN p_seccion_id INT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT n.* FROM vw_notas_detalle n
  WHERE (p_seccion_id = 0 OR n.seccion_id = p_seccion_id)
    AND (p_docente_id = 0 OR n.docente_id = p_docente_id)
    AND (p_busqueda = '' OR CONCAT_WS(' ', n.dni, n.estudiante, n.curso, n.evaluacion, n.periodo) LIKE v_patron ESCAPE '!')
  ORDER BY n.id DESC
  LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM vw_notas_detalle n
  WHERE (p_seccion_id = 0 OR n.seccion_id = p_seccion_id)
    AND (p_docente_id = 0 OR n.docente_id = p_docente_id)
    AND (p_busqueda = '' OR CONCAT_WS(' ', n.dni, n.estudiante, n.curso, n.evaluacion, n.periodo) LIKE v_patron ESCAPE '!');
END$$

DROP PROCEDURE IF EXISTS sp_consultar_nota$$
CREATE PROCEDURE sp_consultar_nota(IN p_id INT UNSIGNED)
BEGIN
  SELECT n.* FROM vw_notas_detalle n WHERE n.id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_validar_nota$$
CREATE PROCEDURE sp_validar_nota(IN p_matricula_id INT UNSIGNED, IN p_evaluacion_id INT UNSIGNED)
BEGIN
  DECLARE v_seccion_matricula INT UNSIGNED;
  DECLARE v_seccion_evaluacion INT UNSIGNED;
  DECLARE v_estado VARCHAR(12);
  SELECT seccion_id, estado INTO v_seccion_matricula, v_estado FROM matriculas WHERE id = p_matricula_id;
  SELECT seccion_id INTO v_seccion_evaluacion FROM evaluaciones WHERE id = p_evaluacion_id;
  IF v_seccion_matricula IS NULL OR v_seccion_evaluacion IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|La matrícula o la evaluación no existen.';
  ELSEIF v_seccion_matricula <> v_seccion_evaluacion THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|La evaluación no pertenece a la sección de la matrícula.';
  ELSEIF v_estado <> 'MATRICULADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'MATRICULA_INACTIVA|Solo se registran notas de matrículas vigentes.';
  END IF;
  CALL sp_validar_acta_abierta(v_seccion_matricula);
END$$

DROP PROCEDURE IF EXISTS sp_registrar_nota$$
CREATE PROCEDURE sp_registrar_nota(IN p_actor INT UNSIGNED, IN p_matricula_id INT UNSIGNED, IN p_evaluacion_id INT UNSIGNED, IN p_calificacion DECIMAL(4,2))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  CALL sp_validar_nota(p_matricula_id, p_evaluacion_id);
  INSERT INTO notas (matricula_id, evaluacion_id, calificacion) VALUES (p_matricula_id, p_evaluacion_id, p_calificacion);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'notas', v_id, JSON_OBJECT('matricula_id', p_matricula_id, 'evaluacion_id', p_evaluacion_id, 'calificacion', p_calificacion));
  COMMIT;
  CALL sp_consultar_nota(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_nota$$
CREATE PROCEDURE sp_actualizar_nota(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_matricula_id INT UNSIGNED, IN p_evaluacion_id INT UNSIGNED, IN p_calificacion DECIMAL(4,2))
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_seccion INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('matricula_id', n.matricula_id, 'evaluacion_id', n.evaluacion_id, 'calificacion', n.calificacion), m.seccion_id
  INTO v_antes, v_seccion FROM notas n JOIN matriculas m ON m.id = n.matricula_id WHERE n.id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    CALL sp_validar_acta_abierta(v_seccion);
    CALL sp_validar_nota(p_matricula_id, p_evaluacion_id);
    UPDATE notas SET matricula_id = p_matricula_id, evaluacion_id = p_evaluacion_id, calificacion = p_calificacion WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'notas', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('matricula_id', p_matricula_id, 'evaluacion_id', p_evaluacion_id, 'calificacion', p_calificacion)));
  END IF;
  COMMIT;
  CALL sp_consultar_nota(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_nota$$
CREATE PROCEDURE sp_eliminar_nota(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_seccion INT UNSIGNED;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('matricula_id', n.matricula_id, 'evaluacion_id', n.evaluacion_id, 'calificacion', n.calificacion), m.seccion_id
  INTO v_antes, v_seccion FROM notas n JOIN matriculas m ON m.id = n.matricula_id WHERE n.id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    CALL sp_validar_acta_abierta(v_seccion);
    DELETE FROM notas WHERE id = p_id;
    SET v_filas = ROW_COUNT();
    CALL sp_auditar(p_actor, 'ELIMINAR', 'notas', p_id, v_antes);
  END IF;
  SELECT v_filas AS eliminados;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_registro_seccion$$
CREATE PROCEDURE sp_registro_seccion(IN p_seccion_id INT UNSIGNED)
BEGIN
  -- 1) Sección, 2) evaluaciones, 3) estudiantes con promedios, 4) notas.
  SELECT s.* FROM vw_secciones_detalle s WHERE s.id = p_seccion_id;

  SELECT id, nombre, peso, orden FROM evaluaciones WHERE seccion_id = p_seccion_id ORDER BY orden, id;

  SELECT m.id AS matricula_id, m.estudiante_id, e.dni, e.apellidos, e.nombres, m.estado,
    v.promedio_parcial, v.promedio_acumulado, m.promedio_final, v.notas_registradas
  FROM matriculas m
  JOIN estudiantes e ON e.id = m.estudiante_id
  JOIN vw_promedios_matricula v ON v.matricula_id = m.id
  WHERE m.seccion_id = p_seccion_id AND m.estado <> 'RETIRADO'
  ORDER BY e.apellidos, e.nombres, m.id;

  SELECT n.matricula_id, n.evaluacion_id, n.calificacion
  FROM notas n JOIN matriculas m ON m.id = n.matricula_id
  WHERE m.seccion_id = p_seccion_id AND m.estado <> 'RETIRADO';
END$$

DROP PROCEDURE IF EXISTS sp_guardar_notas_seccion$$
CREATE PROCEDURE sp_guardar_notas_seccion(IN p_actor INT UNSIGNED, IN p_seccion_id INT UNSIGNED, IN p_notas JSON)
BEGIN
  -- p_notas: [{"matricula_id": 1, "evaluacion_id": 2, "calificacion": 15.5 | null}, …]
  -- null elimina la nota. Todo el lote se guarda o se rechaza completo.
  DECLARE v_invalidas INT DEFAULT 0;
  DECLARE v_guardadas INT DEFAULT 0;
  DECLARE v_eliminadas INT DEFAULT 0;
  DECLARE v_bloqueo INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  IF JSON_TYPE(p_notas) <> 'ARRAY' OR JSON_LENGTH(p_notas) = 0 OR JSON_LENGTH(p_notas) > 3000 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOTAS_INVALIDAS|Envía entre 1 y 3000 notas.';
  END IF;

  START TRANSACTION;
  SELECT id INTO v_bloqueo FROM secciones WHERE id = p_seccion_id FOR UPDATE;
  CALL sp_validar_acta_abierta(p_seccion_id);

  SELECT COUNT(*) INTO v_invalidas
  FROM JSON_TABLE(p_notas, '$[*]' COLUMNS (
    matricula_id INT UNSIGNED PATH '$.matricula_id' ERROR ON ERROR,
    evaluacion_id INT UNSIGNED PATH '$.evaluacion_id' ERROR ON ERROR,
    calificacion DECIMAL(5,2) PATH '$.calificacion' NULL ON EMPTY ERROR ON ERROR
  )) j
  LEFT JOIN matriculas m ON m.id = j.matricula_id AND m.seccion_id = p_seccion_id AND m.estado = 'MATRICULADO'
  LEFT JOIN evaluaciones e ON e.id = j.evaluacion_id AND e.seccion_id = p_seccion_id
  WHERE m.id IS NULL OR e.id IS NULL OR j.calificacion < 0 OR j.calificacion > 20;
  IF v_invalidas > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'NOTAS_INVALIDAS|Hay notas de estudiantes o evaluaciones que no pertenecen a la sección.';
  END IF;

  DELETE n FROM notas n
  JOIN JSON_TABLE(p_notas, '$[*]' COLUMNS (
    matricula_id INT UNSIGNED PATH '$.matricula_id',
    evaluacion_id INT UNSIGNED PATH '$.evaluacion_id',
    calificacion DECIMAL(5,2) PATH '$.calificacion' NULL ON EMPTY
  )) j ON j.matricula_id = n.matricula_id AND j.evaluacion_id = n.evaluacion_id
  WHERE j.calificacion IS NULL;
  SET v_eliminadas = ROW_COUNT();

  INSERT INTO notas (matricula_id, evaluacion_id, calificacion)
  SELECT j.matricula_id, j.evaluacion_id, j.calificacion
  FROM JSON_TABLE(p_notas, '$[*]' COLUMNS (
    matricula_id INT UNSIGNED PATH '$.matricula_id',
    evaluacion_id INT UNSIGNED PATH '$.evaluacion_id',
    calificacion DECIMAL(5,2) PATH '$.calificacion' NULL ON EMPTY
  )) j
  WHERE j.calificacion IS NOT NULL
  ON DUPLICATE KEY UPDATE calificacion = j.calificacion;
  SET v_guardadas = ROW_COUNT();

  CALL sp_auditar(p_actor, 'REGISTRAR_NOTAS', 'secciones', p_seccion_id,
    JSON_OBJECT('enviadas', JSON_LENGTH(p_notas), 'eliminadas', v_eliminadas));
  COMMIT;
  SELECT JSON_LENGTH(p_notas) AS procesadas, v_eliminadas AS eliminadas;
END$$

-- ---------------------------------------------------------------------------
-- Actas
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_cerrar_acta$$
CREATE PROCEDURE sp_cerrar_acta(IN p_actor INT UNSIGNED, IN p_seccion_id INT UNSIGNED)
BEGIN
  DECLARE v_pesos DECIMAL(6,2);
  DECLARE v_bloqueo INT UNSIGNED;
  DECLARE v_mensaje VARCHAR(255);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT id INTO v_bloqueo FROM secciones WHERE id = p_seccion_id FOR UPDATE;
  CALL sp_validar_acta_abierta(p_seccion_id);
  SELECT COALESCE(SUM(peso), 0) INTO v_pesos FROM evaluaciones WHERE seccion_id = p_seccion_id;
  IF v_pesos <> 100 THEN
    SET v_mensaje = CONCAT('PESOS_INCOMPLETOS|Los pesos de las evaluaciones suman ', TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM v_pesos)), ' %; deben sumar 100 %.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- Promedio final ponderado; una evaluación sin nota cuenta como 0. Se aprueba con 11.
  UPDATE matriculas m
  LEFT JOIN (
    SELECT n.matricula_id, ROUND(SUM(n.calificacion * e.peso) / 100, 2) AS promedio
    FROM notas n JOIN evaluaciones e ON e.id = n.evaluacion_id
    WHERE e.seccion_id = p_seccion_id GROUP BY n.matricula_id
  ) x ON x.matricula_id = m.id
  SET m.promedio_final = COALESCE(x.promedio, 0),
      m.estado = IF(COALESCE(x.promedio, 0) >= 11, 'APROBADO', 'DESAPROBADO')
  WHERE m.seccion_id = p_seccion_id AND m.estado = 'MATRICULADO';

  UPDATE secciones SET acta_cerrada_en = UTC_TIMESTAMP(), acta_cerrada_por = p_actor WHERE id = p_seccion_id;
  CALL sp_auditar(p_actor, 'CERRAR_ACTA', 'secciones', p_seccion_id, JSON_OBJECT(
    'aprobados', (SELECT COUNT(*) FROM matriculas WHERE seccion_id = p_seccion_id AND estado = 'APROBADO'),
    'desaprobados', (SELECT COUNT(*) FROM matriculas WHERE seccion_id = p_seccion_id AND estado = 'DESAPROBADO')));
  COMMIT;
  CALL sp_consultar_seccion(p_seccion_id);
END$$

DROP PROCEDURE IF EXISTS sp_reabrir_acta$$
CREATE PROCEDURE sp_reabrir_acta(IN p_actor INT UNSIGNED, IN p_seccion_id INT UNSIGNED)
BEGIN
  DECLARE v_cerrada DATETIME;
  DECLARE v_estado VARCHAR(12);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT s.acta_cerrada_en, p.estado INTO v_cerrada, v_estado
  FROM secciones s JOIN periodos p ON p.id = s.periodo_id WHERE s.id = p_seccion_id FOR UPDATE;
  IF v_estado IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|La sección no existe.';
  ELSEIF v_cerrada IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_ABIERTA|El acta ya está abierta.';
  ELSEIF v_estado = 'CERRADO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PERIODO_CERRADO|No se reabren actas de un periodo cerrado.';
  END IF;
  UPDATE matriculas SET estado = 'MATRICULADO', promedio_final = NULL
  WHERE seccion_id = p_seccion_id AND estado IN ('APROBADO', 'DESAPROBADO');
  UPDATE secciones SET acta_cerrada_en = NULL, acta_cerrada_por = NULL WHERE id = p_seccion_id;
  CALL sp_auditar(p_actor, 'REABRIR_ACTA', 'secciones', p_seccion_id, NULL);
  COMMIT;
  CALL sp_consultar_seccion(p_seccion_id);
END$$

-- ---------------------------------------------------------------------------
-- Reportes (los consume el servicio Express)
-- ---------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS sp_periodo_vigente$$
CREATE PROCEDURE sp_periodo_vigente(IN p_periodo_id INT UNSIGNED)
BEGIN
  -- Si no se indica periodo, toma el abierto más reciente o, en su defecto, el último.
  SELECT p.* FROM periodos p
  WHERE (p_periodo_id > 0 AND p.id = p_periodo_id) OR p_periodo_id = 0
  ORDER BY p.estado = 'ABIERTO' DESC, p.fecha_inicio DESC, p.id DESC
  LIMIT 1;
END$$

DROP PROCEDURE IF EXISTS sp_resumen_academico$$
CREATE PROCEDURE sp_resumen_academico(IN p_periodo_id INT UNSIGNED)
BEGIN
  -- 1) totales e indicadores del periodo, 2) ocupación de secciones.
  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  SELECT
    (SELECT COUNT(*) FROM estudiantes) AS estudiantes,
    (SELECT COUNT(*) FROM docentes) AS docentes,
    (SELECT COUNT(*) FROM cursos) AS cursos,
    (SELECT COUNT(*) FROM secciones WHERE periodo_id = p_periodo_id) AS secciones,
    COUNT(v.matricula_id) AS matriculas,
    COUNT(DISTINCT v.estudiante_id) AS estudiantes_matriculados,
    (SELECT COUNT(*) FROM notas n JOIN matriculas m ON m.id = n.matricula_id JOIN secciones s ON s.id = m.seccion_id
      WHERE s.periodo_id = p_periodo_id AND m.estado <> 'RETIRADO') AS notas,
    ROUND(AVG(COALESCE(v.promedio_final, v.promedio_parcial)), 2) AS promedio,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) < 11 THEN 1 END) AS en_riesgo,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) >= 11 AND COALESCE(v.promedio_final, v.promedio_parcial) < 14 THEN 1 END) AS suficiente,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) >= 14 AND COALESCE(v.promedio_final, v.promedio_parcial) < 17 THEN 1 END) AS bueno,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) >= 17 THEN 1 END) AS destacado,
    COUNT(CASE WHEN v.estado = 'APROBADO' THEN 1 END) AS aprobados,
    COUNT(CASE WHEN v.estado = 'DESAPROBADO' THEN 1 END) AS desaprobados,
    (SELECT COUNT(*) FROM secciones WHERE periodo_id = p_periodo_id AND acta_cerrada_en IS NOT NULL) AS actas_cerradas
  FROM vw_promedios_matricula v
  JOIN secciones s ON s.id = v.seccion_id
  WHERE s.periodo_id = p_periodo_id AND v.estado <> 'RETIRADO';

  SELECT s.id, s.curso_codigo, s.curso, s.codigo, s.docente, s.matriculados, s.cupo, s.acta_cerrada
  FROM vw_secciones_detalle s
  WHERE s.periodo_id = p_periodo_id
  ORDER BY s.matriculados / s.cupo DESC, s.curso
  LIMIT 8;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_resumen_docente$$
CREATE PROCEDURE sp_resumen_docente(IN p_docente_id INT UNSIGNED, IN p_periodo_id INT UNSIGNED)
BEGIN
  SELECT s.id, s.curso_codigo, s.curso, s.codigo, s.aula, s.dia_nombre, s.hora_inicio, s.hora_fin,
    s.matriculados, s.cupo, s.acta_cerrada,
    (SELECT COUNT(*) FROM evaluaciones e WHERE e.seccion_id = s.id) AS evaluaciones,
    (SELECT COALESCE(SUM(peso), 0) FROM evaluaciones e WHERE e.seccion_id = s.id) AS pesos,
    (SELECT COUNT(*) FROM notas n JOIN matriculas m ON m.id = n.matricula_id WHERE m.seccion_id = s.id AND m.estado <> 'RETIRADO') AS notas_registradas,
    (SELECT ROUND(AVG(COALESCE(v.promedio_final, v.promedio_parcial)), 2) FROM vw_promedios_matricula v
      WHERE v.seccion_id = s.id AND v.estado <> 'RETIRADO') AS promedio
  FROM vw_secciones_detalle s
  WHERE s.docente_id = p_docente_id AND s.periodo_id = p_periodo_id
  ORDER BY s.dia, s.hora_inicio;
END$$

DROP PROCEDURE IF EXISTS sp_boleta_estudiante$$
CREATE PROCEDURE sp_boleta_estudiante(IN p_estudiante_id INT UNSIGNED, IN p_periodo_id INT UNSIGNED)
BEGIN
  -- 1) estudiante, 2) cursos del periodo, 3) notas por evaluación.
  SELECT e.id, e.dni, e.nombres, e.apellidos, e.correo FROM estudiantes e WHERE e.id = p_estudiante_id;

  SELECT m.id AS matricula_id, m.curso_codigo, m.curso, m.creditos, m.seccion, m.docente, m.horario, m.aula,
    m.estado, m.promedio_parcial, m.promedio_final, m.acta_cerrada
  FROM vw_matriculas_detalle m
  WHERE m.estudiante_id = p_estudiante_id AND m.periodo_id = p_periodo_id AND m.estado <> 'RETIRADO'
  ORDER BY m.curso;

  SELECT n.matricula_id, ev.nombre AS evaluacion, ev.peso, n.calificacion
  FROM notas n
  JOIN evaluaciones ev ON ev.id = n.evaluacion_id
  JOIN matriculas m ON m.id = n.matricula_id
  JOIN secciones s ON s.id = m.seccion_id
  WHERE m.estudiante_id = p_estudiante_id AND s.periodo_id = p_periodo_id AND m.estado <> 'RETIRADO'
  ORDER BY n.matricula_id, ev.orden, ev.id;
END$$

DROP PROCEDURE IF EXISTS sp_historial_estudiante$$
CREATE PROCEDURE sp_historial_estudiante(IN p_estudiante_id INT UNSIGNED)
BEGIN
  SELECT m.periodo, m.periodo_id, m.curso_codigo, m.curso, m.creditos, m.seccion, m.estado,
    m.promedio_parcial, m.promedio_final
  FROM vw_matriculas_detalle m
  WHERE m.estudiante_id = p_estudiante_id
  ORDER BY m.periodo_id DESC, m.curso;
END$$

DROP PROCEDURE IF EXISTS sp_ranking_periodo$$
CREATE PROCEDURE sp_ranking_periodo(IN p_periodo_id INT UNSIGNED, IN p_limite INT UNSIGNED)
BEGIN
  -- Promedio ponderado por créditos con la nota final o, si el acta sigue abierta, la parcial.
  SELECT RANK() OVER (ORDER BY r.promedio DESC) AS puesto, r.*
  FROM (
    SELECT m.estudiante_id, m.dni, m.estudiante, COUNT(*) AS cursos, SUM(m.creditos) AS creditos,
      ROUND(SUM(COALESCE(m.promedio_final, m.promedio_parcial) * m.creditos) / SUM(m.creditos), 2) AS promedio
    FROM vw_matriculas_detalle m
    WHERE m.periodo_id = p_periodo_id AND m.estado <> 'RETIRADO' AND COALESCE(m.promedio_final, m.promedio_parcial) IS NOT NULL
    GROUP BY m.estudiante_id, m.dni, m.estudiante
  ) r
  ORDER BY r.promedio DESC, r.estudiante
  LIMIT p_limite;
END$$

DROP PROCEDURE IF EXISTS sp_promedios_notas$$

DELIMITER ;

INSERT INTO schema_migrations (version, checksum) VALUES ('003_enterprise', 'b8cf562bef426fce1d865b2dafe1d0defe469dafb313709ea23c1046a17717f9');

-- ============================================================================
-- 004_facultades · 004_facultades_esquema.sql
-- ============================================================================

-- Catálogos universitarios y clasificación de los registros existentes.
CREATE TABLE facultades (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(16) NOT NULL UNIQUE,
  nombre VARCHAR(120) NOT NULL UNIQUE,
  decano VARCHAR(120) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE carreras (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  facultad_id INT UNSIGNED NOT NULL,
  codigo VARCHAR(16) NOT NULL UNIQUE,
  nombre VARCHAR(120) NOT NULL,
  ciclos TINYINT UNSIGNED NOT NULL,
  CONSTRAINT uq_carrera_facultad_nombre UNIQUE (facultad_id, nombre),
  CONSTRAINT ck_carreras_ciclos CHECK (ciclos BETWEEN 1 AND 16),
  CONSTRAINT fk_carreras_facultad FOREIGN KEY (facultad_id) REFERENCES facultades(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE plan_estudios (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  carrera_id INT UNSIGNED NOT NULL,
  curso_id INT UNSIGNED NOT NULL,
  ciclo TINYINT UNSIGNED NOT NULL,
  tipo ENUM('OBLIGATORIO', 'ELECTIVO') NOT NULL DEFAULT 'OBLIGATORIO',
  CONSTRAINT uq_plan_carrera_curso UNIQUE (carrera_id, curso_id),
  CONSTRAINT ck_plan_ciclo CHECK (ciclo BETWEEN 1 AND 16),
  CONSTRAINT fk_plan_carrera FOREIGN KEY (carrera_id) REFERENCES carreras(id) ON DELETE RESTRICT,
  CONSTRAINT fk_plan_curso FOREIGN KEY (curso_id) REFERENCES cursos(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO facultades (codigo, nombre) VALUES ('ING', 'Ingeniería');
INSERT INTO carreras (facultad_id, codigo, nombre, ciclos)
SELECT id, 'ICI', 'Ingeniería de Computación e Informática', 10 FROM facultades WHERE codigo = 'ING';

ALTER TABLE estudiantes
  ADD COLUMN carrera_id INT UNSIGNED NULL,
  ADD CONSTRAINT fk_estudiante_carrera FOREIGN KEY (carrera_id) REFERENCES carreras(id) ON DELETE RESTRICT;
ALTER TABLE cursos
  ADD COLUMN facultad_id INT UNSIGNED NULL,
  ADD COLUMN especialidad VARCHAR(100) NULL,
  ADD CONSTRAINT fk_curso_facultad FOREIGN KEY (facultad_id) REFERENCES facultades(id) ON DELETE RESTRICT;

UPDATE estudiantes e CROSS JOIN carreras c
SET e.carrera_id = c.id WHERE c.codigo = 'ICI';

UPDATE cursos c JOIN docentes d ON d.id = c.docente_id CROSS JOIN facultades f
SET c.facultad_id = f.id, c.especialidad = d.especialidad WHERE f.codigo = 'ING';

INSERT INTO plan_estudios (carrera_id, curso_id, ciclo)
SELECT r.id, c.id, IF(c.prerrequisito_id IS NULL, 1, 2)
FROM carreras r CROSS JOIN cursos c WHERE r.codigo = 'ICI';

ALTER TABLE estudiantes MODIFY carrera_id INT UNSIGNED NOT NULL;
ALTER TABLE cursos MODIFY facultad_id INT UNSIGNED NOT NULL;

CREATE VIEW vw_carreras AS
SELECT r.*, f.nombre AS facultad
FROM carreras r JOIN facultades f ON f.id = r.facultad_id;

CREATE VIEW vw_estudiantes_universidad AS
SELECT e.*, r.nombre AS carrera, r.facultad_id, r.facultad
FROM estudiantes e JOIN vw_carreras r ON r.id = e.carrera_id;

CREATE VIEW vw_cursos_universidad AS
SELECT c.*, f.nombre AS facultad, CONCAT_WS(' ', d.nombres, d.apellidos) AS docente, pr.nombre AS prerrequisito
FROM cursos c JOIN facultades f ON f.id = c.facultad_id
JOIN docentes d ON d.id = c.docente_id
LEFT JOIN cursos pr ON pr.id = c.prerrequisito_id;

CREATE VIEW vw_plan_estudios AS
SELECT p.*, r.nombre AS carrera, r.facultad_id, c.codigo AS curso_codigo, c.nombre AS curso, c.creditos
FROM plan_estudios p JOIN carreras r ON r.id = p.carrera_id JOIN cursos c ON c.id = p.curso_id;

-- ============================================================================
-- 004_facultades · 004_facultades_procedimientos.sql
-- ============================================================================

-- Catálogos académicos, reglas de asignación y matrícula e indicadores filtrados.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_listar_facultades$$
CREATE PROCEDURE sp_listar_facultades(IN p_busqueda VARCHAR(100), IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT f.*, (SELECT COUNT(*) FROM carreras r WHERE r.facultad_id = f.id) AS carreras FROM facultades f
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', f.codigo, f.nombre, f.decano) LIKE v_patron ESCAPE '!')
  ORDER BY f.nombre, f.id LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM facultades f
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', f.codigo, f.nombre, f.decano) LIKE v_patron ESCAPE '!');
END$$

DROP PROCEDURE IF EXISTS sp_consultar_facultad$$
CREATE PROCEDURE sp_consultar_facultad(IN p_id INT UNSIGNED)
BEGIN
  SELECT * FROM facultades WHERE id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_facultad$$
CREATE PROCEDURE sp_registrar_facultad(IN p_actor INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(120), IN p_decano VARCHAR(120))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO facultades (codigo, nombre, decano) VALUES (p_codigo, p_nombre, p_decano);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'facultades', v_id, JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'decano', p_decano));
  COMMIT;
  CALL sp_consultar_facultad(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_facultad$$
CREATE PROCEDURE sp_actualizar_facultad(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(120), IN p_decano VARCHAR(120))
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'decano', decano) INTO v_antes FROM facultades WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    UPDATE facultades SET codigo = p_codigo, nombre = p_nombre, decano = p_decano WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'facultades', p_id,
      JSON_OBJECT('antes', v_antes, 'despues', JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'decano', p_decano)));
  END IF;
  COMMIT;
  CALL sp_consultar_facultad(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_facultad$$
CREATE PROCEDURE sp_eliminar_facultad(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'decano', decano) INTO v_antes FROM facultades WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    DELETE FROM facultades WHERE id = p_id;
    SET v_filas = ROW_COUNT();
    CALL sp_auditar(p_actor, 'ELIMINAR', 'facultades', p_id, v_antes);
  END IF;
  COMMIT;
  SELECT v_filas AS eliminados;
END$$

DROP PROCEDURE IF EXISTS sp_opciones_facultades$$
CREATE PROCEDURE sp_opciones_facultades()
BEGIN
  SELECT id, CONCAT(codigo, ' · ', nombre) AS etiqueta FROM facultades ORDER BY nombre, id;
END$$

DROP PROCEDURE IF EXISTS sp_listar_carreras$$
CREATE PROCEDURE sp_listar_carreras(IN p_busqueda VARCHAR(100), IN p_facultad_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT r.*, (SELECT COUNT(*) FROM plan_estudios p WHERE p.carrera_id = r.id) AS cursos_plan FROM vw_carreras r
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', r.codigo, r.nombre, r.facultad) LIKE v_patron ESCAPE '!')
    AND (p_facultad_id = 0 OR r.facultad_id = p_facultad_id)
  ORDER BY r.nombre, r.id LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM vw_carreras r
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', r.codigo, r.nombre, r.facultad) LIKE v_patron ESCAPE '!')
    AND (p_facultad_id = 0 OR r.facultad_id = p_facultad_id);
END$$

DROP PROCEDURE IF EXISTS sp_consultar_carrera$$
CREATE PROCEDURE sp_consultar_carrera(IN p_id INT UNSIGNED)
BEGIN
  SELECT * FROM vw_carreras WHERE id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_carrera$$
CREATE PROCEDURE sp_registrar_carrera(IN p_actor INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(120), IN p_facultad_id INT UNSIGNED, IN p_ciclos TINYINT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO carreras (codigo, nombre, facultad_id, ciclos) VALUES (p_codigo, p_nombre, p_facultad_id, p_ciclos);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'carreras', v_id, JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'facultad_id', p_facultad_id, 'ciclos', p_ciclos));
  COMMIT;
  CALL sp_consultar_carrera(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_carrera$$
CREATE PROCEDURE sp_actualizar_carrera(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(120), IN p_facultad_id INT UNSIGNED, IN p_ciclos TINYINT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'facultad_id', facultad_id, 'ciclos', ciclos) INTO v_antes FROM carreras WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    IF EXISTS (SELECT 1 FROM plan_estudios WHERE carrera_id = p_id AND ciclo > p_ciclos) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CICLO_FUERA_DEL_PLAN|El plan conserva cursos en ciclos superiores.';
    END IF;
    UPDATE carreras SET codigo = p_codigo, nombre = p_nombre, facultad_id = p_facultad_id, ciclos = p_ciclos WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'carreras', p_id,
      JSON_OBJECT('antes', v_antes, 'despues', JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'facultad_id', p_facultad_id, 'ciclos', p_ciclos)));
  END IF;
  COMMIT;
  CALL sp_consultar_carrera(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_carrera$$
CREATE PROCEDURE sp_eliminar_carrera(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'facultad_id', facultad_id, 'ciclos', ciclos) INTO v_antes FROM carreras WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    DELETE FROM carreras WHERE id = p_id;
    SET v_filas = ROW_COUNT();
    CALL sp_auditar(p_actor, 'ELIMINAR', 'carreras', p_id, v_antes);
  END IF;
  COMMIT;
  SELECT v_filas AS eliminados;
END$$

DROP PROCEDURE IF EXISTS sp_opciones_carreras$$
CREATE PROCEDURE sp_opciones_carreras(IN p_facultad_id INT UNSIGNED)
BEGIN
  SELECT id, CONCAT(codigo, ' · ', nombre) AS etiqueta FROM carreras
  WHERE p_facultad_id = 0 OR facultad_id = p_facultad_id ORDER BY nombre, id;
END$$

DROP PROCEDURE IF EXISTS sp_validar_ciclo_plan$$
CREATE PROCEDURE sp_validar_ciclo_plan(IN p_carrera_id INT UNSIGNED, IN p_ciclo TINYINT UNSIGNED)
BEGIN
  DECLARE v_ciclos TINYINT UNSIGNED;
  SELECT ciclos INTO v_ciclos FROM carreras WHERE id = p_carrera_id FOR UPDATE;
  IF v_ciclos IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|La carrera seleccionada no existe.';
  END IF;
  IF p_ciclo NOT BETWEEN 1 AND v_ciclos THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CICLO_FUERA_DEL_PLAN|El ciclo debe estar dentro de la duración de la carrera.';
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_proteger_curso_en_plan$$
CREATE PROCEDURE sp_proteger_curso_en_plan(IN p_id INT UNSIGNED)
BEGIN
  IF EXISTS (
    SELECT 1 FROM plan_estudios pe JOIN estudiantes e ON e.carrera_id = pe.carrera_id
    JOIN matriculas m ON m.estudiante_id = e.id
    JOIN secciones s ON s.id = m.seccion_id AND s.curso_id = pe.curso_id
    JOIN periodos p ON p.id = s.periodo_id
    WHERE pe.id = p_id AND m.estado = 'MATRICULADO' AND p.estado = 'ABIERTO'
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CURSO_DEL_PLAN_EN_USO|Hay matrículas activas de esta carrera para el curso.';
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_listar_plan_estudios$$
CREATE PROCEDURE sp_listar_plan_estudios(IN p_busqueda VARCHAR(100), IN p_carrera_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT p.* FROM vw_plan_estudios p
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', p.curso_codigo, p.curso, p.carrera) LIKE v_patron ESCAPE '!')
    AND (p_carrera_id = 0 OR p.carrera_id = p_carrera_id)
  ORDER BY p.ciclo, p.curso, p.id LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM vw_plan_estudios p
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', p.curso_codigo, p.curso, p.carrera) LIKE v_patron ESCAPE '!')
    AND (p_carrera_id = 0 OR p.carrera_id = p_carrera_id);
END$$

DROP PROCEDURE IF EXISTS sp_consultar_item_plan$$
CREATE PROCEDURE sp_consultar_item_plan(IN p_id INT UNSIGNED)
BEGIN
  SELECT * FROM vw_plan_estudios WHERE id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_item_plan$$
CREATE PROCEDURE sp_registrar_item_plan(IN p_actor INT UNSIGNED, IN p_carrera_id INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_ciclo TINYINT UNSIGNED, IN p_tipo VARCHAR(11))
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  CALL sp_validar_ciclo_plan(p_carrera_id, p_ciclo);
  INSERT INTO plan_estudios (carrera_id, curso_id, ciclo, tipo) VALUES (p_carrera_id, p_curso_id, p_ciclo, p_tipo);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'plan_estudios', v_id, JSON_OBJECT('carrera_id', p_carrera_id, 'curso_id', p_curso_id, 'ciclo', p_ciclo, 'tipo', p_tipo));
  COMMIT;
  CALL sp_consultar_item_plan(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_item_plan$$
CREATE PROCEDURE sp_actualizar_item_plan(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_carrera_id INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_ciclo TINYINT UNSIGNED, IN p_tipo VARCHAR(11))
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('carrera_id', carrera_id, 'curso_id', curso_id, 'ciclo', ciclo, 'tipo', tipo) INTO v_antes FROM plan_estudios WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    CALL sp_validar_ciclo_plan(p_carrera_id, p_ciclo);
    IF EXISTS (SELECT 1 FROM plan_estudios WHERE id = p_id AND (carrera_id <> p_carrera_id OR curso_id <> p_curso_id)) THEN
      CALL sp_proteger_curso_en_plan(p_id);
    END IF;
    UPDATE plan_estudios SET carrera_id = p_carrera_id, curso_id = p_curso_id, ciclo = p_ciclo, tipo = p_tipo WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'plan_estudios', p_id,
      JSON_OBJECT('antes', v_antes, 'despues', JSON_OBJECT('carrera_id', p_carrera_id, 'curso_id', p_curso_id, 'ciclo', p_ciclo, 'tipo', p_tipo)));
  END IF;
  COMMIT;
  CALL sp_consultar_item_plan(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_eliminar_item_plan$$
CREATE PROCEDURE sp_eliminar_item_plan(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_filas INT DEFAULT 0;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('carrera_id', carrera_id, 'curso_id', curso_id, 'ciclo', ciclo, 'tipo', tipo) INTO v_antes FROM plan_estudios WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    CALL sp_proteger_curso_en_plan(p_id);
    DELETE FROM plan_estudios WHERE id = p_id;
    SET v_filas = ROW_COUNT();
    CALL sp_auditar(p_actor, 'ELIMINAR', 'plan_estudios', p_id, v_antes);
  END IF;
  COMMIT;
  SELECT v_filas AS eliminados;
END$$

DROP PROCEDURE IF EXISTS sp_listar_estudiantes$$
CREATE PROCEDURE sp_listar_estudiantes(IN p_busqueda VARCHAR(100), IN p_facultad_id INT UNSIGNED, IN p_carrera_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT e.* FROM vw_estudiantes_universidad e
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', e.dni, e.nombres, e.apellidos, e.carrera, e.facultad) LIKE v_patron ESCAPE '!')
    AND (p_facultad_id = 0 OR e.facultad_id = p_facultad_id) AND (p_carrera_id = 0 OR e.carrera_id = p_carrera_id)
  ORDER BY e.apellidos, e.nombres, e.id LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM vw_estudiantes_universidad e
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', e.dni, e.nombres, e.apellidos, e.carrera, e.facultad) LIKE v_patron ESCAPE '!')
    AND (p_facultad_id = 0 OR e.facultad_id = p_facultad_id) AND (p_carrera_id = 0 OR e.carrera_id = p_carrera_id);
END$$

DROP PROCEDURE IF EXISTS sp_consultar_estudiante$$
CREATE PROCEDURE sp_consultar_estudiante(IN p_id INT UNSIGNED)
BEGIN
  SELECT * FROM vw_estudiantes_universidad WHERE id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_estudiante$$
CREATE PROCEDURE sp_registrar_estudiante(IN p_actor INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150), IN p_carrera_id INT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO estudiantes (dni, nombres, apellidos, correo, carrera_id)
  VALUES (p_dni, p_nombres, p_apellidos, p_correo, COALESCE(p_carrera_id, (SELECT MIN(id) FROM carreras)));
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'estudiantes', v_id, JSON_OBJECT('dni', p_dni, 'nombres', p_nombres, 'apellidos', p_apellidos, 'carrera_id', (SELECT carrera_id FROM estudiantes WHERE id = v_id)));
  COMMIT;
  CALL sp_consultar_estudiante(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_estudiante$$
CREATE PROCEDURE sp_actualizar_estudiante(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150), IN p_carrera_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('dni', dni, 'nombres', nombres, 'apellidos', apellidos, 'correo', correo, 'carrera_id', carrera_id) INTO v_antes
  FROM estudiantes WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    UPDATE estudiantes SET dni = p_dni, nombres = p_nombres, apellidos = p_apellidos, correo = p_correo,
      carrera_id = COALESCE(p_carrera_id, carrera_id) WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'estudiantes', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('dni', p_dni, 'nombres', p_nombres, 'apellidos', p_apellidos, 'correo', p_correo, 'carrera_id', (SELECT carrera_id FROM estudiantes WHERE id = p_id))));
  END IF;
  COMMIT;
  CALL sp_consultar_estudiante(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_listar_cursos$$
CREATE PROCEDURE sp_listar_cursos(IN p_busqueda VARCHAR(100), IN p_facultad_id INT UNSIGNED, IN p_carrera_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_offset INT UNSIGNED)
BEGIN
  DECLARE v_patron VARCHAR(310) DEFAULT CONCAT('%', REPLACE(REPLACE(REPLACE(p_busqueda, '!', '!!'), '%', '!%'), '_', '!_'), '%');
  SELECT c.* FROM vw_cursos_universidad c
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', c.codigo, c.nombre, c.docente, c.facultad, c.especialidad) LIKE v_patron ESCAPE '!')
    AND (p_facultad_id = 0 OR c.facultad_id = p_facultad_id)
    AND (p_carrera_id = 0 OR EXISTS (SELECT 1 FROM plan_estudios p WHERE p.curso_id = c.id AND p.carrera_id = p_carrera_id))
  ORDER BY c.nombre, c.id LIMIT p_limite OFFSET p_offset;

  SELECT COUNT(*) AS total FROM vw_cursos_universidad c
  WHERE (p_busqueda = '' OR CONCAT_WS(' ', c.codigo, c.nombre, c.docente, c.facultad, c.especialidad) LIKE v_patron ESCAPE '!')
    AND (p_facultad_id = 0 OR c.facultad_id = p_facultad_id)
    AND (p_carrera_id = 0 OR EXISTS (SELECT 1 FROM plan_estudios p WHERE p.curso_id = c.id AND p.carrera_id = p_carrera_id));
END$$

DROP PROCEDURE IF EXISTS sp_consultar_curso$$
CREATE PROCEDURE sp_consultar_curso(IN p_id INT UNSIGNED)
BEGIN
  SELECT * FROM vw_cursos_universidad WHERE id = p_id;
END$$

DROP PROCEDURE IF EXISTS sp_validar_docente_curso$$
CREATE PROCEDURE sp_validar_docente_curso(IN p_curso_id INT UNSIGNED, IN p_docente_id INT UNSIGNED)
BEGIN
  DECLARE v_especialidad VARCHAR(100);
  SELECT especialidad INTO v_especialidad FROM docentes WHERE id = p_docente_id FOR SHARE;
  IF EXISTS (SELECT 1 FROM cursos WHERE id = p_curso_id AND especialidad IS NOT NULL AND especialidad <> v_especialidad) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ESPECIALIDAD_INCOMPATIBLE|La especialidad del docente debe coincidir con la del curso.';
  END IF;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_curso$$
CREATE PROCEDURE sp_registrar_curso(IN p_actor INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(100), IN p_creditos TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_prerrequisito_id INT UNSIGNED, IN p_facultad_id INT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  INSERT INTO cursos (codigo, nombre, creditos, docente_id, prerrequisito_id, facultad_id, especialidad)
  VALUES (p_codigo, p_nombre, p_creditos, p_docente_id, p_prerrequisito_id,
    COALESCE(p_facultad_id, (SELECT MIN(id) FROM facultades)), (SELECT especialidad FROM docentes WHERE id = p_docente_id));
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'cursos', v_id, JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'creditos', p_creditos, 'prerrequisito_id', p_prerrequisito_id, 'facultad_id', (SELECT facultad_id FROM cursos WHERE id = v_id)));
  COMMIT;
  CALL sp_consultar_curso(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_curso$$
CREATE PROCEDURE sp_actualizar_curso(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_codigo VARCHAR(16), IN p_nombre VARCHAR(100), IN p_creditos TINYINT UNSIGNED, IN p_docente_id INT UNSIGNED, IN p_prerrequisito_id INT UNSIGNED, IN p_facultad_id INT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  CALL sp_validar_prerrequisito(p_id, p_prerrequisito_id);
  START TRANSACTION;
  SELECT JSON_OBJECT('codigo', codigo, 'nombre', nombre, 'creditos', creditos, 'docente_id', docente_id, 'prerrequisito_id', prerrequisito_id, 'facultad_id', facultad_id) INTO v_antes
  FROM cursos WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    CALL sp_validar_docente_curso(p_id, p_docente_id);
    UPDATE cursos SET codigo = p_codigo, nombre = p_nombre, creditos = p_creditos, docente_id = p_docente_id, prerrequisito_id = p_prerrequisito_id,
      facultad_id = COALESCE(p_facultad_id, facultad_id),
      especialidad = COALESCE(especialidad, (SELECT especialidad FROM docentes WHERE id = p_docente_id))
    WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'cursos', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('codigo', p_codigo, 'nombre', p_nombre, 'creditos', p_creditos, 'docente_id', p_docente_id, 'prerrequisito_id', p_prerrequisito_id, 'facultad_id', (SELECT facultad_id FROM cursos WHERE id = p_id))));
  END IF;
  COMMIT;
  CALL sp_consultar_curso(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_docente$$
CREATE PROCEDURE sp_actualizar_docente(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_dni CHAR(8), IN p_nombres VARCHAR(100), IN p_apellidos VARCHAR(100), IN p_correo VARCHAR(150), IN p_especialidad VARCHAR(100))
BEGIN
  DECLARE v_antes JSON;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  SELECT JSON_OBJECT('dni', dni, 'nombres', nombres, 'apellidos', apellidos, 'correo', correo, 'especialidad', especialidad) INTO v_antes
  FROM docentes WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    IF JSON_UNQUOTE(JSON_EXTRACT(v_antes, '$.especialidad')) COLLATE utf8mb4_0900_ai_ci <> p_especialidad AND
      EXISTS (SELECT 1 FROM cursos c WHERE c.especialidad IS NOT NULL AND c.especialidad <> p_especialidad AND
        (c.docente_id = p_id OR EXISTS (SELECT 1 FROM secciones s WHERE s.curso_id = c.id AND s.docente_id = p_id))) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ESPECIALIDAD_INCOMPATIBLE|Reasigna las unidades incompatibles antes de cambiar la especialidad.';
    END IF;
    UPDATE docentes SET dni = p_dni, nombres = p_nombres, apellidos = p_apellidos, correo = p_correo, especialidad = p_especialidad WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'docentes', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('dni', p_dni, 'nombres', p_nombres, 'apellidos', p_apellidos, 'correo', p_correo, 'especialidad', p_especialidad)));
  END IF;
  SELECT d.* FROM docentes d WHERE d.id = p_id;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_registrar_seccion$$
CREATE PROCEDURE sp_registrar_seccion(IN p_actor INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_periodo_id INT UNSIGNED, IN p_codigo VARCHAR(4),
  IN p_docente_id INT UNSIGNED, IN p_aula VARCHAR(30), IN p_dia TINYINT UNSIGNED, IN p_hora_inicio TIME, IN p_hora_fin TIME, IN p_cupo SMALLINT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  CALL sp_validar_docente_curso(p_curso_id, p_docente_id);
  CALL sp_validar_horario_seccion(NULL, p_periodo_id, p_docente_id, p_aula, p_dia, p_hora_inicio, p_hora_fin);
  INSERT INTO secciones (curso_id, periodo_id, codigo, docente_id, aula, dia, hora_inicio, hora_fin, cupo)
  VALUES (p_curso_id, p_periodo_id, p_codigo, p_docente_id, p_aula, p_dia, p_hora_inicio, p_hora_fin, p_cupo);
  SET v_id = LAST_INSERT_ID();
  CALL sp_auditar(p_actor, 'CREAR', 'secciones', v_id, JSON_OBJECT('curso_id', p_curso_id, 'periodo_id', p_periodo_id, 'codigo', p_codigo, 'docente_id', p_docente_id));
  COMMIT;
  CALL sp_consultar_seccion(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_actualizar_seccion$$
CREATE PROCEDURE sp_actualizar_seccion(IN p_actor INT UNSIGNED, IN p_id INT UNSIGNED, IN p_curso_id INT UNSIGNED, IN p_periodo_id INT UNSIGNED, IN p_codigo VARCHAR(4),
  IN p_docente_id INT UNSIGNED, IN p_aula VARCHAR(30), IN p_dia TINYINT UNSIGNED, IN p_hora_inicio TIME, IN p_hora_fin TIME, IN p_cupo SMALLINT UNSIGNED)
BEGIN
  DECLARE v_antes JSON;
  DECLARE v_cerrada DATETIME;
  DECLARE v_matriculados INT DEFAULT 0;
  DECLARE v_mensaje VARCHAR(255);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  CALL sp_validar_docente_curso(p_curso_id, p_docente_id);
  SELECT JSON_OBJECT('curso_id', curso_id, 'periodo_id', periodo_id, 'codigo', codigo, 'docente_id', docente_id, 'aula', aula,
      'dia', dia, 'hora_inicio', hora_inicio, 'hora_fin', hora_fin, 'cupo', cupo), acta_cerrada_en
  INTO v_antes, v_cerrada FROM secciones WHERE id = p_id FOR UPDATE;
  IF v_antes IS NOT NULL THEN
    IF v_cerrada IS NOT NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_CERRADA|La sección tiene el acta cerrada y no admite cambios.';
    END IF;
    SELECT COUNT(*) INTO v_matriculados FROM matriculas WHERE seccion_id = p_id AND estado <> 'RETIRADO';
    IF v_matriculados > 0 AND (JSON_EXTRACT(v_antes, '$.curso_id') <> p_curso_id OR JSON_EXTRACT(v_antes, '$.periodo_id') <> p_periodo_id) THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'SECCION_CON_MATRICULAS|No se puede cambiar el curso ni el periodo de una sección con estudiantes matriculados.';
    END IF;
    IF p_cupo < v_matriculados THEN
      SET v_mensaje = CONCAT('CUPO_INSUFICIENTE|El cupo no puede ser menor que los ', v_matriculados, ' estudiantes matriculados.');
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
    CALL sp_validar_horario_seccion(p_id, p_periodo_id, p_docente_id, p_aula, p_dia, p_hora_inicio, p_hora_fin);
    UPDATE secciones SET curso_id = p_curso_id, periodo_id = p_periodo_id, codigo = p_codigo, docente_id = p_docente_id, aula = p_aula,
      dia = p_dia, hora_inicio = p_hora_inicio, hora_fin = p_hora_fin, cupo = p_cupo
    WHERE id = p_id;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'secciones', p_id, JSON_OBJECT('antes', v_antes,
      'despues', JSON_OBJECT('curso_id', p_curso_id, 'periodo_id', p_periodo_id, 'codigo', p_codigo, 'docente_id', p_docente_id, 'aula', p_aula,
        'dia', p_dia, 'hora_inicio', p_hora_inicio, 'hora_fin', p_hora_fin, 'cupo', p_cupo)));
  END IF;
  COMMIT;
  CALL sp_consultar_seccion(p_id);
END$$

DROP PROCEDURE IF EXISTS sp_registrar_matricula$$
CREATE PROCEDURE sp_registrar_matricula(IN p_actor INT UNSIGNED, IN p_estudiante_id INT UNSIGNED, IN p_seccion_id INT UNSIGNED)
BEGIN
  DECLARE v_id INT UNSIGNED;
  DECLARE v_estudiante INT UNSIGNED;
  DECLARE v_carrera INT UNSIGNED;
  DECLARE v_plan INT UNSIGNED;
  DECLARE v_periodo INT UNSIGNED;
  DECLARE v_periodo_estado VARCHAR(12);
  DECLARE v_cerrada DATETIME;
  DECLARE v_curso INT UNSIGNED;
  DECLARE v_cupo SMALLINT UNSIGNED;
  DECLARE v_dia TINYINT UNSIGNED;
  DECLARE v_inicio TIME;
  DECLARE v_fin TIME;
  DECLARE v_creditos TINYINT UNSIGNED;
  DECLARE v_max_creditos TINYINT UNSIGNED;
  DECLARE v_prerrequisito INT UNSIGNED;
  DECLARE v_ocupados INT DEFAULT 0;
  DECLARE v_creditos_actuales INT DEFAULT 0;
  DECLARE v_choque VARCHAR(160);
  DECLARE v_existente INT UNSIGNED;
  DECLARE v_mensaje VARCHAR(255);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;

  START TRANSACTION;
  -- Bloqueos: la sección (cupo) y el estudiante (cruces y créditos) se serializan.
  SELECT id, carrera_id INTO v_estudiante, v_carrera FROM estudiantes WHERE id = p_estudiante_id FOR UPDATE;
  IF v_estudiante IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|El estudiante seleccionado no existe.';
  END IF;
  SELECT s.periodo_id, p.estado, s.acta_cerrada_en, s.curso_id, s.cupo, s.dia, s.hora_inicio, s.hora_fin, c.creditos, p.max_creditos, c.prerrequisito_id
  INTO v_periodo, v_periodo_estado, v_cerrada, v_curso, v_cupo, v_dia, v_inicio, v_fin, v_creditos, v_max_creditos, v_prerrequisito
  FROM secciones s JOIN periodos p ON p.id = s.periodo_id JOIN cursos c ON c.id = s.curso_id
  WHERE s.id = p_seccion_id FOR UPDATE;
  IF v_periodo IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'REFERENCIA_INVALIDA|La sección seleccionada no existe.';
  END IF;

  -- Regla 1: solo en periodos abiertos y con acta abierta.
  IF v_periodo_estado <> 'ABIERTO' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'PERIODO_NO_ABIERTO|La matrícula solo procede en periodos con estado ABIERTO.';
  END IF;
  IF v_cerrada IS NOT NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'ACTA_CERRADA|La sección ya cerró su acta de notas.';
  END IF;

  -- El plan se bloquea en lectura hasta registrar la matrícula.
  SELECT id INTO v_plan FROM plan_estudios WHERE carrera_id = v_carrera AND curso_id = v_curso FOR SHARE;
  IF v_plan IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'CURSO_FUERA_DEL_PLAN|El curso no pertenece al plan de estudios de la carrera del estudiante.';
  END IF;

  -- Un curso una sola vez por periodo.
  IF EXISTS (
    SELECT 1 FROM matriculas m JOIN secciones s ON s.id = m.seccion_id
    WHERE m.estudiante_id = p_estudiante_id AND m.estado <> 'RETIRADO' AND s.periodo_id = v_periodo AND s.curso_id = v_curso
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'YA_MATRICULADO|El estudiante ya está matriculado en este curso durante el periodo.';
  END IF;

  -- Regla 3: vacantes disponibles.
  SELECT COUNT(*) INTO v_ocupados FROM matriculas WHERE seccion_id = p_seccion_id AND estado <> 'RETIRADO';
  IF v_ocupados >= v_cupo THEN
    SET v_mensaje = CONCAT('SIN_VACANTES|La sección no tiene vacantes (cupo de ', v_cupo, ').');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- Regla 4: prerrequisito aprobado en un acta cerrada.
  IF v_prerrequisito IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM matriculas m JOIN secciones s ON s.id = m.seccion_id
    WHERE m.estudiante_id = p_estudiante_id AND s.curso_id = v_prerrequisito AND m.estado = 'APROBADO'
  ) THEN
    SELECT CONCAT('PRERREQUISITO_PENDIENTE|Primero debe aprobar ', codigo, ' · ', nombre, '.') INTO v_mensaje FROM cursos WHERE id = v_prerrequisito;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- Regla 5: sin cruce de horario con otras matrículas del periodo.
  SELECT CONCAT(c.nombre, ' (', ELT(s.dia, 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'), ' ',
      TIME_FORMAT(s.hora_inicio, '%H:%i'), '–', TIME_FORMAT(s.hora_fin, '%H:%i'), ')') INTO v_choque
  FROM matriculas m JOIN secciones s ON s.id = m.seccion_id JOIN cursos c ON c.id = s.curso_id
  WHERE m.estudiante_id = p_estudiante_id AND m.estado <> 'RETIRADO' AND s.periodo_id = v_periodo
    AND s.dia = v_dia AND s.hora_inicio < v_fin AND v_inicio < s.hora_fin
  LIMIT 1;
  IF v_choque IS NOT NULL THEN
    SET v_mensaje = CONCAT('CRUCE_HORARIO|El horario se cruza con ', v_choque, '.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  -- Regla 6: tope de créditos del periodo.
  SELECT COALESCE(SUM(c.creditos), 0) INTO v_creditos_actuales
  FROM matriculas m JOIN secciones s ON s.id = m.seccion_id JOIN cursos c ON c.id = s.curso_id
  WHERE m.estudiante_id = p_estudiante_id AND m.estado <> 'RETIRADO' AND s.periodo_id = v_periodo;
  IF v_creditos_actuales + v_creditos > v_max_creditos THEN
    SET v_mensaje = CONCAT('LIMITE_CREDITOS|Con este curso sumaría ', v_creditos_actuales + v_creditos, ' créditos; el máximo del periodo es ', v_max_creditos, '.');
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
  END IF;

  SELECT id INTO v_existente FROM matriculas WHERE estudiante_id = p_estudiante_id AND seccion_id = p_seccion_id;
  IF v_existente IS NULL THEN
    INSERT INTO matriculas (estudiante_id, seccion_id) VALUES (p_estudiante_id, p_seccion_id);
    SET v_id = LAST_INSERT_ID();
  ELSE
    UPDATE matriculas SET estado = 'MATRICULADO', retirado_en = NULL, promedio_final = NULL WHERE id = v_existente;
    SET v_id = v_existente;
  END IF;
  CALL sp_auditar(p_actor, 'MATRICULAR', 'matriculas', v_id, JSON_OBJECT('estudiante_id', p_estudiante_id, 'seccion_id', p_seccion_id));
  COMMIT;
  CALL sp_consultar_matricula(v_id);
END$$

DROP PROCEDURE IF EXISTS sp_resumen_academico$$
CREATE PROCEDURE sp_resumen_academico(IN p_periodo_id INT UNSIGNED, IN p_facultad_id INT UNSIGNED, IN p_carrera_id INT UNSIGNED)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY;
  WITH oferta AS (
    SELECT cs.id, cs.docente_id FROM cursos cs WHERE (p_facultad_id = 0 OR cs.facultad_id = p_facultad_id OR EXISTS (
      SELECT 1 FROM plan_estudios pe JOIN carreras r ON r.id = pe.carrera_id
      WHERE pe.curso_id = cs.id AND r.facultad_id = p_facultad_id))
    AND (p_carrera_id = 0 OR EXISTS (SELECT 1 FROM plan_estudios pe WHERE pe.curso_id = cs.id AND pe.carrera_id = p_carrera_id))
  )
  SELECT
    (SELECT COUNT(*) FROM vw_estudiantes_universidad WHERE (p_facultad_id = 0 OR facultad_id = p_facultad_id)
      AND (p_carrera_id = 0 OR carrera_id = p_carrera_id)) AS estudiantes,
    IF(p_facultad_id = 0 AND p_carrera_id = 0, (SELECT COUNT(*) FROM docentes),
      (SELECT COUNT(DISTINCT docente_id) FROM (
        SELECT docente_id FROM oferta UNION ALL
        SELECT s2.docente_id FROM secciones s2 JOIN oferta o ON o.id = s2.curso_id WHERE s2.periodo_id = p_periodo_id
      ) d)) AS docentes,
    (SELECT COUNT(*) FROM oferta) AS cursos,
    (SELECT COUNT(*) FROM secciones s2 JOIN oferta o ON o.id = s2.curso_id WHERE s2.periodo_id = p_periodo_id) AS secciones,
    COUNT(v.matricula_id) AS matriculas,
    COUNT(DISTINCT v.estudiante_id) AS estudiantes_matriculados,
    COALESCE(SUM(v.notas_registradas), 0) AS notas,
    ROUND(AVG(COALESCE(v.promedio_final, v.promedio_parcial)), 2) AS promedio,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) < 11 THEN 1 END) AS en_riesgo,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) >= 11 AND COALESCE(v.promedio_final, v.promedio_parcial) < 14 THEN 1 END) AS suficiente,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) >= 14 AND COALESCE(v.promedio_final, v.promedio_parcial) < 17 THEN 1 END) AS bueno,
    COUNT(CASE WHEN COALESCE(v.promedio_final, v.promedio_parcial) >= 17 THEN 1 END) AS destacado,
    COUNT(CASE WHEN v.estado = 'APROBADO' THEN 1 END) AS aprobados,
    COUNT(CASE WHEN v.estado = 'DESAPROBADO' THEN 1 END) AS desaprobados,
    (SELECT COUNT(*) FROM secciones s2 JOIN oferta o ON o.id = s2.curso_id
      WHERE s2.periodo_id = p_periodo_id AND s2.acta_cerrada_en IS NOT NULL) AS actas_cerradas
  FROM vw_promedios_matricula v
  JOIN secciones s ON s.id = v.seccion_id
  JOIN vw_estudiantes_universidad e ON e.id = v.estudiante_id
  WHERE s.periodo_id = p_periodo_id AND v.estado <> 'RETIRADO'
    AND (p_facultad_id = 0 OR e.facultad_id = p_facultad_id) AND (p_carrera_id = 0 OR e.carrera_id = p_carrera_id);

  SELECT s.id, s.curso_codigo, s.curso, s.codigo, s.docente, s.matriculados, s.cupo, s.acta_cerrada
  FROM vw_secciones_detalle s JOIN cursos cs ON cs.id = s.curso_id
  WHERE s.periodo_id = p_periodo_id AND (p_facultad_id = 0 OR cs.facultad_id = p_facultad_id OR EXISTS (
      SELECT 1 FROM plan_estudios pe JOIN carreras r ON r.id = pe.carrera_id
      WHERE pe.curso_id = cs.id AND r.facultad_id = p_facultad_id))
    AND (p_carrera_id = 0 OR EXISTS (SELECT 1 FROM plan_estudios pe WHERE pe.curso_id = cs.id AND pe.carrera_id = p_carrera_id))
  ORDER BY s.matriculados / s.cupo DESC, s.curso, s.id
  LIMIT 8;
  COMMIT;
END$$

DROP PROCEDURE IF EXISTS sp_ranking_periodo$$
CREATE PROCEDURE sp_ranking_periodo(IN p_periodo_id INT UNSIGNED, IN p_limite INT UNSIGNED, IN p_facultad_id INT UNSIGNED, IN p_carrera_id INT UNSIGNED)
BEGIN
  SELECT RANK() OVER (ORDER BY r.promedio DESC) AS puesto, r.*
  FROM (
    SELECT m.estudiante_id, m.dni, m.estudiante, e.carrera, e.facultad, COUNT(*) AS cursos, SUM(m.creditos) AS creditos,
      ROUND(SUM(COALESCE(m.promedio_final, m.promedio_parcial) * m.creditos) / SUM(m.creditos), 2) AS promedio
    FROM vw_matriculas_detalle m JOIN vw_estudiantes_universidad e ON e.id = m.estudiante_id
    WHERE m.periodo_id = p_periodo_id AND m.estado <> 'RETIRADO' AND COALESCE(m.promedio_final, m.promedio_parcial) IS NOT NULL
      AND (p_facultad_id = 0 OR e.facultad_id = p_facultad_id) AND (p_carrera_id = 0 OR e.carrera_id = p_carrera_id)
    GROUP BY m.estudiante_id, m.dni, m.estudiante, e.carrera, e.facultad
  ) r
  ORDER BY r.promedio DESC, r.estudiante, r.estudiante_id
  LIMIT p_limite;
END$$

DELIMITER ;

INSERT INTO schema_migrations (version, checksum) VALUES ('004_facultades', 'ef44bbb569ae70752b9d7bc1283edb00e26a9ba485cfa46db20984e99867eb7b');

-- ============================================================================
-- 005_configuracion · 005_configuracion.sql
-- ============================================================================

CREATE TABLE IF NOT EXISTS preferencias_usuario (
  usuario_id INT UNSIGNED PRIMARY KEY,
  tema ENUM('oscuro', 'claro', 'sistema') NOT NULL DEFAULT 'oscuro',
  densidad ENUM('comoda', 'compacta') NOT NULL DEFAULT 'comoda',
  CONSTRAINT fk_preferencias_usuario FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS configuracion_institucional (
  id TINYINT UNSIGNED PRIMARY KEY CHECK (id = 1),
  nombre VARCHAR(120) NOT NULL,
  logo MEDIUMBLOB NULL,
  revision INT UNSIGNED NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO configuracion_institucional (id, nombre) VALUES (1, 'ERP Académico');

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_consultar_preferencias$$
CREATE PROCEDURE sp_consultar_preferencias(IN p_usuario INT UNSIGNED)
BEGIN
  SELECT COALESCE(p.tema, 'oscuro') AS tema, COALESCE(p.densidad, 'comoda') AS densidad
  FROM usuarios u
  LEFT JOIN preferencias_usuario p ON p.usuario_id = u.id
  WHERE u.id = p_usuario;
END$$

DROP PROCEDURE IF EXISTS sp_guardar_preferencias$$
CREATE PROCEDURE sp_guardar_preferencias(IN p_usuario INT UNSIGNED, IN p_tema VARCHAR(10), IN p_densidad VARCHAR(10))
BEGIN
  INSERT INTO preferencias_usuario (usuario_id, tema, densidad) VALUES (p_usuario, p_tema, p_densidad)
  ON DUPLICATE KEY UPDATE tema = p_tema, densidad = p_densidad;
END$$

DROP PROCEDURE IF EXISTS sp_consultar_institucion$$
CREATE PROCEDURE sp_consultar_institucion()
BEGIN
  SELECT nombre, IF(logo IS NULL, 0, 1) AS logo_personalizado, revision
  FROM configuracion_institucional WHERE id = 1;
END$$

DROP PROCEDURE IF EXISTS sp_consultar_logo_institucional$$
CREATE PROCEDURE sp_consultar_logo_institucional()
BEGIN
  SELECT logo FROM configuracion_institucional WHERE id = 1;
END$$

DROP PROCEDURE IF EXISTS sp_guardar_institucion$$
CREATE PROCEDURE sp_guardar_institucion(
  IN p_actor INT UNSIGNED, IN p_nombre VARCHAR(120), IN p_cambiar_logo BOOLEAN, IN p_logo MEDIUMBLOB
)
BEGIN
  DECLARE v_nombre VARCHAR(120);
  DECLARE v_revision INT UNSIGNED;
  DECLARE v_logo_activo BOOLEAN;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT nombre, revision, logo IS NOT NULL INTO v_nombre, v_revision, v_logo_activo
    FROM configuracion_institucional WHERE id = 1 FOR UPDATE;

  IF BINARY v_nombre <> BINARY p_nombre OR p_cambiar_logo THEN
    UPDATE configuracion_institucional
    SET nombre = p_nombre, logo = IF(p_cambiar_logo, p_logo, logo), revision = revision + 1
    WHERE id = 1;
    SET v_revision = v_revision + 1;
    IF p_cambiar_logo THEN
      SET v_logo_activo = p_logo IS NOT NULL;
    END IF;
    CALL sp_auditar(p_actor, 'ACTUALIZAR', 'institucion', 1,
      JSON_OBJECT('nombre_anterior', v_nombre, 'nombre', p_nombre,
        'logo', IF(p_cambiar_logo, IF(v_logo_activo, 'personalizado', 'original'), 'sin cambios')));
  END IF;
  COMMIT;

  SELECT p_nombre AS nombre, IF(v_logo_activo, 1, 0) AS logo_personalizado, v_revision AS revision;
END$$

DELIMITER ;

INSERT INTO schema_migrations (version, checksum) VALUES ('005_configuracion', 'd1bda394c9a73a5f2840ed24a290646f2436cf1cde61d9b6870c717dad086bfe');

-- ============================================================================
-- 006_bloqueo_progresivo · 006_bloqueo_progresivo.sql
-- ============================================================================

-- Bloqueo de cuentas menos abusable. El control fino (5 fallos de la misma IP contra la misma
-- cuenta, 15 minutos) lo hace la aplicación; este umbral de la base solo frena ataques repartidos
-- entre muchas IP, por eso sube de 5 a 15 fallos consecutivos. Así un tercero ya no puede dejar
-- sin acceso a una cuenta ajena con cinco intentos.
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_registrar_intento$$
CREATE PROCEDURE sp_registrar_intento(IN p_usuario_id INT UNSIGNED, IN p_exito TINYINT, IN p_ip VARCHAR(45))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  IF p_exito THEN
    UPDATE usuarios SET intentos_fallidos = 0, bloqueado_hasta = NULL, ultimo_acceso = UTC_TIMESTAMP()
    WHERE id = p_usuario_id;
    CALL sp_auditar(p_usuario_id, 'INICIAR_SESION', 'usuarios', p_usuario_id, JSON_OBJECT('ip', p_ip));
  ELSE
    UPDATE usuarios
    SET bloqueado_hasta = IF(intentos_fallidos + 1 >= 15, UTC_TIMESTAMP() + INTERVAL 15 MINUTE, bloqueado_hasta),
        intentos_fallidos = IF(intentos_fallidos + 1 >= 15, 0, intentos_fallidos + 1)
    WHERE id = p_usuario_id;
    CALL sp_auditar(NULL, 'ACCESO_FALLIDO', 'usuarios', p_usuario_id, JSON_OBJECT('ip', p_ip));
  END IF;
  COMMIT;
END$$

DELIMITER ;

INSERT INTO schema_migrations (version, checksum) VALUES ('006_bloqueo_progresivo', 'a31858798b5c45c126e59f5d2c88ffd4066d1ab88ee632eccc65ee95d865b774');
