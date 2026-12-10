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
