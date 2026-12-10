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
