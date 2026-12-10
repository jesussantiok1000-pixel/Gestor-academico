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
