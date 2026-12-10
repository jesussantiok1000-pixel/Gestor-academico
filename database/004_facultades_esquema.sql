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
