// Currículos ficticios de tres ciclos para probar una universidad con varias facultades.
// Cada área tiene un docente y una unidad por ciclo. Las unidades generales se comparten
// entre carreras y cada sección tiene un docente de la especialidad correspondiente.
const faculties = [
  ['ING', 'Ingeniería', 'Clara Benavides'],
  ['EMP', 'Ciencias Empresariales', 'Elisa Zambrano'],
  ['SAL', 'Ciencias de la Salud', 'Julián Aparicio'],
  ['EDU', 'Educación y Humanidades', 'Gloria Beltrán'],
  ['DER', 'Derecho y Ciencias Sociales', 'Pablo Herrera'],
  ['ARQ', 'Arquitectura y Diseño', 'Beatriz Vallejo'],
];

const degrees = [
  ['ING', 'IND', 'Ingeniería Industrial', [
    ['Gestión de operaciones', 'Fundamentos de producción', 'Planeamiento de operaciones', 'Simulación de procesos'],
    ['Calidad industrial', 'Normalización industrial', 'Control estadístico de calidad', 'Gestión de mejora continua'],
    ['Logística industrial', 'Introducción a la logística', 'Gestión de inventarios', 'Cadena de suministro'],
    ['Diseño industrial de procesos', 'Dibujo técnico', 'Diseño de estaciones de trabajo', 'Distribución de planta'],
  ]],
  ['ING', 'AMB', 'Ingeniería Ambiental', [
    ['Gestión ambiental', 'Fundamentos de ambiente', 'Evaluación ambiental', 'Auditoría ambiental'],
    ['Recursos hídricos', 'Introducción a la hidrología', 'Gestión del agua', 'Sistemas de cuencas'],
    ['Ecología aplicada', 'Ecología general', 'Ecología de poblaciones', 'Conservación de ecosistemas'],
    ['Ingeniería de residuos', 'Caracterización de residuos', 'Gestión de residuos sólidos', 'Economía circular'],
  ]],
  ['EMP', 'ADM', 'Administración', [
    ['Dirección de empresas', 'Teoría de la administración', 'Comportamiento organizacional', 'Dirección estratégica'],
    ['Finanzas empresariales', 'Fundamentos de finanzas', 'Presupuestos empresariales', 'Evaluación de inversiones'],
    ['Gestión comercial', 'Fundamentos de marketing', 'Investigación comercial', 'Estrategias de ventas'],
    ['Gestión del talento', 'Fundamentos de recursos humanos', 'Selección de personal', 'Desarrollo organizacional'],
  ]],
  ['EMP', 'CON', 'Contabilidad', [
    ['Contabilidad financiera', 'Contabilidad general', 'Estados financieros', 'Contabilidad intermedia'],
    ['Contabilidad de costos', 'Fundamentos de costos', 'Costos por procesos', 'Costos para decisiones'],
    ['Tributación', 'Introducción a la tributación', 'Tributación empresarial', 'Planeamiento tributario'],
    ['Auditoría contable', 'Fundamentos de auditoría', 'Control interno contable', 'Auditoría financiera'],
  ]],
  ['SAL', 'ENF', 'Enfermería', [
    ['Fundamentos de enfermería', 'Introducción a enfermería', 'Proceso del cuidado', 'Gestión del cuidado'],
    ['Anatomía y fisiología', 'Anatomía humana', 'Fisiología general', 'Fisiología de sistemas'],
    ['Salud comunitaria', 'Salud pública', 'Promoción de la salud', 'Enfermería comunitaria'],
    ['Comunicación clínica', 'Comunicación clínica inicial', 'Relación de ayuda', 'Trabajo en equipos de salud'],
  ]],
  ['SAL', 'NUT', 'Nutrición Humana', [
    ['Nutrición humana', 'Fundamentos de nutrición', 'Nutrición en el ciclo de vida', 'Evaluación nutricional'],
    ['Ciencia de alimentos', 'Ciencia de los alimentos', 'Composición de alimentos', 'Calidad alimentaria'],
    ['Nutrición comunitaria', 'Salud alimentaria', 'Educación alimentaria', 'Programas de nutrición comunitaria'],
    ['Gestión alimentaria', 'Introducción a servicios de alimentación', 'Gestión de menús', 'Gestión de operaciones alimentarias'],
  ]],
  ['EDU', 'EIN', 'Educación Inicial', [
    ['Didáctica inicial', 'Fundamentos de educación inicial', 'Didáctica del juego', 'Innovación didáctica inicial'],
    ['Desarrollo infantil', 'Desarrollo infantil temprano', 'Desarrollo socioemocional', 'Acompañamiento a la infancia'],
    ['Lenguajes artísticos', 'Expresión y movimiento', 'Taller de expresión artística', 'Lenguajes artísticos infantiles'],
    ['Currículo inicial', 'Introducción al currículo inicial', 'Diseño de experiencias de aprendizaje', 'Evaluación en educación inicial'],
  ]],
  ['EDU', 'EPR', 'Educación Primaria', [
    ['Pedagogía primaria', 'Fundamentos de pedagogía', 'Didáctica de educación primaria', 'Estrategias de aula'],
    ['Alfabetización', 'Lenguaje y comunicación escolar', 'Didáctica de la lectura', 'Didáctica de la escritura'],
    ['Matemática escolar', 'Razonamiento matemático escolar', 'Didáctica de la matemática', 'Resolución de problemas en primaria'],
    ['Evaluación educativa', 'Observación educativa', 'Evaluación formativa', 'Diseño de instrumentos educativos'],
  ]],
  ['DER', 'DRO', 'Derecho', [
    ['Derecho público', 'Introducción al Derecho', 'Derecho constitucional', 'Derecho administrativo'],
    ['Derecho civil', 'Fundamentos de Derecho civil', 'Derecho de las personas', 'Obligaciones civiles'],
    ['Argumentación jurídica', 'Lectura jurídica', 'Razonamiento jurídico', 'Argumentación y debate jurídico'],
    ['Historia jurídica', 'Historia del Derecho', 'Instituciones jurídicas', 'Derecho comparado introductorio'],
  ]],
  ['DER', 'SOC', 'Sociología', [
    ['Teoría sociológica', 'Introducción a la sociología', 'Teoría sociológica clásica', 'Teoría sociológica contemporánea'],
    ['Investigación social', 'Observación social', 'Métodos de investigación social', 'Análisis de datos sociales'],
    ['Sociología urbana', 'Estudios urbanos', 'Ciudad y sociedad', 'Sociología del territorio'],
    ['Participación social', 'Ciudadanía y sociedad', 'Organizaciones sociales', 'Participación comunitaria'],
  ]],
  ['ARQ', 'AUR', 'Arquitectura', [
    ['Diseño arquitectónico', 'Taller de diseño I', 'Taller de diseño II', 'Taller de diseño III'],
    ['Representación arquitectónica', 'Representación gráfica', 'Dibujo arquitectónico', 'Modelado arquitectónico'],
    ['Tecnología constructiva', 'Materiales de construcción', 'Sistemas constructivos', 'Tecnología de edificaciones'],
    ['Urbanismo', 'Fundamentos de urbanismo', 'Análisis de emplazamiento', 'Planeamiento urbano'],
  ]],
  ['ARQ', 'DGR', 'Diseño Gráfico', [
    ['Diseño visual', 'Fundamentos de diseño visual', 'Composición gráfica', 'Dirección de arte'],
    ['Tipografía', 'Introducción a la tipografía', 'Sistemas tipográficos', 'Diseño editorial'],
    ['Comunicación visual', 'Semiótica visual', 'Comunicación gráfica', 'Identidad visual'],
    ['Producción multimedia', 'Ilustración digital', 'Producción gráfica digital', 'Narrativas multimedia'],
  ]],
];

const common = [
  ['UNI-101', 'Pensamiento cuantitativo', 'Matemática universitaria', 'ING'],
  ['UNI-201', 'Investigación aplicada', 'Metodología de investigación', 'EDU'],
  ['UNI-301', 'Ética profesional', 'Ética profesional', 'DER'],
];

const firstNames = ['Adriana', 'Alberto', 'Alejandra', 'Andrés', 'Beatriz', 'Benjamín', 'Camila', 'César', 'Daniela', 'David',
  'Elena', 'Emilio', 'Estela', 'Felipe', 'Gabriel', 'Inés', 'Isabel', 'Javier', 'Julia', 'Leonardo', 'Lucía', 'Luis',
  'Mariana', 'Mateo', 'Natalia', 'Nicolás', 'Paula', 'Rafael', 'Renata', 'Rosa', 'Samuel', 'Sara', 'Teresa', 'Valeria'];
const surnames = ['Aguilar', 'Alarcón', 'Álvarez', 'Arce', 'Arias', 'Bravo', 'Caballero', 'Cáceres', 'Campos', 'Castro',
  'Córdova', 'Delgado', 'Díaz', 'Espinoza', 'Flores', 'Gálvez', 'García', 'Guerrero', 'Herrera', 'Jiménez', 'León', 'Mendoza',
  'Montes', 'Morales', 'Navarro', 'Ortega', 'Paredes', 'Peña', 'Ponce', 'Ramírez', 'Reyes', 'Rivera', 'Rojas', 'Salinas',
  'Santos', 'Silva', 'Soto', 'Torres', 'Vega', 'Vidal', 'Zavala'];

const studentsPerCareer = 210;
const cohortSize = 70;
const groupSize = 35;
const quote = (value) => typeof value === 'number' ? String(value) : "'" + value.replaceAll("'", "''") + "'";
const tuples = (rows) => rows.map((row) => '  (' + row.map(quote).join(', ') + ')').join(',\n');

function buildUniversitySeed() {
  const teachers = [];
  const offer = [];
  const teacherDni = (specialty) => {
    const n = teachers.length;
    const dni = String(95000001 + n);
    teachers.push([dni, firstNames[(n * 7) % firstNames.length],
      surnames[(n * 11) % surnames.length] + ' ' + surnames[(n * 17 + 9) % surnames.length],
      'prof.' + dni + '@campus.example.test', specialty]);
    return dni;
  };
  const commonCoordinators = common.map((item) => teacherDni(item[2]));

  for (const [faculty, degree, , areas] of degrees) {
    areas.forEach(([specialty, ...subjects], area) => {
      const dni = teacherDni(specialty);
      subjects.forEach((subject, index) => {
        const cycle = index + 1;
        offer.push([degree, faculty, cycle, area + 1, degree + '-' + cycle + '0' + (area + 1),
          subject, specialty, area === 0 ? 4 : 3, dni, dni, cycle === 3 && area === 3 ? 'ELECTIVO' : 'OBLIGATORIO']);
      });
    });
    common.forEach(([code, name, specialty, owner], index) => {
      offer.push([degree, owner, index + 1, 5, code, name, specialty, 3,
        commonCoordinators[index], teacherDni(specialty), 'OBLIGATORIO']);
    });
  }

  return `
-- Universidad ficticia · carga determinista e independiente de los casos de exposición.
INSERT IGNORE INTO facultades (codigo, nombre, decano) VALUES
${tuples(faculties)};

CREATE TEMPORARY TABLE tmp_universidad_carreras (
  codigo VARCHAR(16) PRIMARY KEY, facultad VARCHAR(16), nombre VARCHAR(120), posicion INT
);
INSERT INTO tmp_universidad_carreras VALUES
${tuples(degrees.map(([faculty, code, name], index) => [code, faculty, name, index]))};
INSERT IGNORE INTO carreras (codigo, nombre, facultad_id, ciclos)
SELECT t.codigo, t.nombre, f.id, 10 FROM tmp_universidad_carreras t JOIN facultades f ON f.codigo = t.facultad;

INSERT IGNORE INTO docentes (dni, nombres, apellidos, correo, especialidad) VALUES
${tuples(teachers)};

CREATE TEMPORARY TABLE tmp_universidad_oferta (
  carrera VARCHAR(16), facultad VARCHAR(16), ciclo INT, dia INT, curso VARCHAR(16),
  nombre VARCHAR(100), especialidad VARCHAR(100), creditos INT,
  coordinador CHAR(8), profesor CHAR(8), tipo VARCHAR(11),
  PRIMARY KEY (carrera, curso)
);
INSERT INTO tmp_universidad_oferta VALUES
${tuples(offer)};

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
  SELECT 1 UNION ALL SELECT n + 1 FROM secuencia WHERE n < ${studentsPerCareer}
)
SELECT 96000000 + t.posicion * 1000 + x.n, r.id, 1 + FLOOR((x.n - 1) / ${cohortSize}),
  1 + FLOOR(MOD(x.n - 1, ${cohortSize}) / ${groupSize}),
  ELT(1 + MOD(x.n + t.posicion * 3, ${firstNames.length}), ${firstNames.map(quote).join(', ')}),
  CONCAT(ELT(1 + MOD(x.n * 7 + t.posicion, ${surnames.length}), ${surnames.map(quote).join(', ')}), ' ',
    ELT(1 + MOD(x.n * 17 + t.posicion * 11 + 9, ${surnames.length}), ${surnames.map(quote).join(', ')}))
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
`;
}

module.exports = { buildUniversitySeed };
