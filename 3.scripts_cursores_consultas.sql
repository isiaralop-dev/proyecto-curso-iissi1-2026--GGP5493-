SET NAMES utf8mb4;
USE gymrank;

-- VISTAS

CREATE OR REPLACE VIEW vwClientes AS
SELECT c.idCliente, u.email, u.nombre, c.fechaNacimiento,
       fn_edad(c.fechaNacimiento, CURDATE()) AS edad,
       fn_puntos_cliente(c.idCliente)        AS puntosTotales
  FROM Clientes c JOIN Usuarios u ON u.idUsuario = c.idCliente;

CREATE OR REPLACE VIEW vwEntrenamientos AS
SELECT e.idEntrenamiento, e.idCliente, e.nombre, e.fecha, e.ubicacion,
       COUNT(s.idSerie) AS numSeries,
       COALESCE(TIME_TO_SEC(TIMEDIFF(MAX(s.horaFin), MIN(s.horaInicio))) DIV 60, 0) AS duracionMin,
       COALESCE(SUM(s.puntosObtenidos), 0) AS puntosTotales
  FROM Entrenamientos e LEFT JOIN SeriesEjercicio s ON s.idEntrenamiento = e.idEntrenamiento
 GROUP BY e.idEntrenamiento, e.idCliente, e.nombre, e.fecha, e.ubicacion;

CREATE OR REPLACE VIEW vwProgresoMuscular AS
SELECT c.idCliente, g.grupoMuscular,
       fn_puntos_grupo(c.idCliente, g.grupoMuscular)                    AS puntos,
       fn_nivel_progreso(fn_puntos_grupo(c.idCliente, g.grupoMuscular)) AS nivel
  FROM Clientes c,
       (SELECT 'PECHO' AS grupoMuscular UNION SELECT 'BRAZO'
        UNION SELECT 'PIERNA' UNION SELECT 'ESPALDA') g;

CREATE OR REPLACE VIEW vwRanking AS
SELECT p.idClasificacion, p.idCliente, v.nombre, v.puntosTotales,
       (SELECT COUNT(*)
          FROM Participaciones p2 JOIN vwClientes v2 ON v2.idCliente = p2.idCliente
         WHERE p2.idClasificacion = p.idClasificacion
           AND v2.puntosTotales > v.puntosTotales) + 1 AS posicion
  FROM Participaciones p JOIN vwClientes v ON v.idCliente = p.idCliente;

SET @email_cliente  = 'ana.perez@correo.es';
SET @grupo          = NULL;                 -- PECHO, BRAZO, PIERNA, ESPALDA o NULL (todos)
SET @texto_busqueda = 'press';              -- fragmento del nombre del ejercicio
SET @fecha_ini      = '2026-11-01';
SET @fecha_fin      = '2026-11-30';
SET @min_puntos     = 5000;
SET @fecha_ref      = '2026-12-01';         -- fecha de referencia para medir la inactividad
SET @clasificacion  = 'Ranking General';
SET @ejercicio      = 'Press banca';
SET @fecha_entreno  = '2026-09-28';


-- RG-1 · Gestión de usuarios

SELECT email, nombre, edad, puntosTotales
  FROM vwClientes
 ORDER BY puntosTotales DESC, nombre;

SELECT t.tramoEdad,
       COUNT(*)                       AS numClientes,
       ROUND(AVG(t.puntosTotales), 2) AS mediaPuntos,
       MIN(t.edad)                    AS edadMinima,
       MAX(t.edad)                    AS edadMaxima
  FROM (SELECT edad, puntosTotales,
               CASE WHEN edad < 18 THEN '15-17 años'
                    WHEN edad < 30 THEN '18-29 años'
                    WHEN edad < 50 THEN '30-49 años'
                    ELSE '50-70 años' END AS tramoEdad
          FROM vwClientes) t
 GROUP BY t.tramoEdad
HAVING COUNT(*) >= 2
 ORDER BY edadMinima;

SELECT grupoMuscular, puntos, nivel
  FROM vwProgresoMuscular
 WHERE idCliente = fn_id_cliente(@email_cliente)
 ORDER BY puntos DESC;

SELECT u.email, u.nombre,
       MAX(e.fecha)                      AS ultimoEntrenamiento,
       DATEDIFF(@fecha_ref, MAX(e.fecha)) AS diasSinEntrenar
  FROM Clientes c
  JOIN Usuarios u            ON u.idUsuario = c.idCliente
  LEFT JOIN Entrenamientos e ON e.idCliente = c.idCliente AND e.fecha <= @fecha_ref
 GROUP BY c.idCliente, u.email, u.nombre
HAVING MAX(e.fecha) IS NULL OR MAX(e.fecha) <= DATE_SUB(@fecha_ref, INTERVAL 30 DAY)
 ORDER BY ultimoEntrenamiento, u.nombre;

SELECT p.grupoMuscular,
       (SELECT u.nombre
          FROM vwProgresoMuscular p2 JOIN Usuarios u ON u.idUsuario = p2.idCliente
         WHERE p2.grupoMuscular = p.grupoMuscular AND p2.puntos > 0
         ORDER BY p2.puntos DESC, p2.idCliente
         LIMIT 1) AS lider,
       MAX(p.puntos) AS puntos
  FROM vwProgresoMuscular p
 GROUP BY p.grupoMuscular
 ORDER BY puntos DESC;

-- RG-2 · Gestión de entrenamientos

SELECT fecha, nombre, ubicacion, duracionMin, puntosTotales
  FROM vwEntrenamientos
 WHERE idCliente = fn_id_cliente(@email_cliente)
 ORDER BY fecha;

SELECT u.nombre AS cliente, e.fecha, e.nombre AS entrenamiento,
       COUNT(*) AS numSeries, SUM(s.puntosObtenidos) AS puntos
  FROM Entrenamientos e
  JOIN Usuarios u        ON u.idUsuario       = e.idCliente
  JOIN SeriesEjercicio s ON s.idEntrenamiento = e.idEntrenamiento
 WHERE e.fecha BETWEEN @fecha_ini AND @fecha_fin
 GROUP BY e.idEntrenamiento, u.nombre, e.fecha, e.nombre
HAVING SUM(s.puntosObtenidos) >= @min_puntos
 ORDER BY puntos DESC, e.fecha;

SELECT YEAR(e.fecha) AS anio, MONTH(e.fecha) AS mes,
       COUNT(DISTINCT e.idEntrenamiento) AS numEntrenamientos,
       SUM(s.puntosObtenidos)            AS puntos,
       ROUND(AVG(s.puntosObtenidos), 2)  AS mediaPuntosSerie,
       MAX(s.puntosObtenidos)            AS mejorSerie
  FROM Entrenamientos e JOIN SeriesEjercicio s ON s.idEntrenamiento = e.idEntrenamiento
 WHERE e.idCliente = fn_id_cliente(@email_cliente)
 GROUP BY anio, mes
 ORDER BY anio, mes;

SELECT u.nombre AS cliente, v.fecha, v.nombre AS entrenamiento, v.puntosTotales
  FROM vwEntrenamientos v JOIN Usuarios u ON u.idUsuario = v.idCliente
 WHERE v.puntosTotales = (SELECT MAX(v2.puntosTotales)
                            FROM vwEntrenamientos v2
                           WHERE v2.idCliente = v.idCliente)
 ORDER BY v.puntosTotales DESC, cliente, v.fecha;


-- RG-3 · Gestión de ejercicios

SELECT nombre, grupoMuscular
  FROM Ejercicios
 WHERE (@grupo IS NULL OR grupoMuscular = @grupo)
   AND nombre LIKE CONCAT('%', COALESCE(@texto_busqueda, ''), '%')
 ORDER BY grupoMuscular, nombre;

SELECT ej.nombre, ej.grupoMuscular,
       COUNT(*)                    AS numSeries,
       COUNT(DISTINCT e.idCliente) AS numClientes
  FROM Ejercicios ej
  JOIN SeriesEjercicio s ON s.idEjercicio     = ej.idEjercicio
  JOIN Entrenamientos e  ON e.idEntrenamiento = s.idEntrenamiento
 GROUP BY ej.idEjercicio, ej.nombre, ej.grupoMuscular
 ORDER BY numSeries DESC, ej.nombre
 LIMIT 5;

SELECT nombre, grupoMuscular
  FROM Ejercicios
 WHERE idEjercicio NOT IN (SELECT idEjercicio FROM SeriesEjercicio)
 ORDER BY grupoMuscular, nombre;

SELECT ej.nombre, ej.grupoMuscular,
       COUNT(*)              AS numSeries,
       MIN(s.peso)           AS pesoMinimo,
       ROUND(AVG(s.peso), 2) AS pesoMedio,
       MAX(s.peso)           AS pesoMaximo
  FROM SeriesEjercicio s JOIN Ejercicios ej ON ej.idEjercicio = s.idEjercicio
 GROUP BY ej.idEjercicio, ej.nombre, ej.grupoMuscular
HAVING COUNT(*) >= 10
 ORDER BY pesoMedio DESC;

-- RG-4 · Gestión de series de ejercicio

SELECT s.horaInicio, s.horaFin, ej.nombre AS ejercicio, ej.grupoMuscular,
       s.repeticiones, s.peso, s.puntosObtenidos
  FROM SeriesEjercicio s JOIN Ejercicios ej ON ej.idEjercicio = s.idEjercicio
 WHERE s.idEntrenamiento = fn_id_entrenamiento(@email_cliente, @fecha_entreno)
 ORDER BY s.horaInicio;

SELECT ej.nombre AS ejercicio, ej.grupoMuscular,
       MAX(s.peso)            AS recordPeso,
       MAX(s.puntosObtenidos) AS mejorSerie
  FROM SeriesEjercicio s
  JOIN Ejercicios ej    ON ej.idEjercicio    = s.idEjercicio
  JOIN Entrenamientos e ON e.idEntrenamiento = s.idEntrenamiento
 WHERE e.idCliente = fn_id_cliente(@email_cliente)
 GROUP BY ej.idEjercicio, ej.nombre, ej.grupoMuscular
 ORDER BY recordPeso DESC, ej.nombre;

SELECT e.fecha, s.repeticiones, s.peso, s.puntosObtenidos
  FROM SeriesEjercicio s JOIN Entrenamientos e ON e.idEntrenamiento = s.idEntrenamiento
 WHERE e.idCliente = fn_id_cliente(@email_cliente)
   AND s.idEjercicio = fn_id_ejercicio(@ejercicio)
 ORDER BY e.fecha;

SELECT u.nombre AS cliente, ej.nombre AS ejercicio, e.fecha, s.repeticiones, s.peso, s.puntosObtenidos,
       ROUND(s.puntosObtenidos - (SELECT AVG(puntosObtenidos) FROM SeriesEjercicio), 2) AS sobreLaMedia
  FROM SeriesEjercicio s
  JOIN Ejercicios ej    ON ej.idEjercicio    = s.idEjercicio
  JOIN Entrenamientos e ON e.idEntrenamiento = s.idEntrenamiento
  JOIN Usuarios u       ON u.idUsuario       = e.idCliente
 ORDER BY s.puntosObtenidos DESC, e.fecha
 LIMIT 10;

-- RG-5 · Gestión de clasificaciones

SELECT cl.nombre,
       COUNT(*)                       AS numParticipantes,
       ROUND(AVG(v.puntosTotales), 2) AS mediaPuntos,
       MAX(v.puntosTotales)           AS maxPuntos
  FROM Clasificaciones cl
  JOIN Participaciones p ON p.idClasificacion = cl.idClasificacion
  JOIN vwClientes v      ON v.idCliente       = p.idCliente
 GROUP BY cl.idClasificacion, cl.nombre
HAVING COUNT(*) >= 2
 ORDER BY numParticipantes DESC, cl.nombre;

SELECT posicion, nombre, puntosTotales
  FROM vwRanking
 WHERE idClasificacion = fn_id_clasificacion(@clasificacion)
 ORDER BY posicion, nombre;

SELECT cl.nombre AS clasificacion, r.posicion,
       (SELECT COUNT(*) FROM Participaciones p WHERE p.idClasificacion = r.idClasificacion) AS participantes
  FROM vwRanking r JOIN Clasificaciones cl ON cl.idClasificacion = r.idClasificacion
 WHERE r.idCliente = fn_id_cliente(@email_cliente)
 ORDER BY r.posicion, cl.nombre;

SELECT cl.nombre AS clasificacion, r.nombre AS lider, r.puntosTotales
  FROM vwRanking r JOIN Clasificaciones cl ON cl.idClasificacion = r.idClasificacion
 WHERE r.posicion = 1
 ORDER BY cl.nombre, r.nombre;

-- CURSORES

DELIMITER //

DROP PROCEDURE IF EXISTS sp_cursor_informe_progreso//
CREATE PROCEDURE sp_cursor_informe_progreso(IN p_email VARCHAR(100))
BEGIN
    DECLARE v_fin       INT DEFAULT 0;
    DECLARE v_idCliente INT DEFAULT fn_id_cliente(p_email);
    DECLARE v_grupo     VARCHAR(10);
    DECLARE v_puntos    DECIMAL(12,2);
    DECLARE v_nivel     VARCHAR(10);
    DECLARE cur CURSOR FOR
        SELECT grupoMuscular, puntos, nivel FROM vwProgresoMuscular WHERE idCliente = v_idCliente;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

    CREATE OR REPLACE TEMPORARY TABLE tmp_informe (
        grupoMuscular VARCHAR(10), puntos DECIMAL(12,2), nivel VARCHAR(10),
        siguienteNivel VARCHAR(10), puntosParaSiguiente DECIMAL(12,2));

    OPEN cur;
    bucle: LOOP
        FETCH cur INTO v_grupo, v_puntos, v_nivel;
        IF v_fin = 1 THEN LEAVE bucle; END IF;
        INSERT INTO tmp_informe VALUES (v_grupo, v_puntos, v_nivel,
            CASE v_nivel WHEN 'GRIS' THEN 'VERDE' WHEN 'VERDE' THEN 'AZUL'
                         WHEN 'AZUL' THEN 'MORADO' WHEN 'MORADO' THEN 'DORADO' END,
            CASE v_nivel WHEN 'GRIS' THEN 3000 WHEN 'VERDE' THEN 10000
                         WHEN 'AZUL' THEN 25000 WHEN 'MORADO' THEN 50000 ELSE v_puntos END - v_puntos);
    END LOOP;
    CLOSE cur;

    SELECT * FROM tmp_informe ORDER BY puntos DESC;
    DROP TEMPORARY TABLE tmp_informe;
END//
-- Prueba --
CALL sp_cursor_informe_progreso('ana.perez@correo.es')//

DROP PROCEDURE IF EXISTS sp_cursor_ranking//
CREATE PROCEDURE sp_cursor_ranking(IN p_clasificacion VARCHAR(80))
BEGIN
    DECLARE v_fin             INT DEFAULT 0;
    DECLARE v_idClasificacion INT DEFAULT fn_id_clasificacion(p_clasificacion);
    DECLARE v_nombre          VARCHAR(80);
    DECLARE v_puntos          DECIMAL(12,2);
    DECLARE v_anterior        DECIMAL(12,2);
    DECLARE v_orden           INT DEFAULT 0;
    DECLARE v_posicion        INT DEFAULT 0;
    DECLARE cur CURSOR FOR
        SELECT v.nombre, v.puntosTotales
          FROM Participaciones p JOIN vwClientes v ON v.idCliente = p.idCliente
         WHERE p.idClasificacion = v_idClasificacion
         ORDER BY v.puntosTotales DESC, v.nombre;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fin = 1;

    CREATE OR REPLACE TEMPORARY TABLE tmp_ranking (posicion INT, nombre VARCHAR(80), puntosTotales DECIMAL(12,2));

    OPEN cur;
    bucle: LOOP
        FETCH cur INTO v_nombre, v_puntos;
        IF v_fin = 1 THEN LEAVE bucle; END IF;
        SET v_orden = v_orden + 1;
        IF v_anterior IS NULL OR v_puntos <> v_anterior THEN
            SET v_posicion = v_orden;
        END IF;
        SET v_anterior = v_puntos;
        INSERT INTO tmp_ranking VALUES (v_posicion, v_nombre, v_puntos);
    END LOOP;
    CLOSE cur;

    SELECT * FROM tmp_ranking ORDER BY posicion, nombre;
    DROP TEMPORARY TABLE tmp_ranking;
END//
-- Prueba --
CALL sp_cursor_ranking('Ranking General')//

DELIMITER ;