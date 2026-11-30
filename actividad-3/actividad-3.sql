-- =====================================================================
-- Actividad 3 - Base de datos geografia (MySQL / MariaDB)
-- Grupo 08
-- Integrantes: Foronda Sanchez Juan Pablo, Mena Clarete Ana Sofia,
--              Torres Cortes Valery Nikolle
-- =====================================================================
-- Requisito: haber importado data_geografia.sql (crea la base geografia).
-- Cliente:   mysql -u root -p --default-character-set=utf8mb4
--            (o: mariadb -u root -p --default-character-set=utf8mb4)
-- Uso:       ejecutar los bloques en el orden en que aparecen y tomar la
--            captura de cada uno, mostrando los resultados tal como salen.
-- =====================================================================

SET NAMES utf8mb4;
USE geografia;


-- =====================================================================
-- CONSULTAS SOBRE LA CARGA ORIGINAL (1 y 2)
-- =====================================================================

-- Pregunta 1
-- Tipos de division administrativa existentes, sin repetirlos.
SELECT DISTINCT tipo AS tipo_division_administrativa
FROM departamento
ORDER BY tipo;


-- Pregunta 2
-- Ciudades de Colombia cuyo nombre comienza por "B", con su departamento y pais.
SELECT c.nombre AS ciudad,
       d.nombre AS departamento,
       p.nombre AS pais
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'B%'
ORDER BY c.nombre;


-- =====================================================================
-- CHECK-IN: PASO COMUN C1
-- =====================================================================

-- Paso comun C1
-- Poblacion estimada (habitantes) en ciudad: entero >= 0, admite NULL.

-- Antes
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN poblacion_estimada INT UNSIGNED NULL,
  ADD CONSTRAINT chk_ciudad_poblacion
      CHECK (poblacion_estimada IS NULL OR poblacion_estimada >= 0);

-- Despues (comprobacion)
DESCRIBE ciudad;
SHOW COLUMNS FROM ciudad LIKE 'poblacion_estimada';


-- =====================================================================
-- CONSULTAS SOBRE LA CARGA ORIGINAL (3 y 4)
-- =====================================================================
-- Estas consultas se evaluan sobre la carga original. Opciones de la guia:
--   a) recargar el script:  SOURCE data_geografia.sql;
--      y volver a ejecutar el bloque "Paso comun C1" antes de seguir con C2.
--   b) ejecutarlas en una copia local sin cambios.
-- Nota: C1 solo agrega una columna vacia, no cambia estas consultas.

-- Pregunta 3
-- Todas las divisiones administrativas de America, con sus ciudades cuyo
-- nombre empieza por "San". Las divisiones sin ciudades que cumplan la
-- condicion tambien aparecen (LEFT JOIN con la condicion dentro del ON).
-- Criterio: LIKE 'San%' es literal (incluye p. ej. "Santa Marta").
-- Si el grupo decide contar solo la palabra "San", usar LIKE 'San %'.
SELECT p.nombre AS pais,
       d.nombre AS division_administrativa,
       c.nombre AS ciudad
FROM departamento d
JOIN pais p         ON p.id_pais = d.id_pais
JOIN continente co  ON co.id_continente = p.id_continente
LEFT JOIN ciudad c  ON c.id_departamento = d.id_departamento
                   AND c.nombre LIKE 'San%'
WHERE co.nombre = 'América'
ORDER BY p.nombre, d.nombre, c.nombre;


-- Pregunta 4
-- Numero de ciudades registradas por cada division administrativa de
-- Colombia, incluyendo las que tienen cero (LEFT JOIN + COUNT de la ciudad).
SELECT d.nombre AS division_administrativa,
       COUNT(c.id_ciudad) AS total_ciudades
FROM departamento d
JOIN pais p        ON p.id_pais = d.id_pais
LEFT JOIN ciudad c ON c.id_departamento = d.id_departamento
WHERE p.codigo_iso2 = 'CO'
GROUP BY d.id_departamento, d.nombre
ORDER BY d.nombre;


-- =====================================================================
-- PREPARACION COMUN: C2 a C9
-- (requiere que C1 este aplicado)
-- =====================================================================

-- Paso comun C2
-- Superficie en km2 con dos decimales: > 0 si se conoce, NULL si no.

-- Antes
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN superficie_km2 DECIMAL(10,2) NULL,
  ADD CONSTRAINT chk_ciudad_superficie
      CHECK (superficie_km2 IS NULL OR superficie_km2 > 0);

-- Despues (comprobacion)
DESCRIBE ciudad;
SHOW COLUMNS FROM ciudad LIKE 'superficie_km2';


-- Paso comun C3
-- Indicador activo/inactivo: los registros existentes y los nuevos quedan activos.

-- Antes
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN activo TINYINT(1) NOT NULL DEFAULT 1,
  ADD CONSTRAINT chk_ciudad_activo CHECK (activo IN (0, 1));

-- Despues (comprobacion): todos deben quedar con activo = 1
DESCRIBE ciudad;
SELECT activo, COUNT(*) AS total FROM ciudad GROUP BY activo;


-- Paso comun C4
-- Año de referencia de las estimaciones: admite NULL.

-- Antes
DESCRIBE ciudad;

ALTER TABLE ciudad
  ADD COLUMN anio_referencia SMALLINT UNSIGNED NULL;

-- Despues (comprobacion)
DESCRIBE ciudad;
SHOW COLUMNS FROM ciudad LIKE 'anio_referencia';


-- Paso comun C5
-- Nombre de la ciudad a 200 caracteres, conservando NOT NULL.

-- Antes
SHOW COLUMNS FROM ciudad LIKE 'nombre';

ALTER TABLE ciudad
  MODIFY COLUMN nombre VARCHAR(200) NOT NULL;

-- Despues (comprobacion): VARCHAR(200), NOT NULL, y el indice unico se conserva
SHOW COLUMNS FROM ciudad LIKE 'nombre';
SHOW INDEX FROM ciudad;


-- Paso comun C6
-- Columna temporal "observaciones" en departamento: crear, comprobar y eliminar.

-- Antes
SELECT COUNT(*) AS departamentos_antes FROM departamento;

ALTER TABLE departamento
  ADD COLUMN observaciones VARCHAR(250) NULL;

-- Comprobacion: la columna existe
SHOW COLUMNS FROM departamento LIKE 'observaciones';

ALTER TABLE departamento
  DROP COLUMN observaciones;

-- Despues (comprobacion): la columna ya no existe y no se perdieron datos
SHOW COLUMNS FROM departamento LIKE 'observaciones';   -- Empty set
SELECT COUNT(*) AS departamentos_despues FROM departamento;
DESCRIBE departamento;


-- Paso comun C7
-- Poblacion y superficie de las diez ciudades de la tabla de datos de
-- practica, con 2026 como año de referencia. Las demas no se modifican.

-- Antes
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520',
                          '76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;

UPDATE ciudad SET poblacion_estimada = 2500000, superficie_km2 =  380.00, anio_referencia = 2026 WHERE codigo_divipola = '05001'; -- Medellín
UPDATE ciudad SET poblacion_estimada =  550000, superficie_km2 =  150.00, anio_referencia = 2026 WHERE codigo_divipola = '05088'; -- Bello
UPDATE ciudad SET poblacion_estimada = 2200000, superficie_km2 =  560.00, anio_referencia = 2026 WHERE codigo_divipola = '76001'; -- Cali
UPDATE ciudad SET poblacion_estimada =  310000, superficie_km2 = 6078.00, anio_referencia = 2026 WHERE codigo_divipola = '76109'; -- Buenaventura
UPDATE ciudad SET poblacion_estimada =  350000, superficie_km2 = 1160.00, anio_referencia = 2026 WHERE codigo_divipola = '76520'; -- Palmira
UPDATE ciudad SET poblacion_estimada =  210000, superficie_km2 =  910.00, anio_referencia = 2026 WHERE codigo_divipola = '76834'; -- Tuluá
UPDATE ciudad SET poblacion_estimada =  130000, superficie_km2 = 3300.00, anio_referencia = 2026 WHERE codigo_divipola = '27001'; -- Quibdó
UPDATE ciudad SET poblacion_estimada =  320000, superficie_km2 =  512.00, anio_referencia = 2026 WHERE codigo_divipola = '19001'; -- Popayán
UPDATE ciudad SET poblacion_estimada =  400000, superficie_km2 = 1100.00, anio_referencia = 2026 WHERE codigo_divipola = '52001'; -- Pasto
UPDATE ciudad SET poblacion_estimada =  115000, superficie_km2 = 1700.00, anio_referencia = 2026 WHERE codigo_divipola = '52356'; -- Ipiales

-- Despues (comprobacion)
SELECT codigo_divipola, nombre, poblacion_estimada, superficie_km2, anio_referencia
FROM ciudad
WHERE codigo_divipola IN ('05001','05088','76001','76109','76520',
                          '76834','27001','19001','52001','52356')
ORDER BY codigo_divipola;
SELECT COUNT(*) AS ciudades_con_poblacion FROM ciudad WHERE poblacion_estimada IS NOT NULL; -- debe dar 10
SELECT COUNT(*) AS ciudades_sin_poblacion FROM ciudad WHERE poblacion_estimada IS NULL;     -- las demas, sin tocar


-- Paso comun C8
-- Division ficticia "Zona de Pruebas" en Colombia (tabla departamento).

-- Antes
SELECT COUNT(*) AS divisiones_antes FROM departamento;
SELECT * FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR';   -- Empty set

INSERT INTO departamento (id_pais, codigo_iso3166_2, codigo_local, nombre, tipo)
VALUES ((SELECT id_pais FROM pais WHERE codigo_iso2 = 'CO'),
        'CO-ZPR', NULL, 'Zona de Pruebas', 'Zona experimental');

-- Despues (comprobacion)
SELECT COUNT(*) AS divisiones_despues FROM departamento;
SELECT d.*, p.nombre AS pais
FROM departamento d
JOIN pais p ON p.id_pais = d.id_pais
WHERE d.codigo_iso3166_2 = 'CO-ZPR';


-- Paso comun C9
-- Dos ciudades ficticias asociadas con la Zona de Pruebas, sin DIVIPOLA y
-- con 2026 como año de referencia. "activo" toma el valor por defecto (1).

-- Antes
SELECT COUNT(*) AS ciudades_antes FROM ciudad;

INSERT INTO ciudad (id_departamento, codigo_divipola, nombre,
                    poblacion_estimada, superficie_km2, anio_referencia)
VALUES
  ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
   NULL, 'Puerto Laboratorio', 12000, 40.00, 2026),
  ((SELECT id_departamento FROM departamento WHERE codigo_iso3166_2 = 'CO-ZPR'),
   NULL, 'Villa Ensayo',        8000, 25.00, 2026);

-- Despues (comprobacion)
SELECT COUNT(*) AS ciudades_despues FROM ciudad;
SELECT c.id_ciudad, c.codigo_divipola, c.nombre, d.nombre AS division,
       c.poblacion_estimada, c.superficie_km2, c.activo, c.anio_referencia
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-ZPR';


-- =====================================================================
-- CONSULTAS DE ANALISIS (5 y 6)
-- =====================================================================

-- Pregunta 5
-- Densidad conjunta por departamento, solo con las ciudades que tienen
-- poblacion Y superficie conocidas: poblacion acumulada / superficie
-- acumulada (no es el promedio de las densidades de cada ciudad).
SELECT d.nombre AS departamento,
       COUNT(*) AS ciudades_con_ambos_datos,
       SUM(c.poblacion_estimada) AS poblacion_acumulada,
       SUM(c.superficie_km2) AS superficie_acumulada_km2,
       ROUND(SUM(c.poblacion_estimada) / SUM(c.superficie_km2), 2) AS densidad_hab_por_km2
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE c.poblacion_estimada IS NOT NULL
  AND c.superficie_km2 IS NOT NULL
GROUP BY d.id_departamento, d.nombre
ORDER BY densidad_hab_por_km2 DESC;


-- Pregunta 6
-- Ciudades cuya poblacion conocida supera el promedio de las ciudades con
-- poblacion conocida de su propio departamento (comparacion estricta, >).
SELECT c.nombre AS ciudad,
       d.nombre AS departamento,
       c.poblacion_estimada,
       ROUND(prom.promedio, 2) AS promedio_del_departamento
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN (SELECT id_departamento, AVG(poblacion_estimada) AS promedio
      FROM ciudad
      WHERE poblacion_estimada IS NOT NULL
      GROUP BY id_departamento) prom
  ON prom.id_departamento = c.id_departamento
WHERE c.poblacion_estimada > prom.promedio
ORDER BY d.nombre, c.poblacion_estimada DESC;


-- =====================================================================
-- OPERACIONES DE MANTENIMIENTO (7 y 8)
-- =====================================================================

-- Pregunta 7
-- Aumento del 5 % a la poblacion de las ciudades del Valle del Cauca con
-- estimacion conocida, redondeado al habitante mas cercano.
-- OJO: ejecutar UNA sola vez; si se repite, aumenta otro 5 % encima.

-- Antes
SELECT c.id_ciudad, c.nombre, c.poblacion_estimada
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-VAC'
ORDER BY c.nombre;

UPDATE ciudad
SET poblacion_estimada = ROUND(poblacion_estimada * 1.05)
WHERE id_departamento = (SELECT id_departamento
                         FROM departamento
                         WHERE codigo_iso3166_2 = 'CO-VAC')
  AND poblacion_estimada IS NOT NULL;

-- Despues (comprobacion)
SELECT c.id_ciudad, c.nombre, c.poblacion_estimada
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
WHERE d.codigo_iso3166_2 = 'CO-VAC'
ORDER BY c.nombre;


-- Pregunta 8
-- En una copia desechable de la base: retirar las ciudades de Colombia cuyo
-- nombre comienza por "San" y cuya poblacion es desconocida; documentar los
-- registros afectados y restaurar la copia a su estado anterior.
-- (Mismo criterio de "San" que en la Pregunta 3: LIKE 'San%'.)

-- 8.1 Copia desechable (solo las tablas necesarias)
DROP DATABASE IF EXISTS geografia_copia;
CREATE DATABASE geografia_copia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

CREATE TABLE geografia_copia.pais         LIKE geografia.pais;
INSERT INTO  geografia_copia.pais         SELECT * FROM geografia.pais;
CREATE TABLE geografia_copia.departamento LIKE geografia.departamento;
INSERT INTO  geografia_copia.departamento SELECT * FROM geografia.departamento;
CREATE TABLE geografia_copia.ciudad       LIKE geografia.ciudad;
INSERT INTO  geografia_copia.ciudad       SELECT * FROM geografia.ciudad;

USE geografia_copia;

-- 8.2 Estado antes del borrado
SELECT COUNT(*) AS ciudades_antes FROM ciudad;

-- 8.3 Documentar los registros afectados (queda respaldo en ciudades_afectadas)
CREATE TABLE ciudades_afectadas AS
SELECT c.*
FROM ciudad c
JOIN departamento d ON d.id_departamento = c.id_departamento
JOIN pais p         ON p.id_pais = d.id_pais
WHERE p.codigo_iso2 = 'CO'
  AND c.nombre LIKE 'San%'
  AND c.poblacion_estimada IS NULL;

SELECT a.id_ciudad, a.codigo_divipola, a.nombre, d.nombre AS departamento,
       a.poblacion_estimada
FROM ciudades_afectadas a
JOIN departamento d ON d.id_departamento = a.id_departamento
ORDER BY a.nombre;
SELECT COUNT(*) AS registros_afectados FROM ciudades_afectadas;

-- 8.4 Borrado en la copia
DELETE FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM ciudades_afectadas);

-- Comprobacion despues del borrado
SELECT COUNT(*) AS ciudades_despues_del_borrado FROM ciudad;
SELECT COUNT(*) AS afectadas_que_siguen_en_ciudad
FROM ciudad
WHERE id_ciudad IN (SELECT id_ciudad FROM ciudades_afectadas);   -- debe dar 0

-- 8.5 Restaurar la copia a su estado anterior
INSERT INTO ciudad SELECT * FROM ciudades_afectadas;

-- Comprobacion de la restauracion
SELECT COUNT(*) AS ciudades_restauradas FROM ciudad;   -- igual a ciudades_antes
SELECT COUNT(*) AS filas_distintas_frente_al_original
FROM geografia.ciudad o
LEFT JOIN geografia_copia.ciudad k ON k.id_ciudad = o.id_ciudad
WHERE k.id_ciudad IS NULL
   OR NOT (k.id_departamento     <=> o.id_departamento
       AND k.codigo_divipola     <=> o.codigo_divipola
       AND k.nombre              <=> o.nombre
       AND k.poblacion_estimada  <=> o.poblacion_estimada
       AND k.superficie_km2      <=> o.superficie_km2
       AND k.activo              <=> o.activo
       AND k.anio_referencia     <=> o.anio_referencia);     -- debe dar 0

-- 8.6 Volver a la base de trabajo (la copia es desechable)
USE geografia;
-- DROP DATABASE geografia_copia;   -- opcional, cuando ya tenga las capturas
