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
