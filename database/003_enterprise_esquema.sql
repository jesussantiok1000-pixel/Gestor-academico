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
