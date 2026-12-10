-- Aula Enterprise · datos de demostración. Importar después de aula_instalacion.sql.
-- Generado por scripts/exportar-sql.js. No editar a mano.

SET NAMES utf8mb4;
START TRANSACTION;

-- Aula Enterprise · datos de demostración (ficticios).
-- Idempotente: puede ejecutarse varias veces; usa claves naturales (DNI, código, periodo).
-- Cuentas de prueba (cámbialas en un despliegue público):
--   admin       / Admin#2026        Administrador
--   secretaria  / Secretaria#2026   Secretaría académica
--   DNI docente / Docente#2026      por ejemplo 91234001
--   DNI alumno  / Alumno#2026       por ejemplo 92345001
-- Casos preparados para la demostración (periodo 2026-II):
--   92345025 (Nadia Quispe, ingresante) en API-106 A → PRERREQUISITO_PENDIENTE (no aprobó PRO-101)
--   92345025 en PRO-101 B (cupo 3, lleno)          → SIN_VACANTES
--   92345001 (Ana Rivera, lleva PRO-101 A lunes 08-10) en RED-202 B (lunes 09-11) → CRUCE_HORARIO
--   92345001 en PRO-101 B                          → YA_MATRICULADO (ya lleva PRO-101 en el periodo)

-- Docentes ---------------------------------------------------------------------
INSERT IGNORE INTO docentes (dni, nombres, apellidos, correo, especialidad)
SELECT '91234001', 'Lucía', 'Mendoza', 'docente1@example.test', 'Programación' UNION ALL
SELECT '91234002', 'Martín', 'Salazar', 'docente2@example.test', 'Bases de datos' UNION ALL
SELECT '91234003', 'Rocío', 'Paredes', 'docente3@example.test', 'Diseño de interfaces' UNION ALL
SELECT '91234004', 'Diego', 'Valdivia', 'docente4@example.test', 'Matemática' UNION ALL
SELECT '91234005', 'Carmen', 'Flores', 'docente5@example.test', 'Gestión de proyectos' UNION ALL
SELECT '91234006', 'Raúl', 'Quispe', 'docente6@example.test', 'Redes y seguridad' UNION ALL
SELECT '91234007', 'Patricia', 'Huamán', 'docente7@example.test', 'Ingeniería de software' UNION ALL
SELECT '91234008', 'Óscar', 'Linares', 'docente8@example.test', 'Estadística';

-- Estudiantes ------------------------------------------------------------------
INSERT IGNORE INTO estudiantes (dni, nombres, apellidos, correo, carrera_id)
SELECT datos.*, r.id
FROM (
SELECT '92345001', 'Ana', 'Rivera', 'estudiante1@example.test' UNION ALL
SELECT '92345002', 'Bruno', 'Castillo', 'estudiante2@example.test' UNION ALL
SELECT '92345003', 'Camila', 'Vega', 'estudiante3@example.test' UNION ALL
SELECT '92345004', 'Daniel', 'Torres', 'estudiante4@example.test' UNION ALL
SELECT '92345005', 'Elena', 'Mora', 'estudiante5@example.test' UNION ALL
SELECT '92345006', 'Fabio', 'León', 'estudiante6@example.test' UNION ALL
SELECT '92345007', 'Gabriela', 'Suárez', 'estudiante7@example.test' UNION ALL
SELECT '92345008', 'Hugo', 'Romero', 'estudiante8@example.test' UNION ALL
SELECT '92345009', 'Inés', 'García', 'estudiante9@example.test' UNION ALL
SELECT '92345010', 'Javier', 'Ortiz', 'estudiante10@example.test' UNION ALL
SELECT '92345011', 'Karla', 'Medina', 'estudiante11@example.test' UNION ALL
SELECT '92345012', 'Luis', 'Ríos', 'estudiante12@example.test' UNION ALL
SELECT '92345013', 'María', 'Chávez', 'estudiante13@example.test' UNION ALL
SELECT '92345014', 'Nicolás', 'Paz', 'estudiante14@example.test' UNION ALL
SELECT '92345015', 'Olga', 'Ramos', 'estudiante15@example.test' UNION ALL
SELECT '92345016', 'Pablo', 'Herrera', 'estudiante16@example.test' UNION ALL
SELECT '92345017', 'Quique', 'Navarro', 'estudiante17@example.test' UNION ALL
SELECT '92345018', 'Rosa', 'Delgado', 'estudiante18@example.test' UNION ALL
SELECT '92345019', 'Sergio', 'Campos', 'estudiante19@example.test' UNION ALL
SELECT '92345020', 'Tania', 'Rojas', 'estudiante20@example.test' UNION ALL
SELECT '92345021', 'Ulises', 'Vargas', 'estudiante21@example.test' UNION ALL
SELECT '92345022', 'Valeria', 'Soto', 'estudiante22@example.test' UNION ALL
SELECT '92345023', 'Walter', 'Aguilar', 'estudiante23@example.test' UNION ALL
SELECT '92345024', 'Ximena', 'Cruz', 'estudiante24@example.test' UNION ALL
-- Ingresante sin historial: sirve para demostrar el rechazo por prerrequisito y por cupo.
SELECT '92345025', 'Nadia', 'Quispe', 'estudiante25@example.test'
) datos JOIN carreras r ON r.codigo = 'ICI';

-- Cursos (los avanzados exigen prerrequisito) ----------------------------------
INSERT IGNORE INTO cursos (codigo, nombre, creditos, docente_id, facultad_id, especialidad)
SELECT v.codigo, v.nombre, v.creditos, d.id, f.id, d.especialidad
FROM (
  SELECT 'PRO-101' AS codigo, 'Programación web' AS nombre, 4 AS creditos, '91234001' AS dni UNION ALL
  SELECT 'BDA-102', 'Bases de datos', 4, '91234002' UNION ALL
  SELECT 'DIS-103', 'Diseño de interfaces', 3, '91234003' UNION ALL
  SELECT 'MAT-104', 'Matemática aplicada', 3, '91234004' UNION ALL
  SELECT 'GES-105', 'Gestión de proyectos', 3, '91234005' UNION ALL
  SELECT 'API-106', 'Servicios web', 4, '91234001' UNION ALL
  SELECT 'BDA-201', 'Bases de datos avanzadas', 4, '91234002' UNION ALL
  SELECT 'RED-202', 'Redes y seguridad', 3, '91234006' UNION ALL
  SELECT 'ING-203', 'Ingeniería de software', 4, '91234007' UNION ALL
  SELECT 'EST-204', 'Estadística aplicada', 3, '91234008'
) v
JOIN docentes d ON d.dni = v.dni
JOIN facultades f ON f.codigo = 'ING';

INSERT IGNORE INTO plan_estudios (carrera_id, curso_id, ciclo)
SELECT r.id, c.id, IF(c.codigo IN ('API-106', 'BDA-201', 'ING-203', 'EST-204'), 2, 1)
FROM carreras r CROSS JOIN cursos c
WHERE r.codigo = 'ICI'
  AND c.codigo IN ('PRO-101','BDA-102','DIS-103','MAT-104','GES-105','API-106','BDA-201','RED-202','ING-203','EST-204');

UPDATE cursos c
JOIN (
  SELECT 'API-106' AS codigo, 'PRO-101' AS requisito UNION ALL
  SELECT 'BDA-201', 'BDA-102' UNION ALL
  SELECT 'ING-203', 'PRO-101' UNION ALL
  SELECT 'EST-204', 'MAT-104'
) r ON r.codigo = c.codigo
JOIN cursos pr ON pr.codigo = r.requisito
SET c.prerrequisito_id = pr.id
WHERE c.prerrequisito_id IS NULL;

-- Periodos ---------------------------------------------------------------------
INSERT IGNORE INTO periodos (codigo, nombre, fecha_inicio, fecha_fin, estado, max_creditos)
SELECT '2026-I', 'Semestre académico 2026-I', '2026-03-23', '2026-07-24', 'CERRADO', 22 UNION ALL
SELECT '2026-II', 'Semestre académico 2026-II', '2026-08-17', '2026-12-18', 'ABIERTO', 22 UNION ALL
SELECT '2027-I', 'Semestre académico 2027-I', '2027-03-22', '2027-07-23', 'PLANIFICADO', 22;

-- Secciones --------------------------------------------------------------------
INSERT IGNORE INTO secciones (curso_id, periodo_id, codigo, docente_id, aula, dia, hora_inicio, hora_fin, cupo)
SELECT c.id, p.id, v.seccion, c.docente_id, v.aula, v.dia, v.inicio, v.fin, v.cupo
FROM (
  SELECT '2026-I' AS periodo, 'PRO-101' AS codigo, 'A' AS seccion, 'Aula 101' AS aula, 1 AS dia, '08:00' AS inicio, '10:00' AS fin, 30 AS cupo UNION ALL
  SELECT '2026-I', 'BDA-102', 'A', 'Aula 102', 2, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-I', 'DIS-103', 'A', 'Aula 103', 3, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-I', 'MAT-104', 'A', 'Aula 104', 4, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-II', 'PRO-101', 'A', 'Aula 101', 1, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-II', 'BDA-102', 'A', 'Aula 102', 2, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-II', 'DIS-103', 'A', 'Aula 103', 3, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-II', 'MAT-104', 'A', 'Aula 104', 4, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-II', 'GES-105', 'A', 'Aula 105', 5, '08:00', '10:00', 30 UNION ALL
  SELECT '2026-II', 'API-106', 'A', 'Aula 106', 1, '10:00', '12:00', 30 UNION ALL
  SELECT '2026-II', 'PRO-101', 'B', 'Lab 201', 6, '09:00', '12:00', 3 UNION ALL
  SELECT '2026-II', 'BDA-201', 'A', 'Lab 202', 3, '10:00', '12:00', 25 UNION ALL
  SELECT '2026-II', 'RED-202', 'A', 'Lab 203', 2, '10:00', '12:00', 25 UNION ALL
  SELECT '2026-II', 'RED-202', 'B', 'Lab 203', 1, '09:00', '11:00', 25 UNION ALL  -- cruza con PRO-101 A (lunes 08-10)
  SELECT '2026-II', 'ING-203', 'A', 'Aula 107', 4, '10:00', '12:00', 25 UNION ALL
  SELECT '2026-II', 'EST-204', 'A', 'Aula 108', 5, '10:00', '12:00', 25
) v
JOIN cursos c ON c.codigo = v.codigo
JOIN periodos p ON p.codigo = v.periodo;

-- Evaluaciones estándar en las secciones que aún no tienen ninguna -------------
INSERT IGNORE INTO evaluaciones (seccion_id, nombre, peso, orden)
SELECT s.id, v.nombre, v.peso, v.orden
FROM secciones s
CROSS JOIN (
  SELECT 'Práctica 1' AS nombre, 20 AS peso, 1 AS orden UNION ALL
  SELECT 'Práctica 2', 20, 2 UNION ALL
  SELECT 'Examen parcial', 25, 3 UNION ALL
  SELECT 'Examen final', 35, 4
) v
WHERE EXISTS (
  SELECT 1 FROM cursos c JOIN periodos p ON p.id = s.periodo_id
  WHERE c.id = s.curso_id AND p.codigo IN ('2026-I','2026-II')
    AND c.codigo IN ('PRO-101','BDA-102','DIS-103','MAT-104','GES-105','API-106','BDA-201','RED-202','ING-203','EST-204')
)
AND NOT EXISTS (SELECT 1 FROM evaluaciones e WHERE e.seccion_id = s.id);

-- 2026-I: los 24 estudiantes llevaron los cursos base -----------------------------
INSERT IGNORE INTO matriculas (estudiante_id, seccion_id)
SELECT e.id, s.id
FROM estudiantes e
JOIN secciones s ON s.codigo = 'A'
JOIN cursos c ON c.id = s.curso_id AND c.codigo IN ('PRO-101', 'BDA-102', 'DIS-103', 'MAT-104')
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-I'
WHERE e.dni BETWEEN '92345001' AND '92345024';

-- 2026-II: estudiantes 13 a 24 llevan GES-105 y RED-202; quienes aprobaron PRO-101
-- llevan además ING-203 (más abajo). La sección PRO-101 B queda llena para la demo de cupo.
INSERT IGNORE INTO matriculas (estudiante_id, seccion_id)
SELECT e.id, s.id
FROM estudiantes e
JOIN cursos c ON c.codigo = 'PRO-101'
JOIN secciones s ON s.curso_id = c.id AND s.codigo = 'B'
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-II'
WHERE e.dni IN ('92345022', '92345023', '92345024')
  AND NOT EXISTS (SELECT 1 FROM matriculas m2 WHERE m2.seccion_id = s.id AND m2.estado <> 'RETIRADO' HAVING COUNT(*) >= 3);

INSERT IGNORE INTO matriculas (estudiante_id, seccion_id)
SELECT e.id, s.id
FROM estudiantes e
JOIN cursos c ON c.codigo IN ('GES-105', 'RED-202')
JOIN secciones s ON s.curso_id = c.id AND s.codigo = 'A'
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-II'
WHERE e.dni BETWEEN '92345013' AND '92345024'
  AND NOT EXISTS (
    SELECT 1 FROM matriculas m2 JOIN secciones s2 ON s2.id = m2.seccion_id
    WHERE m2.estudiante_id = e.id AND s2.periodo_id = p.id AND s2.curso_id = c.id
  );

-- Notas: fórmula determinista para que la demo siempre muestre los mismos resultados.
INSERT IGNORE INTO notas (matricula_id, evaluacion_id, calificacion)
SELECT m.id, ev.id,
  LEAST(20, 7 + MOD(m.estudiante_id * 7 + ev.orden * 5 + s.curso_id * 3, 14) + IF(MOD(m.estudiante_id + ev.orden, 3) = 0, 0.5, 0))
FROM matriculas m
JOIN estudiantes e ON e.id = m.estudiante_id AND e.dni BETWEEN '92345001' AND '92345025'
JOIN secciones s ON s.id = m.seccion_id
JOIN cursos c ON c.id = s.curso_id
  AND c.codigo IN ('PRO-101','BDA-102','DIS-103','MAT-104','GES-105','API-106','BDA-201','RED-202','ING-203','EST-204')
JOIN periodos p ON p.id = s.periodo_id
JOIN evaluaciones ev ON ev.seccion_id = s.id
WHERE m.estado = 'MATRICULADO'
  AND s.acta_cerrada_en IS NULL
  AND (p.codigo = '2026-I' OR (p.codigo = '2026-II' AND ev.orden <= 2));

-- Cierre de actas de 2026-I (misma regla que sp_cerrar_acta: aprueba con 11).
UPDATE matriculas m
JOIN secciones s ON s.id = m.seccion_id
JOIN cursos c ON c.id = s.curso_id AND c.codigo IN ('PRO-101', 'BDA-102', 'DIS-103', 'MAT-104')
JOIN estudiantes e ON e.id = m.estudiante_id AND e.dni BETWEEN '92345001' AND '92345024'
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-I'
LEFT JOIN (
  SELECT n.matricula_id, ROUND(SUM(n.calificacion * e.peso) / 100, 2) AS promedio
  FROM notas n JOIN evaluaciones e ON e.id = n.evaluacion_id GROUP BY n.matricula_id
) x ON x.matricula_id = m.id
SET m.promedio_final = COALESCE(x.promedio, 0),
    m.estado = IF(COALESCE(x.promedio, 0) >= 11, 'APROBADO', 'DESAPROBADO')
WHERE s.acta_cerrada_en IS NULL AND m.estado = 'MATRICULADO';

UPDATE secciones s
JOIN periodos p ON p.id = s.periodo_id AND p.codigo = '2026-I'
JOIN cursos c ON c.id = s.curso_id AND c.codigo IN ('PRO-101', 'BDA-102', 'DIS-103', 'MAT-104')
SET s.acta_cerrada_en = '2026-07-24 18:00:00'
WHERE s.acta_cerrada_en IS NULL;

-- Matrícula en un curso con prerrequisito aprobado.
INSERT IGNORE INTO matriculas (estudiante_id, seccion_id)
SELECT m.estudiante_id, s2.id
FROM matriculas m
JOIN secciones s1 ON s1.id = m.seccion_id
JOIN cursos c1 ON c1.id = s1.curso_id AND c1.codigo = 'PRO-101'
JOIN periodos p1 ON p1.id = s1.periodo_id AND p1.codigo = '2026-I'
JOIN cursos c2 ON c2.codigo = 'ING-203'
JOIN secciones s2 ON s2.curso_id = c2.id AND s2.codigo = 'A'
JOIN periodos p2 ON p2.id = s2.periodo_id AND p2.codigo = '2026-II'
JOIN estudiantes e ON e.id = m.estudiante_id AND e.dni BETWEEN '92345013' AND '92345024'
WHERE m.estado = 'APROBADO';

INSERT IGNORE INTO notas (matricula_id, evaluacion_id, calificacion)
SELECT m.id, ev.id, LEAST(20, 9 + MOD(m.estudiante_id * 5 + ev.orden * 3, 11))
FROM matriculas m
JOIN estudiantes e ON e.id = m.estudiante_id AND e.dni BETWEEN '92345001' AND '92345025'
JOIN secciones s ON s.id = m.seccion_id
JOIN cursos c ON c.id = s.curso_id AND c.codigo = 'ING-203'
JOIN evaluaciones ev ON ev.seccion_id = s.id AND ev.orden <= 2
WHERE s.acta_cerrada_en IS NULL;

-- Cuentas de acceso -------------------------------------------------------------
INSERT IGNORE INTO usuarios (usuario, nombre, correo, clave_hash, rol_id)
SELECT 'admin', 'Administración Aula', 'admin@aula.example.test',
  'scrypt$16384$8$1$FqEMW0njFY4OGg0yH9n8kg$HwOKk_XhGhBvdpzBAZ-2sGJLvQyO1gYzucigQtAXseY', 1 UNION ALL
SELECT 'secretaria', 'Secretaría Académica', 'secretaria@aula.example.test',
  'scrypt$16384$8$1$UHh07jk7LGbE7JAsfwD6IA$9URmQuiSjsqwrwOJX_ULoFTuzgbsmzWI4wey7XEdXEI', 2;

INSERT IGNORE INTO usuarios (usuario, nombre, correo, clave_hash, rol_id, docente_id)
SELECT d.dni, CONCAT_WS(' ', d.nombres, d.apellidos), d.correo,
  'scrypt$16384$8$1$fpsCIi6GDCiHVu_IMYB4Ug$iPEAIZGF8sFTBp9fTGC86CfMd81LOrkC-5avjDdENR8', 3, d.id
FROM docentes d WHERE d.dni BETWEEN '91234001' AND '91234008';

INSERT IGNORE INTO usuarios (usuario, nombre, correo, clave_hash, rol_id, estudiante_id)
SELECT e.dni, CONCAT_WS(' ', e.nombres, e.apellidos), e.correo,
  'scrypt$16384$8$1$c9X4nqbtA1A3fw5abk9HXg$GSioTpSj6c9Exj_htiCvnVIcmWR2ADkcXSBQcakWcvM', 4, e.id
FROM estudiantes e WHERE e.dni BETWEEN '92345001' AND '92345025';
-- Universidad ficticia · carga determinista e independiente de los casos de exposición.
INSERT IGNORE INTO facultades (codigo, nombre, decano) VALUES
  ('ING', 'Ingeniería', 'Clara Benavides'),
  ('EMP', 'Ciencias Empresariales', 'Elisa Zambrano'),
  ('SAL', 'Ciencias de la Salud', 'Julián Aparicio'),
  ('EDU', 'Educación y Humanidades', 'Gloria Beltrán'),
  ('DER', 'Derecho y Ciencias Sociales', 'Pablo Herrera'),
  ('ARQ', 'Arquitectura y Diseño', 'Beatriz Vallejo');

CREATE TEMPORARY TABLE tmp_universidad_carreras (
  codigo VARCHAR(16) PRIMARY KEY, facultad VARCHAR(16), nombre VARCHAR(120), posicion INT
);
INSERT INTO tmp_universidad_carreras VALUES
  ('IND', 'ING', 'Ingeniería Industrial', 0),
  ('AMB', 'ING', 'Ingeniería Ambiental', 1),
  ('ADM', 'EMP', 'Administración', 2),
  ('CON', 'EMP', 'Contabilidad', 3),
  ('ENF', 'SAL', 'Enfermería', 4),
  ('NUT', 'SAL', 'Nutrición Humana', 5),
  ('EIN', 'EDU', 'Educación Inicial', 6),
  ('EPR', 'EDU', 'Educación Primaria', 7),
  ('DRO', 'DER', 'Derecho', 8),
  ('SOC', 'DER', 'Sociología', 9),
  ('AUR', 'ARQ', 'Arquitectura', 10),
  ('DGR', 'ARQ', 'Diseño Gráfico', 11);
INSERT IGNORE INTO carreras (codigo, nombre, facultad_id, ciclos)
SELECT t.codigo, t.nombre, f.id, 10 FROM tmp_universidad_carreras t JOIN facultades f ON f.codigo = t.facultad;

INSERT IGNORE INTO docentes (dni, nombres, apellidos, correo, especialidad) VALUES
  ('95000001', 'Adriana', 'Aguilar Castro', 'prof.95000001@campus.example.test', 'Matemática universitaria'),
  ('95000002', 'César', 'Delgado Paredes', 'prof.95000002@campus.example.test', 'Metodología de investigación'),
  ('95000003', 'Gabriel', 'Montes Álvarez', 'prof.95000003@campus.example.test', 'Ética profesional'),
  ('95000004', 'Luis', 'Salinas Jiménez', 'prof.95000004@campus.example.test', 'Gestión de operaciones'),
  ('95000005', 'Renata', 'Arce Soto', 'prof.95000005@campus.example.test', 'Calidad industrial'),
  ('95000006', 'Alberto', 'Flores Díaz', 'prof.95000006@campus.example.test', 'Logística industrial'),
  ('95000007', 'Daniela', 'Ortega Ramírez', 'prof.95000007@campus.example.test', 'Diseño industrial de procesos'),
  ('95000008', 'Inés', 'Soto Bravo', 'prof.95000008@campus.example.test', 'Matemática universitaria'),
  ('95000009', 'Mariana', 'Caballero Montes', 'prof.95000009@campus.example.test', 'Metodología de investigación'),
  ('95000010', 'Rosa', 'Guerrero Vidal', 'prof.95000010@campus.example.test', 'Ética profesional'),
  ('95000011', 'Alejandra', 'Ponce Gálvez', 'prof.95000011@campus.example.test', 'Gestión ambiental'),
  ('95000012', 'David', 'Vidal Rojas', 'prof.95000012@campus.example.test', 'Recursos hídricos'),
  ('95000013', 'Isabel', 'Castro Campos', 'prof.95000013@campus.example.test', 'Ecología aplicada'),
  ('95000014', 'Mateo', 'León Ortega', 'prof.95000014@campus.example.test', 'Ingeniería de residuos'),
  ('95000015', 'Samuel', 'Rivera Alarcón', 'prof.95000015@campus.example.test', 'Matemática universitaria'),
  ('95000016', 'Andrés', 'Alarcón Herrera', 'prof.95000016@campus.example.test', 'Metodología de investigación'),
  ('95000017', 'Elena', 'Díaz Silva', 'prof.95000017@campus.example.test', 'Ética profesional'),
  ('95000018', 'Javier', 'Morales Delgado', 'prof.95000018@campus.example.test', 'Dirección de empresas'),
  ('95000019', 'Natalia', 'Santos Ponce', 'prof.95000019@campus.example.test', 'Finanzas empresariales'),
  ('95000020', 'Sara', 'Arias Arias', 'prof.95000020@campus.example.test', 'Gestión comercial'),
  ('95000021', 'Beatriz', 'Gálvez Mendoza', 'prof.95000021@campus.example.test', 'Gestión del talento'),
  ('95000022', 'Emilio', 'Paredes Vega', 'prof.95000022@campus.example.test', 'Matemática universitaria'),
  ('95000023', 'Julia', 'Torres Flores', 'prof.95000023@campus.example.test', 'Metodología de investigación'),
  ('95000024', 'Nicolás', 'Cáceres Rivera', 'prof.95000024@campus.example.test', 'Ética profesional'),
  ('95000025', 'Teresa', 'Herrera Cáceres', 'prof.95000025@campus.example.test', 'Contabilidad financiera'),
  ('95000026', 'Benjamín', 'Ramírez Navarro', 'prof.95000026@campus.example.test', 'Contabilidad de costos'),
  ('95000027', 'Estela', 'Zavala Aguilar', 'prof.95000027@campus.example.test', 'Tributación'),
  ('95000028', 'Leonardo', 'Córdova Guerrero', 'prof.95000028@campus.example.test', 'Auditoría contable'),
  ('95000029', 'Paula', 'Mendoza Santos', 'prof.95000029@campus.example.test', 'Matemática universitaria'),
  ('95000030', 'Valeria', 'Rojas Córdova', 'prof.95000030@campus.example.test', 'Metodología de investigación'),
  ('95000031', 'Camila', 'Álvarez Peña', 'prof.95000031@campus.example.test', 'Ética profesional'),
  ('95000032', 'Felipe', 'Espinoza Arce', 'prof.95000032@campus.example.test', 'Fundamentos de enfermería'),
  ('95000033', 'Lucía', 'Navarro León', 'prof.95000033@campus.example.test', 'Anatomía y fisiología'),
  ('95000034', 'Rafael', 'Silva Torres', 'prof.95000034@campus.example.test', 'Salud comunitaria'),
  ('95000035', 'Adriana', 'Bravo Espinoza', 'prof.95000035@campus.example.test', 'Comunicación clínica'),
  ('95000036', 'César', 'García Reyes', 'prof.95000036@campus.example.test', 'Matemática universitaria'),
  ('95000037', 'Gabriel', 'Peña Caballero', 'prof.95000037@campus.example.test', 'Metodología de investigación'),
  ('95000038', 'Luis', 'Vega Morales', 'prof.95000038@campus.example.test', 'Ética profesional'),
  ('95000039', 'Renata', 'Campos Zavala', 'prof.95000039@campus.example.test', 'Nutrición humana'),
  ('95000040', 'Alberto', 'Jiménez García', 'prof.95000040@campus.example.test', 'Ciencia de alimentos'),
  ('95000041', 'Daniela', 'Reyes Salinas', 'prof.95000041@campus.example.test', 'Nutrición comunitaria'),
  ('95000042', 'Inés', 'Aguilar Castro', 'prof.95000042@campus.example.test', 'Gestión alimentaria'),
  ('95000043', 'Mariana', 'Delgado Paredes', 'prof.95000043@campus.example.test', 'Matemática universitaria'),
  ('95000044', 'Rosa', 'Montes Álvarez', 'prof.95000044@campus.example.test', 'Metodología de investigación'),
  ('95000045', 'Alejandra', 'Salinas Jiménez', 'prof.95000045@campus.example.test', 'Ética profesional'),
  ('95000046', 'David', 'Arce Soto', 'prof.95000046@campus.example.test', 'Didáctica inicial'),
  ('95000047', 'Isabel', 'Flores Díaz', 'prof.95000047@campus.example.test', 'Desarrollo infantil'),
  ('95000048', 'Mateo', 'Ortega Ramírez', 'prof.95000048@campus.example.test', 'Lenguajes artísticos'),
  ('95000049', 'Samuel', 'Soto Bravo', 'prof.95000049@campus.example.test', 'Currículo inicial'),
  ('95000050', 'Andrés', 'Caballero Montes', 'prof.95000050@campus.example.test', 'Matemática universitaria'),
  ('95000051', 'Elena', 'Guerrero Vidal', 'prof.95000051@campus.example.test', 'Metodología de investigación'),
  ('95000052', 'Javier', 'Ponce Gálvez', 'prof.95000052@campus.example.test', 'Ética profesional'),
  ('95000053', 'Natalia', 'Vidal Rojas', 'prof.95000053@campus.example.test', 'Pedagogía primaria'),
  ('95000054', 'Sara', 'Castro Campos', 'prof.95000054@campus.example.test', 'Alfabetización'),
  ('95000055', 'Beatriz', 'León Ortega', 'prof.95000055@campus.example.test', 'Matemática escolar'),
  ('95000056', 'Emilio', 'Rivera Alarcón', 'prof.95000056@campus.example.test', 'Evaluación educativa'),
  ('95000057', 'Julia', 'Alarcón Herrera', 'prof.95000057@campus.example.test', 'Matemática universitaria'),
  ('95000058', 'Nicolás', 'Díaz Silva', 'prof.95000058@campus.example.test', 'Metodología de investigación'),
  ('95000059', 'Teresa', 'Morales Delgado', 'prof.95000059@campus.example.test', 'Ética profesional'),
  ('95000060', 'Benjamín', 'Santos Ponce', 'prof.95000060@campus.example.test', 'Derecho público'),
  ('95000061', 'Estela', 'Arias Arias', 'prof.95000061@campus.example.test', 'Derecho civil'),
  ('95000062', 'Leonardo', 'Gálvez Mendoza', 'prof.95000062@campus.example.test', 'Argumentación jurídica'),
  ('95000063', 'Paula', 'Paredes Vega', 'prof.95000063@campus.example.test', 'Historia jurídica'),
  ('95000064', 'Valeria', 'Torres Flores', 'prof.95000064@campus.example.test', 'Matemática universitaria'),
  ('95000065', 'Camila', 'Cáceres Rivera', 'prof.95000065@campus.example.test', 'Metodología de investigación'),
  ('95000066', 'Felipe', 'Herrera Cáceres', 'prof.95000066@campus.example.test', 'Ética profesional'),
  ('95000067', 'Lucía', 'Ramírez Navarro', 'prof.95000067@campus.example.test', 'Teoría sociológica'),
  ('95000068', 'Rafael', 'Zavala Aguilar', 'prof.95000068@campus.example.test', 'Investigación social'),
  ('95000069', 'Adriana', 'Córdova Guerrero', 'prof.95000069@campus.example.test', 'Sociología urbana'),
  ('95000070', 'César', 'Mendoza Santos', 'prof.95000070@campus.example.test', 'Participación social'),
  ('95000071', 'Gabriel', 'Rojas Córdova', 'prof.95000071@campus.example.test', 'Matemática universitaria'),
  ('95000072', 'Luis', 'Álvarez Peña', 'prof.95000072@campus.example.test', 'Metodología de investigación'),
  ('95000073', 'Renata', 'Espinoza Arce', 'prof.95000073@campus.example.test', 'Ética profesional'),
  ('95000074', 'Alberto', 'Navarro León', 'prof.95000074@campus.example.test', 'Diseño arquitectónico'),
  ('95000075', 'Daniela', 'Silva Torres', 'prof.95000075@campus.example.test', 'Representación arquitectónica'),
  ('95000076', 'Inés', 'Bravo Espinoza', 'prof.95000076@campus.example.test', 'Tecnología constructiva'),
  ('95000077', 'Mariana', 'García Reyes', 'prof.95000077@campus.example.test', 'Urbanismo'),
  ('95000078', 'Rosa', 'Peña Caballero', 'prof.95000078@campus.example.test', 'Matemática universitaria'),
  ('95000079', 'Alejandra', 'Vega Morales', 'prof.95000079@campus.example.test', 'Metodología de investigación'),
  ('95000080', 'David', 'Campos Zavala', 'prof.95000080@campus.example.test', 'Ética profesional'),
  ('95000081', 'Isabel', 'Jiménez García', 'prof.95000081@campus.example.test', 'Diseño visual'),
  ('95000082', 'Mateo', 'Reyes Salinas', 'prof.95000082@campus.example.test', 'Tipografía'),
  ('95000083', 'Samuel', 'Aguilar Castro', 'prof.95000083@campus.example.test', 'Comunicación visual'),
  ('95000084', 'Andrés', 'Delgado Paredes', 'prof.95000084@campus.example.test', 'Producción multimedia'),
  ('95000085', 'Elena', 'Montes Álvarez', 'prof.95000085@campus.example.test', 'Matemática universitaria'),
  ('95000086', 'Javier', 'Salinas Jiménez', 'prof.95000086@campus.example.test', 'Metodología de investigación'),
  ('95000087', 'Natalia', 'Arce Soto', 'prof.95000087@campus.example.test', 'Ética profesional');

CREATE TEMPORARY TABLE tmp_universidad_oferta (
  carrera VARCHAR(16), facultad VARCHAR(16), ciclo INT, dia INT, curso VARCHAR(16),
  nombre VARCHAR(100), especialidad VARCHAR(100), creditos INT,
  coordinador CHAR(8), profesor CHAR(8), tipo VARCHAR(11),
  PRIMARY KEY (carrera, curso)
);
INSERT INTO tmp_universidad_oferta VALUES
  ('IND', 'ING', 1, 1, 'IND-101', 'Fundamentos de producción', 'Gestión de operaciones', 4, '95000004', '95000004', 'OBLIGATORIO'),
  ('IND', 'ING', 2, 1, 'IND-201', 'Planeamiento de operaciones', 'Gestión de operaciones', 4, '95000004', '95000004', 'OBLIGATORIO'),
  ('IND', 'ING', 3, 1, 'IND-301', 'Simulación de procesos', 'Gestión de operaciones', 4, '95000004', '95000004', 'OBLIGATORIO'),
  ('IND', 'ING', 1, 2, 'IND-102', 'Normalización industrial', 'Calidad industrial', 3, '95000005', '95000005', 'OBLIGATORIO'),
  ('IND', 'ING', 2, 2, 'IND-202', 'Control estadístico de calidad', 'Calidad industrial', 3, '95000005', '95000005', 'OBLIGATORIO'),
  ('IND', 'ING', 3, 2, 'IND-302', 'Gestión de mejora continua', 'Calidad industrial', 3, '95000005', '95000005', 'OBLIGATORIO'),
  ('IND', 'ING', 1, 3, 'IND-103', 'Introducción a la logística', 'Logística industrial', 3, '95000006', '95000006', 'OBLIGATORIO'),
  ('IND', 'ING', 2, 3, 'IND-203', 'Gestión de inventarios', 'Logística industrial', 3, '95000006', '95000006', 'OBLIGATORIO'),
  ('IND', 'ING', 3, 3, 'IND-303', 'Cadena de suministro', 'Logística industrial', 3, '95000006', '95000006', 'OBLIGATORIO'),
  ('IND', 'ING', 1, 4, 'IND-104', 'Dibujo técnico', 'Diseño industrial de procesos', 3, '95000007', '95000007', 'OBLIGATORIO'),
  ('IND', 'ING', 2, 4, 'IND-204', 'Diseño de estaciones de trabajo', 'Diseño industrial de procesos', 3, '95000007', '95000007', 'OBLIGATORIO'),
  ('IND', 'ING', 3, 4, 'IND-304', 'Distribución de planta', 'Diseño industrial de procesos', 3, '95000007', '95000007', 'ELECTIVO'),
  ('IND', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000008', 'OBLIGATORIO'),
  ('IND', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000009', 'OBLIGATORIO'),
  ('IND', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000010', 'OBLIGATORIO'),
  ('AMB', 'ING', 1, 1, 'AMB-101', 'Fundamentos de ambiente', 'Gestión ambiental', 4, '95000011', '95000011', 'OBLIGATORIO'),
  ('AMB', 'ING', 2, 1, 'AMB-201', 'Evaluación ambiental', 'Gestión ambiental', 4, '95000011', '95000011', 'OBLIGATORIO'),
  ('AMB', 'ING', 3, 1, 'AMB-301', 'Auditoría ambiental', 'Gestión ambiental', 4, '95000011', '95000011', 'OBLIGATORIO'),
  ('AMB', 'ING', 1, 2, 'AMB-102', 'Introducción a la hidrología', 'Recursos hídricos', 3, '95000012', '95000012', 'OBLIGATORIO'),
  ('AMB', 'ING', 2, 2, 'AMB-202', 'Gestión del agua', 'Recursos hídricos', 3, '95000012', '95000012', 'OBLIGATORIO'),
  ('AMB', 'ING', 3, 2, 'AMB-302', 'Sistemas de cuencas', 'Recursos hídricos', 3, '95000012', '95000012', 'OBLIGATORIO'),
  ('AMB', 'ING', 1, 3, 'AMB-103', 'Ecología general', 'Ecología aplicada', 3, '95000013', '95000013', 'OBLIGATORIO'),
  ('AMB', 'ING', 2, 3, 'AMB-203', 'Ecología de poblaciones', 'Ecología aplicada', 3, '95000013', '95000013', 'OBLIGATORIO'),
  ('AMB', 'ING', 3, 3, 'AMB-303', 'Conservación de ecosistemas', 'Ecología aplicada', 3, '95000013', '95000013', 'OBLIGATORIO'),
  ('AMB', 'ING', 1, 4, 'AMB-104', 'Caracterización de residuos', 'Ingeniería de residuos', 3, '95000014', '95000014', 'OBLIGATORIO'),
  ('AMB', 'ING', 2, 4, 'AMB-204', 'Gestión de residuos sólidos', 'Ingeniería de residuos', 3, '95000014', '95000014', 'OBLIGATORIO'),
  ('AMB', 'ING', 3, 4, 'AMB-304', 'Economía circular', 'Ingeniería de residuos', 3, '95000014', '95000014', 'ELECTIVO'),
  ('AMB', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000015', 'OBLIGATORIO'),
  ('AMB', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000016', 'OBLIGATORIO'),
  ('AMB', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000017', 'OBLIGATORIO'),
  ('ADM', 'EMP', 1, 1, 'ADM-101', 'Teoría de la administración', 'Dirección de empresas', 4, '95000018', '95000018', 'OBLIGATORIO'),
  ('ADM', 'EMP', 2, 1, 'ADM-201', 'Comportamiento organizacional', 'Dirección de empresas', 4, '95000018', '95000018', 'OBLIGATORIO'),
  ('ADM', 'EMP', 3, 1, 'ADM-301', 'Dirección estratégica', 'Dirección de empresas', 4, '95000018', '95000018', 'OBLIGATORIO'),
  ('ADM', 'EMP', 1, 2, 'ADM-102', 'Fundamentos de finanzas', 'Finanzas empresariales', 3, '95000019', '95000019', 'OBLIGATORIO'),
  ('ADM', 'EMP', 2, 2, 'ADM-202', 'Presupuestos empresariales', 'Finanzas empresariales', 3, '95000019', '95000019', 'OBLIGATORIO'),
  ('ADM', 'EMP', 3, 2, 'ADM-302', 'Evaluación de inversiones', 'Finanzas empresariales', 3, '95000019', '95000019', 'OBLIGATORIO'),
  ('ADM', 'EMP', 1, 3, 'ADM-103', 'Fundamentos de marketing', 'Gestión comercial', 3, '95000020', '95000020', 'OBLIGATORIO'),
  ('ADM', 'EMP', 2, 3, 'ADM-203', 'Investigación comercial', 'Gestión comercial', 3, '95000020', '95000020', 'OBLIGATORIO'),
  ('ADM', 'EMP', 3, 3, 'ADM-303', 'Estrategias de ventas', 'Gestión comercial', 3, '95000020', '95000020', 'OBLIGATORIO'),
  ('ADM', 'EMP', 1, 4, 'ADM-104', 'Fundamentos de recursos humanos', 'Gestión del talento', 3, '95000021', '95000021', 'OBLIGATORIO'),
  ('ADM', 'EMP', 2, 4, 'ADM-204', 'Selección de personal', 'Gestión del talento', 3, '95000021', '95000021', 'OBLIGATORIO'),
  ('ADM', 'EMP', 3, 4, 'ADM-304', 'Desarrollo organizacional', 'Gestión del talento', 3, '95000021', '95000021', 'ELECTIVO'),
  ('ADM', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000022', 'OBLIGATORIO'),
  ('ADM', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000023', 'OBLIGATORIO'),
  ('ADM', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000024', 'OBLIGATORIO'),
  ('CON', 'EMP', 1, 1, 'CON-101', 'Contabilidad general', 'Contabilidad financiera', 4, '95000025', '95000025', 'OBLIGATORIO'),
  ('CON', 'EMP', 2, 1, 'CON-201', 'Estados financieros', 'Contabilidad financiera', 4, '95000025', '95000025', 'OBLIGATORIO'),
  ('CON', 'EMP', 3, 1, 'CON-301', 'Contabilidad intermedia', 'Contabilidad financiera', 4, '95000025', '95000025', 'OBLIGATORIO'),
  ('CON', 'EMP', 1, 2, 'CON-102', 'Fundamentos de costos', 'Contabilidad de costos', 3, '95000026', '95000026', 'OBLIGATORIO'),
  ('CON', 'EMP', 2, 2, 'CON-202', 'Costos por procesos', 'Contabilidad de costos', 3, '95000026', '95000026', 'OBLIGATORIO'),
  ('CON', 'EMP', 3, 2, 'CON-302', 'Costos para decisiones', 'Contabilidad de costos', 3, '95000026', '95000026', 'OBLIGATORIO'),
  ('CON', 'EMP', 1, 3, 'CON-103', 'Introducción a la tributación', 'Tributación', 3, '95000027', '95000027', 'OBLIGATORIO'),
  ('CON', 'EMP', 2, 3, 'CON-203', 'Tributación empresarial', 'Tributación', 3, '95000027', '95000027', 'OBLIGATORIO'),
  ('CON', 'EMP', 3, 3, 'CON-303', 'Planeamiento tributario', 'Tributación', 3, '95000027', '95000027', 'OBLIGATORIO'),
  ('CON', 'EMP', 1, 4, 'CON-104', 'Fundamentos de auditoría', 'Auditoría contable', 3, '95000028', '95000028', 'OBLIGATORIO'),
  ('CON', 'EMP', 2, 4, 'CON-204', 'Control interno contable', 'Auditoría contable', 3, '95000028', '95000028', 'OBLIGATORIO'),
  ('CON', 'EMP', 3, 4, 'CON-304', 'Auditoría financiera', 'Auditoría contable', 3, '95000028', '95000028', 'ELECTIVO'),
  ('CON', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000029', 'OBLIGATORIO'),
  ('CON', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000030', 'OBLIGATORIO'),
  ('CON', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000031', 'OBLIGATORIO'),
  ('ENF', 'SAL', 1, 1, 'ENF-101', 'Introducción a enfermería', 'Fundamentos de enfermería', 4, '95000032', '95000032', 'OBLIGATORIO'),
  ('ENF', 'SAL', 2, 1, 'ENF-201', 'Proceso del cuidado', 'Fundamentos de enfermería', 4, '95000032', '95000032', 'OBLIGATORIO'),
  ('ENF', 'SAL', 3, 1, 'ENF-301', 'Gestión del cuidado', 'Fundamentos de enfermería', 4, '95000032', '95000032', 'OBLIGATORIO'),
  ('ENF', 'SAL', 1, 2, 'ENF-102', 'Anatomía humana', 'Anatomía y fisiología', 3, '95000033', '95000033', 'OBLIGATORIO'),
  ('ENF', 'SAL', 2, 2, 'ENF-202', 'Fisiología general', 'Anatomía y fisiología', 3, '95000033', '95000033', 'OBLIGATORIO'),
  ('ENF', 'SAL', 3, 2, 'ENF-302', 'Fisiología de sistemas', 'Anatomía y fisiología', 3, '95000033', '95000033', 'OBLIGATORIO'),
  ('ENF', 'SAL', 1, 3, 'ENF-103', 'Salud pública', 'Salud comunitaria', 3, '95000034', '95000034', 'OBLIGATORIO'),
  ('ENF', 'SAL', 2, 3, 'ENF-203', 'Promoción de la salud', 'Salud comunitaria', 3, '95000034', '95000034', 'OBLIGATORIO'),
  ('ENF', 'SAL', 3, 3, 'ENF-303', 'Enfermería comunitaria', 'Salud comunitaria', 3, '95000034', '95000034', 'OBLIGATORIO'),
  ('ENF', 'SAL', 1, 4, 'ENF-104', 'Comunicación clínica inicial', 'Comunicación clínica', 3, '95000035', '95000035', 'OBLIGATORIO'),
  ('ENF', 'SAL', 2, 4, 'ENF-204', 'Relación de ayuda', 'Comunicación clínica', 3, '95000035', '95000035', 'OBLIGATORIO'),
  ('ENF', 'SAL', 3, 4, 'ENF-304', 'Trabajo en equipos de salud', 'Comunicación clínica', 3, '95000035', '95000035', 'ELECTIVO'),
  ('ENF', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000036', 'OBLIGATORIO'),
  ('ENF', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000037', 'OBLIGATORIO'),
  ('ENF', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000038', 'OBLIGATORIO'),
  ('NUT', 'SAL', 1, 1, 'NUT-101', 'Fundamentos de nutrición', 'Nutrición humana', 4, '95000039', '95000039', 'OBLIGATORIO'),
  ('NUT', 'SAL', 2, 1, 'NUT-201', 'Nutrición en el ciclo de vida', 'Nutrición humana', 4, '95000039', '95000039', 'OBLIGATORIO'),
  ('NUT', 'SAL', 3, 1, 'NUT-301', 'Evaluación nutricional', 'Nutrición humana', 4, '95000039', '95000039', 'OBLIGATORIO'),
  ('NUT', 'SAL', 1, 2, 'NUT-102', 'Ciencia de los alimentos', 'Ciencia de alimentos', 3, '95000040', '95000040', 'OBLIGATORIO'),
  ('NUT', 'SAL', 2, 2, 'NUT-202', 'Composición de alimentos', 'Ciencia de alimentos', 3, '95000040', '95000040', 'OBLIGATORIO'),
  ('NUT', 'SAL', 3, 2, 'NUT-302', 'Calidad alimentaria', 'Ciencia de alimentos', 3, '95000040', '95000040', 'OBLIGATORIO'),
  ('NUT', 'SAL', 1, 3, 'NUT-103', 'Salud alimentaria', 'Nutrición comunitaria', 3, '95000041', '95000041', 'OBLIGATORIO'),
  ('NUT', 'SAL', 2, 3, 'NUT-203', 'Educación alimentaria', 'Nutrición comunitaria', 3, '95000041', '95000041', 'OBLIGATORIO'),
  ('NUT', 'SAL', 3, 3, 'NUT-303', 'Programas de nutrición comunitaria', 'Nutrición comunitaria', 3, '95000041', '95000041', 'OBLIGATORIO'),
  ('NUT', 'SAL', 1, 4, 'NUT-104', 'Introducción a servicios de alimentación', 'Gestión alimentaria', 3, '95000042', '95000042', 'OBLIGATORIO'),
  ('NUT', 'SAL', 2, 4, 'NUT-204', 'Gestión de menús', 'Gestión alimentaria', 3, '95000042', '95000042', 'OBLIGATORIO'),
  ('NUT', 'SAL', 3, 4, 'NUT-304', 'Gestión de operaciones alimentarias', 'Gestión alimentaria', 3, '95000042', '95000042', 'ELECTIVO'),
  ('NUT', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000043', 'OBLIGATORIO'),
  ('NUT', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000044', 'OBLIGATORIO'),
  ('NUT', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000045', 'OBLIGATORIO'),
  ('EIN', 'EDU', 1, 1, 'EIN-101', 'Fundamentos de educación inicial', 'Didáctica inicial', 4, '95000046', '95000046', 'OBLIGATORIO'),
  ('EIN', 'EDU', 2, 1, 'EIN-201', 'Didáctica del juego', 'Didáctica inicial', 4, '95000046', '95000046', 'OBLIGATORIO'),
  ('EIN', 'EDU', 3, 1, 'EIN-301', 'Innovación didáctica inicial', 'Didáctica inicial', 4, '95000046', '95000046', 'OBLIGATORIO'),
  ('EIN', 'EDU', 1, 2, 'EIN-102', 'Desarrollo infantil temprano', 'Desarrollo infantil', 3, '95000047', '95000047', 'OBLIGATORIO'),
  ('EIN', 'EDU', 2, 2, 'EIN-202', 'Desarrollo socioemocional', 'Desarrollo infantil', 3, '95000047', '95000047', 'OBLIGATORIO'),
  ('EIN', 'EDU', 3, 2, 'EIN-302', 'Acompañamiento a la infancia', 'Desarrollo infantil', 3, '95000047', '95000047', 'OBLIGATORIO'),
  ('EIN', 'EDU', 1, 3, 'EIN-103', 'Expresión y movimiento', 'Lenguajes artísticos', 3, '95000048', '95000048', 'OBLIGATORIO'),
  ('EIN', 'EDU', 2, 3, 'EIN-203', 'Taller de expresión artística', 'Lenguajes artísticos', 3, '95000048', '95000048', 'OBLIGATORIO'),
  ('EIN', 'EDU', 3, 3, 'EIN-303', 'Lenguajes artísticos infantiles', 'Lenguajes artísticos', 3, '95000048', '95000048', 'OBLIGATORIO'),
  ('EIN', 'EDU', 1, 4, 'EIN-104', 'Introducción al currículo inicial', 'Currículo inicial', 3, '95000049', '95000049', 'OBLIGATORIO'),
  ('EIN', 'EDU', 2, 4, 'EIN-204', 'Diseño de experiencias de aprendizaje', 'Currículo inicial', 3, '95000049', '95000049', 'OBLIGATORIO'),
  ('EIN', 'EDU', 3, 4, 'EIN-304', 'Evaluación en educación inicial', 'Currículo inicial', 3, '95000049', '95000049', 'ELECTIVO'),
  ('EIN', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000050', 'OBLIGATORIO'),
  ('EIN', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000051', 'OBLIGATORIO'),
  ('EIN', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000052', 'OBLIGATORIO'),
  ('EPR', 'EDU', 1, 1, 'EPR-101', 'Fundamentos de pedagogía', 'Pedagogía primaria', 4, '95000053', '95000053', 'OBLIGATORIO'),
  ('EPR', 'EDU', 2, 1, 'EPR-201', 'Didáctica de educación primaria', 'Pedagogía primaria', 4, '95000053', '95000053', 'OBLIGATORIO'),
  ('EPR', 'EDU', 3, 1, 'EPR-301', 'Estrategias de aula', 'Pedagogía primaria', 4, '95000053', '95000053', 'OBLIGATORIO'),
  ('EPR', 'EDU', 1, 2, 'EPR-102', 'Lenguaje y comunicación escolar', 'Alfabetización', 3, '95000054', '95000054', 'OBLIGATORIO'),
  ('EPR', 'EDU', 2, 2, 'EPR-202', 'Didáctica de la lectura', 'Alfabetización', 3, '95000054', '95000054', 'OBLIGATORIO'),
  ('EPR', 'EDU', 3, 2, 'EPR-302', 'Didáctica de la escritura', 'Alfabetización', 3, '95000054', '95000054', 'OBLIGATORIO'),
  ('EPR', 'EDU', 1, 3, 'EPR-103', 'Razonamiento matemático escolar', 'Matemática escolar', 3, '95000055', '95000055', 'OBLIGATORIO'),
  ('EPR', 'EDU', 2, 3, 'EPR-203', 'Didáctica de la matemática', 'Matemática escolar', 3, '95000055', '95000055', 'OBLIGATORIO'),
  ('EPR', 'EDU', 3, 3, 'EPR-303', 'Resolución de problemas en primaria', 'Matemática escolar', 3, '95000055', '95000055', 'OBLIGATORIO'),
  ('EPR', 'EDU', 1, 4, 'EPR-104', 'Observación educativa', 'Evaluación educativa', 3, '95000056', '95000056', 'OBLIGATORIO'),
  ('EPR', 'EDU', 2, 4, 'EPR-204', 'Evaluación formativa', 'Evaluación educativa', 3, '95000056', '95000056', 'OBLIGATORIO'),
  ('EPR', 'EDU', 3, 4, 'EPR-304', 'Diseño de instrumentos educativos', 'Evaluación educativa', 3, '95000056', '95000056', 'ELECTIVO'),
  ('EPR', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000057', 'OBLIGATORIO'),
  ('EPR', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000058', 'OBLIGATORIO'),
  ('EPR', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000059', 'OBLIGATORIO'),
  ('DRO', 'DER', 1, 1, 'DRO-101', 'Introducción al Derecho', 'Derecho público', 4, '95000060', '95000060', 'OBLIGATORIO'),
  ('DRO', 'DER', 2, 1, 'DRO-201', 'Derecho constitucional', 'Derecho público', 4, '95000060', '95000060', 'OBLIGATORIO'),
  ('DRO', 'DER', 3, 1, 'DRO-301', 'Derecho administrativo', 'Derecho público', 4, '95000060', '95000060', 'OBLIGATORIO'),
  ('DRO', 'DER', 1, 2, 'DRO-102', 'Fundamentos de Derecho civil', 'Derecho civil', 3, '95000061', '95000061', 'OBLIGATORIO'),
  ('DRO', 'DER', 2, 2, 'DRO-202', 'Derecho de las personas', 'Derecho civil', 3, '95000061', '95000061', 'OBLIGATORIO'),
  ('DRO', 'DER', 3, 2, 'DRO-302', 'Obligaciones civiles', 'Derecho civil', 3, '95000061', '95000061', 'OBLIGATORIO'),
  ('DRO', 'DER', 1, 3, 'DRO-103', 'Lectura jurídica', 'Argumentación jurídica', 3, '95000062', '95000062', 'OBLIGATORIO'),
  ('DRO', 'DER', 2, 3, 'DRO-203', 'Razonamiento jurídico', 'Argumentación jurídica', 3, '95000062', '95000062', 'OBLIGATORIO'),
  ('DRO', 'DER', 3, 3, 'DRO-303', 'Argumentación y debate jurídico', 'Argumentación jurídica', 3, '95000062', '95000062', 'OBLIGATORIO'),
  ('DRO', 'DER', 1, 4, 'DRO-104', 'Historia del Derecho', 'Historia jurídica', 3, '95000063', '95000063', 'OBLIGATORIO'),
  ('DRO', 'DER', 2, 4, 'DRO-204', 'Instituciones jurídicas', 'Historia jurídica', 3, '95000063', '95000063', 'OBLIGATORIO'),
  ('DRO', 'DER', 3, 4, 'DRO-304', 'Derecho comparado introductorio', 'Historia jurídica', 3, '95000063', '95000063', 'ELECTIVO'),
  ('DRO', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000064', 'OBLIGATORIO'),
  ('DRO', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000065', 'OBLIGATORIO'),
  ('DRO', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000066', 'OBLIGATORIO'),
  ('SOC', 'DER', 1, 1, 'SOC-101', 'Introducción a la sociología', 'Teoría sociológica', 4, '95000067', '95000067', 'OBLIGATORIO'),
  ('SOC', 'DER', 2, 1, 'SOC-201', 'Teoría sociológica clásica', 'Teoría sociológica', 4, '95000067', '95000067', 'OBLIGATORIO'),
  ('SOC', 'DER', 3, 1, 'SOC-301', 'Teoría sociológica contemporánea', 'Teoría sociológica', 4, '95000067', '95000067', 'OBLIGATORIO'),
  ('SOC', 'DER', 1, 2, 'SOC-102', 'Observación social', 'Investigación social', 3, '95000068', '95000068', 'OBLIGATORIO'),
  ('SOC', 'DER', 2, 2, 'SOC-202', 'Métodos de investigación social', 'Investigación social', 3, '95000068', '95000068', 'OBLIGATORIO'),
  ('SOC', 'DER', 3, 2, 'SOC-302', 'Análisis de datos sociales', 'Investigación social', 3, '95000068', '95000068', 'OBLIGATORIO'),
  ('SOC', 'DER', 1, 3, 'SOC-103', 'Estudios urbanos', 'Sociología urbana', 3, '95000069', '95000069', 'OBLIGATORIO'),
  ('SOC', 'DER', 2, 3, 'SOC-203', 'Ciudad y sociedad', 'Sociología urbana', 3, '95000069', '95000069', 'OBLIGATORIO'),
  ('SOC', 'DER', 3, 3, 'SOC-303', 'Sociología del territorio', 'Sociología urbana', 3, '95000069', '95000069', 'OBLIGATORIO'),
  ('SOC', 'DER', 1, 4, 'SOC-104', 'Ciudadanía y sociedad', 'Participación social', 3, '95000070', '95000070', 'OBLIGATORIO'),
  ('SOC', 'DER', 2, 4, 'SOC-204', 'Organizaciones sociales', 'Participación social', 3, '95000070', '95000070', 'OBLIGATORIO'),
  ('SOC', 'DER', 3, 4, 'SOC-304', 'Participación comunitaria', 'Participación social', 3, '95000070', '95000070', 'ELECTIVO'),
  ('SOC', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000071', 'OBLIGATORIO'),
  ('SOC', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000072', 'OBLIGATORIO'),
  ('SOC', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000073', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 1, 1, 'AUR-101', 'Taller de diseño I', 'Diseño arquitectónico', 4, '95000074', '95000074', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 2, 1, 'AUR-201', 'Taller de diseño II', 'Diseño arquitectónico', 4, '95000074', '95000074', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 3, 1, 'AUR-301', 'Taller de diseño III', 'Diseño arquitectónico', 4, '95000074', '95000074', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 1, 2, 'AUR-102', 'Representación gráfica', 'Representación arquitectónica', 3, '95000075', '95000075', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 2, 2, 'AUR-202', 'Dibujo arquitectónico', 'Representación arquitectónica', 3, '95000075', '95000075', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 3, 2, 'AUR-302', 'Modelado arquitectónico', 'Representación arquitectónica', 3, '95000075', '95000075', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 1, 3, 'AUR-103', 'Materiales de construcción', 'Tecnología constructiva', 3, '95000076', '95000076', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 2, 3, 'AUR-203', 'Sistemas constructivos', 'Tecnología constructiva', 3, '95000076', '95000076', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 3, 3, 'AUR-303', 'Tecnología de edificaciones', 'Tecnología constructiva', 3, '95000076', '95000076', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 1, 4, 'AUR-104', 'Fundamentos de urbanismo', 'Urbanismo', 3, '95000077', '95000077', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 2, 4, 'AUR-204', 'Análisis de emplazamiento', 'Urbanismo', 3, '95000077', '95000077', 'OBLIGATORIO'),
  ('AUR', 'ARQ', 3, 4, 'AUR-304', 'Planeamiento urbano', 'Urbanismo', 3, '95000077', '95000077', 'ELECTIVO'),
  ('AUR', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000078', 'OBLIGATORIO'),
  ('AUR', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000079', 'OBLIGATORIO'),
  ('AUR', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000080', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 1, 1, 'DGR-101', 'Fundamentos de diseño visual', 'Diseño visual', 4, '95000081', '95000081', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 2, 1, 'DGR-201', 'Composición gráfica', 'Diseño visual', 4, '95000081', '95000081', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 3, 1, 'DGR-301', 'Dirección de arte', 'Diseño visual', 4, '95000081', '95000081', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 1, 2, 'DGR-102', 'Introducción a la tipografía', 'Tipografía', 3, '95000082', '95000082', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 2, 2, 'DGR-202', 'Sistemas tipográficos', 'Tipografía', 3, '95000082', '95000082', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 3, 2, 'DGR-302', 'Diseño editorial', 'Tipografía', 3, '95000082', '95000082', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 1, 3, 'DGR-103', 'Semiótica visual', 'Comunicación visual', 3, '95000083', '95000083', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 2, 3, 'DGR-203', 'Comunicación gráfica', 'Comunicación visual', 3, '95000083', '95000083', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 3, 3, 'DGR-303', 'Identidad visual', 'Comunicación visual', 3, '95000083', '95000083', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 1, 4, 'DGR-104', 'Ilustración digital', 'Producción multimedia', 3, '95000084', '95000084', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 2, 4, 'DGR-204', 'Producción gráfica digital', 'Producción multimedia', 3, '95000084', '95000084', 'OBLIGATORIO'),
  ('DGR', 'ARQ', 3, 4, 'DGR-304', 'Narrativas multimedia', 'Producción multimedia', 3, '95000084', '95000084', 'ELECTIVO'),
  ('DGR', 'ING', 1, 5, 'UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 3, '95000001', '95000085', 'OBLIGATORIO'),
  ('DGR', 'EDU', 2, 5, 'UNI-201', 'Investigación aplicada', 'Metodología de investigación', 3, '95000002', '95000086', 'OBLIGATORIO'),
  ('DGR', 'DER', 3, 5, 'UNI-301', 'Ética profesional', 'Ética profesional', 3, '95000003', '95000087', 'OBLIGATORIO');

INSERT IGNORE INTO cursos (codigo, nombre, creditos, docente_id, facultad_id, especialidad)
SELECT DISTINCT t.curso, t.nombre, t.creditos, d.id, f.id, t.especialidad
FROM tmp_universidad_oferta t JOIN docentes d ON d.dni = t.coordinador AND d.especialidad = t.especialidad
JOIN facultades f ON f.codigo = t.facultad;

INSERT IGNORE INTO plan_estudios (carrera_id, curso_id, ciclo, tipo)
SELECT r.id, c.id, t.ciclo, t.tipo
FROM tmp_universidad_oferta t JOIN carreras r ON r.codigo = t.carrera JOIN cursos c ON c.codigo = t.curso;

CREATE TEMPORARY TABLE tmp_universidad_alumnos (
  dni CHAR(8) PRIMARY KEY, carrera_id INT UNSIGNED, ciclo INT, grupo INT, nombres VARCHAR(100), apellidos VARCHAR(100)
);
INSERT INTO tmp_universidad_alumnos
WITH RECURSIVE secuencia(n) AS (
  SELECT 1 UNION ALL SELECT n + 1 FROM secuencia WHERE n < 210
)
SELECT 96000000 + t.posicion * 1000 + x.n, r.id, 1 + FLOOR((x.n - 1) / 70),
  1 + FLOOR(MOD(x.n - 1, 70) / 35),
  ELT(1 + MOD(x.n + t.posicion * 3, 34), 'Adriana', 'Alberto', 'Alejandra', 'Andrés', 'Beatriz', 'Benjamín', 'Camila', 'César', 'Daniela', 'David', 'Elena', 'Emilio', 'Estela', 'Felipe', 'Gabriel', 'Inés', 'Isabel', 'Javier', 'Julia', 'Leonardo', 'Lucía', 'Luis', 'Mariana', 'Mateo', 'Natalia', 'Nicolás', 'Paula', 'Rafael', 'Renata', 'Rosa', 'Samuel', 'Sara', 'Teresa', 'Valeria'),
  CONCAT(ELT(1 + MOD(x.n * 7 + t.posicion, 41), 'Aguilar', 'Alarcón', 'Álvarez', 'Arce', 'Arias', 'Bravo', 'Caballero', 'Cáceres', 'Campos', 'Castro', 'Córdova', 'Delgado', 'Díaz', 'Espinoza', 'Flores', 'Gálvez', 'García', 'Guerrero', 'Herrera', 'Jiménez', 'León', 'Mendoza', 'Montes', 'Morales', 'Navarro', 'Ortega', 'Paredes', 'Peña', 'Ponce', 'Ramírez', 'Reyes', 'Rivera', 'Rojas', 'Salinas', 'Santos', 'Silva', 'Soto', 'Torres', 'Vega', 'Vidal', 'Zavala'), ' ',
    ELT(1 + MOD(x.n * 17 + t.posicion * 11 + 9, 41), 'Aguilar', 'Alarcón', 'Álvarez', 'Arce', 'Arias', 'Bravo', 'Caballero', 'Cáceres', 'Campos', 'Castro', 'Córdova', 'Delgado', 'Díaz', 'Espinoza', 'Flores', 'Gálvez', 'García', 'Guerrero', 'Herrera', 'Jiménez', 'León', 'Mendoza', 'Montes', 'Morales', 'Navarro', 'Ortega', 'Paredes', 'Peña', 'Ponce', 'Ramírez', 'Reyes', 'Rivera', 'Rojas', 'Salinas', 'Santos', 'Silva', 'Soto', 'Torres', 'Vega', 'Vidal', 'Zavala'))
FROM secuencia x CROSS JOIN tmp_universidad_carreras t JOIN carreras r ON r.codigo = t.codigo;

INSERT IGNORE INTO estudiantes (dni, nombres, apellidos, correo, carrera_id)
SELECT dni, nombres, apellidos, CONCAT('alumno.', dni, '@campus.example.test'), carrera_id FROM tmp_universidad_alumnos;

CREATE TEMPORARY TABLE tmp_universidad_secciones (
  periodo_id INT UNSIGNED, carrera_id INT UNSIGNED, ciclo INT, grupo INT, curso_id INT UNSIGNED,
  docente_id INT UNSIGNED, codigo VARCHAR(4), aula VARCHAR(30), dia INT,
  hora_inicio TIME, hora_fin TIME, historico BOOLEAN,
  PRIMARY KEY (periodo_id, carrera_id, ciclo, grupo, curso_id)
);
INSERT INTO tmp_universidad_secciones
SELECT p.id, r.id, o.ciclo, g.numero, c.id, d.id, CONCAT(r.codigo, g.numero),
  CONCAT('Campus-', r.codigo, '-', g.numero), o.dia,
  MAKETIME(8 + (o.ciclo - 1) * 4 + (g.numero - 1) * 2, 0, 0),
  MAKETIME(10 + (o.ciclo - 1) * 4 + (g.numero - 1) * 2, 0, 0), p.codigo = '2026-I'
FROM tmp_universidad_oferta o JOIN carreras r ON r.codigo = o.carrera
JOIN cursos c ON c.codigo = o.curso AND c.especialidad = o.especialidad
JOIN docentes d ON d.dni = o.profesor AND d.especialidad = c.especialidad
JOIN periodos p ON (p.codigo = '2026-II' AND p.estado = 'ABIERTO') OR (p.codigo = '2026-I' AND p.estado = 'CERRADO' AND o.ciclo < 3)
CROSS JOIN (SELECT 1 AS numero UNION ALL SELECT 2) g;

INSERT IGNORE INTO secciones (curso_id, periodo_id, codigo, docente_id, aula, dia, hora_inicio, hora_fin, cupo)
SELECT curso_id, periodo_id, codigo, docente_id, aula, dia, hora_inicio, hora_fin, 40
FROM tmp_universidad_secciones;

CREATE TEMPORARY TABLE tmp_universidad_destinos (
  seccion_id INT UNSIGNED PRIMARY KEY, carrera_id INT UNSIGNED, ciclo INT, grupo INT, historico BOOLEAN
);
INSERT INTO tmp_universidad_destinos
SELECT s.id, t.carrera_id, t.ciclo, t.grupo, t.historico
FROM tmp_universidad_secciones t JOIN secciones s
  ON s.curso_id = t.curso_id AND s.periodo_id = t.periodo_id AND s.codigo = t.codigo
  AND s.docente_id = t.docente_id AND s.dia = t.dia AND s.hora_inicio = t.hora_inicio AND s.hora_fin = t.hora_fin
WHERE s.acta_cerrada_en IS NULL;

INSERT IGNORE INTO evaluaciones (seccion_id, nombre, peso, orden)
SELECT t.seccion_id, v.nombre, v.peso, v.orden
FROM tmp_universidad_destinos t
CROSS JOIN (
  SELECT 'Práctica' AS nombre, 20 AS peso, 1 AS orden UNION ALL
  SELECT 'Parcial', 25, 2 UNION ALL SELECT 'Proyecto', 25, 3 UNION ALL SELECT 'Final', 30, 4
) v
WHERE NOT EXISTS (SELECT 1 FROM evaluaciones e WHERE e.seccion_id = t.seccion_id);

INSERT IGNORE INTO matriculas (estudiante_id, seccion_id)
SELECT e.id, s.id
FROM tmp_universidad_destinos t JOIN secciones s ON s.id = t.seccion_id
JOIN tmp_universidad_alumnos a ON a.carrera_id = t.carrera_id AND a.ciclo = t.ciclo + t.historico AND a.grupo = t.grupo
JOIN estudiantes e ON e.dni = a.dni AND e.carrera_id = a.carrera_id
JOIN plan_estudios p ON p.carrera_id = e.carrera_id AND p.curso_id = s.curso_id AND p.ciclo = t.ciclo;

INSERT IGNORE INTO notas (matricula_id, evaluacion_id, calificacion)
SELECT m.id, v.id,
  LEAST(20, 7.5 + MOD(CRC32(CONCAT(e.dni, '/', c.codigo)), 900) / 100
    + MOD(CRC32(CONCAT(e.dni, '/', c.codigo, '/', v.orden)), 351) / 100)
FROM tmp_universidad_destinos t JOIN secciones s ON s.id = t.seccion_id
JOIN cursos c ON c.id = s.curso_id
JOIN matriculas m ON m.seccion_id = s.id AND m.estado = 'MATRICULADO'
JOIN estudiantes e ON e.id = m.estudiante_id
JOIN tmp_universidad_alumnos a ON a.dni = e.dni AND a.carrera_id = e.carrera_id AND a.grupo = t.grupo AND a.ciclo = t.ciclo + t.historico
JOIN evaluaciones v ON v.seccion_id = s.id
WHERE t.historico OR v.orden <= 2;

CREATE TEMPORARY TABLE tmp_universidad_cierres (seccion_id INT UNSIGNED PRIMARY KEY);
INSERT INTO tmp_universidad_cierres
SELECT t.seccion_id FROM tmp_universidad_destinos t
WHERE t.historico AND EXISTS (
  SELECT 1 FROM matriculas m WHERE m.seccion_id = t.seccion_id AND m.estado = 'MATRICULADO'
)
AND NOT EXISTS (
  SELECT 1 FROM matriculas m JOIN estudiantes e ON e.id = m.estudiante_id
  LEFT JOIN tmp_universidad_alumnos a ON a.dni = e.dni AND a.carrera_id = e.carrera_id AND a.grupo = t.grupo AND a.ciclo = t.ciclo + 1
  JOIN vw_promedios_matricula v ON v.matricula_id = m.id
  WHERE m.seccion_id = t.seccion_id AND m.estado = 'MATRICULADO'
    AND (a.dni IS NULL OR v.peso_evaluado <> 100)
);

UPDATE matriculas m JOIN tmp_universidad_cierres t ON t.seccion_id = m.seccion_id
JOIN vw_promedios_matricula v ON v.matricula_id = m.id
SET m.promedio_final = v.promedio_acumulado,
    m.estado = IF(v.promedio_acumulado >= 11, 'APROBADO', 'DESAPROBADO')
WHERE m.estado = 'MATRICULADO';

UPDATE secciones s JOIN tmp_universidad_cierres t ON t.seccion_id = s.id
SET s.acta_cerrada_en = '2026-07-24 18:00:00' WHERE s.acta_cerrada_en IS NULL;

DROP TEMPORARY TABLE tmp_universidad_cierres, tmp_universidad_destinos, tmp_universidad_secciones,
  tmp_universidad_alumnos, tmp_universidad_oferta, tmp_universidad_carreras;

COMMIT;
