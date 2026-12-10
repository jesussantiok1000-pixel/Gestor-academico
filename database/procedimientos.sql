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
