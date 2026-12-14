SET NAMES utf8mb4;
USE gymrank;

DELIMITER //
-- Clientes · RN-01 (15 <= edad <= 70) y jerarquía {disjunta}

DROP TRIGGER IF EXISTS trg_clientes_bi//
CREATE TRIGGER trg_clientes_bi
BEFORE INSERT ON Clientes
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Administradores WHERE idAdministrador = NEW.idCliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jerarquía: el usuario ya es administrador y no puede ser también cliente';
    END IF;
    IF fn_edad(NEW.fechaNacimiento, CURDATE()) NOT BETWEEN 15 AND 70 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-01: la edad del cliente debe estar entre 15 y 70 años';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_clientes_bu//
CREATE TRIGGER trg_clientes_bu
BEFORE UPDATE ON Clientes
FOR EACH ROW
BEGIN
    IF NEW.idCliente <> OLD.idCliente
       AND EXISTS (SELECT 1 FROM Administradores WHERE idAdministrador = NEW.idCliente) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jerarquía: el usuario ya es administrador y no puede ser también cliente';
    END IF;
    IF NEW.fechaNacimiento <> OLD.fechaNacimiento
       AND fn_edad(NEW.fechaNacimiento, CURDATE()) NOT BETWEEN 15 AND 70 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-01: la edad del cliente debe estar entre 15 y 70 años';
    END IF;
END//

-- Administradores · jerarquía {disjunta}

DROP TRIGGER IF EXISTS trg_administradores_bi//
CREATE TRIGGER trg_administradores_bi
BEFORE INSERT ON Administradores
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Clientes WHERE idCliente = NEW.idAdministrador) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jerarquía: el usuario ya es cliente y no puede ser también administrador';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_administradores_bu//
CREATE TRIGGER trg_administradores_bu
BEFORE UPDATE ON Administradores
FOR EACH ROW
BEGIN
    IF NEW.idAdministrador <> OLD.idAdministrador
       AND EXISTS (SELECT 1 FROM Clientes WHERE idCliente = NEW.idAdministrador) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Jerarquía: el usuario ya es cliente y no puede ser también administrador';
    END IF;
END//

-- Entrenamientos · RN-10 (fecha no futura) y RN-12 (fecha y cliente inmutables)

DROP TRIGGER IF EXISTS trg_entrenamientos_bi//
CREATE TRIGGER trg_entrenamientos_bi
BEFORE INSERT ON Entrenamientos
FOR EACH ROW
BEGIN
    IF NEW.fecha > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-10: no se puede registrar un entrenamiento con fecha futura';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_entrenamientos_bu//
CREATE TRIGGER trg_entrenamientos_bu
BEFORE UPDATE ON Entrenamientos
FOR EACH ROW
BEGIN
    IF NEW.fecha <> OLD.fecha OR NEW.idCliente <> OLD.idCliente THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-12: la fecha y el cliente de un entrenamiento no pueden modificarse';
    END IF;
END//

-- SeriesEjercicio · RN-03, RN-05, RN-06, RN-09 y composición (un entrenamiento contiene 1..* series)

DROP TRIGGER IF EXISTS trg_series_bi//
CREATE TRIGGER trg_series_bi
BEFORE INSERT ON SeriesEjercicio
FOR EACH ROW
BEGIN
    DECLARE v_idCliente INT;
    DECLARE v_fecha     DATE;
    DECLARE v_puntosDia DECIMAL(12,2);
    DECLARE v_maximo    DECIMAL(6,2);

    SELECT idCliente, fecha INTO v_idCliente, v_fecha
      FROM Entrenamientos WHERE idEntrenamiento = NEW.idEntrenamiento;

    SET v_puntosDia = (SELECT COALESCE(SUM(puntosObtenidos), 0)
                         FROM SeriesEjercicio WHERE idEntrenamiento = NEW.idEntrenamiento);
    IF v_puntosDia + NEW.repeticiones * NEW.peso > 20000 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-03: un cliente no puede superar los 20.000 puntos en un mismo día';
    END IF;

    IF EXISTS (SELECT 1
                 FROM SeriesEjercicio s JOIN Entrenamientos e ON e.idEntrenamiento = s.idEntrenamiento
                WHERE e.idCliente = v_idCliente AND s.idEjercicio = NEW.idEjercicio
                  AND ABS(DATEDIFF(e.fecha, v_fecha)) < 3) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-05: deben pasar al menos 3 días entre dos series del mismo ejercicio';
    END IF;

    SET v_maximo = (SELECT MAX(s.peso)
                      FROM SeriesEjercicio s JOIN Entrenamientos e ON e.idEntrenamiento = s.idEntrenamiento
                     WHERE e.idCliente = v_idCliente AND s.idEjercicio = NEW.idEjercicio
                       AND e.fecha >= v_fecha - INTERVAL 1 MONTH AND e.fecha < v_fecha);
    IF NEW.peso > 2 * v_maximo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-06: el peso no puede superar el doble del máximo registrado en el último mes';
    END IF;

    IF EXISTS (SELECT 1 FROM SeriesEjercicio
                WHERE idEntrenamiento = NEW.idEntrenamiento
                  AND NEW.horaInicio < horaFin AND NEW.horaFin > horaInicio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-09: las series de un mismo entrenamiento no pueden solaparse en el tiempo';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_series_bu//
CREATE TRIGGER trg_series_bu
BEFORE UPDATE ON SeriesEjercicio
FOR EACH ROW
BEGIN
    DECLARE v_idCliente INT;
    DECLARE v_fecha     DATE;
    DECLARE v_puntosDia DECIMAL(12,2);
    DECLARE v_maximo    DECIMAL(6,2);

    IF NEW.idEntrenamiento <> OLD.idEntrenamiento
       AND (SELECT COUNT(*) FROM SeriesEjercicio WHERE idEntrenamiento = OLD.idEntrenamiento) = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un entrenamiento debe contener al menos una serie';
    END IF;

    SELECT idCliente, fecha INTO v_idCliente, v_fecha
      FROM Entrenamientos WHERE idEntrenamiento = NEW.idEntrenamiento;

    SET v_puntosDia = (SELECT COALESCE(SUM(puntosObtenidos), 0)
                         FROM SeriesEjercicio
                        WHERE idEntrenamiento = NEW.idEntrenamiento AND idSerie <> OLD.idSerie);
    IF v_puntosDia + NEW.repeticiones * NEW.peso > 20000 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-03: un cliente no puede superar los 20.000 puntos en un mismo día';
    END IF;

    IF EXISTS (SELECT 1
                 FROM SeriesEjercicio s JOIN Entrenamientos e ON e.idEntrenamiento = s.idEntrenamiento
                WHERE e.idCliente = v_idCliente AND s.idEjercicio = NEW.idEjercicio
                  AND s.idSerie <> OLD.idSerie
                  AND ABS(DATEDIFF(e.fecha, v_fecha)) < 3) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-05: deben pasar al menos 3 días entre dos series del mismo ejercicio';
    END IF;

    SET v_maximo = (SELECT MAX(s.peso)
                      FROM SeriesEjercicio s JOIN Entrenamientos e ON e.idEntrenamiento = s.idEntrenamiento
                     WHERE e.idCliente = v_idCliente AND s.idEjercicio = NEW.idEjercicio
                       AND s.idSerie <> OLD.idSerie
                       AND e.fecha >= v_fecha - INTERVAL 1 MONTH AND e.fecha < v_fecha);
    IF NEW.peso > 2 * v_maximo THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-06: el peso no puede superar el doble del máximo registrado en el último mes';
    END IF;

    IF EXISTS (SELECT 1 FROM SeriesEjercicio
                WHERE idEntrenamiento = NEW.idEntrenamiento AND idSerie <> OLD.idSerie
                  AND NEW.horaInicio < horaFin AND NEW.horaFin > horaInicio) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'RN-09: las series de un mismo entrenamiento no pueden solaparse en el tiempo';
    END IF;
END//

DROP TRIGGER IF EXISTS trg_series_bd//
CREATE TRIGGER trg_series_bd
BEFORE DELETE ON SeriesEjercicio
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM SeriesEjercicio WHERE idEntrenamiento = OLD.idEntrenamiento) = 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Un entrenamiento debe contener al menos una serie';
    END IF;
END//

DELIMITER ;

-- Pruebas (deben dar un resultado fallido) --
/*
-- RN-03 · el día ya suma 1.000 puntos y 100 x 200 = 20.000 más supera el límite
CALL sp_registrar_serie('qa.reglas@correo.es', '2026-11-10', 'Sentadilla', 100, 200, '18:30', '18:40');
-- RN-03 al modificar · una sola serie de 10 x 2.500 = 25.000 puntos
UPDATE SeriesEjercicio SET peso = 2500 WHERE idEntrenamiento = fn_id_entrenamiento('qa.reglas@correo.es', '2026-11-10');
-- RN-05 · Press banca otra vez el mismo día
CALL sp_registrar_serie('qa.reglas@correo.es', '2026-11-10', 'Press banca', 8, 80, '19:00', '19:10');
-- RN-05 al modificar · la serie del 12/11 pasa a ser de Press banca (2 días después del 10/11)
UPDATE SeriesEjercicio SET idEjercicio = fn_id_ejercicio('Press banca') WHERE idEntrenamiento = fn_id_entrenamiento('qa.reglas@correo.es', '2026-11-12');
-- RN-06 · 201 kg en Press banca el 20/11 cuando el máximo del último mes es 100 kg
CALL sp_registrar_serie('qa.reglas@correo.es', '2026-11-20', 'Press banca', 5, 201, '19:00', '19:10');
-- RN-06 al modificar · la serie del 30/11 pasa de 60 a 125 kg (máximo del mes: 60 kg)
UPDATE SeriesEjercicio SET peso = 125 WHERE idEntrenamiento = fn_id_entrenamiento('qa.reglas@correo.es', '2026-11-30');
-- RN-09 · 18:05-18:15 se solapa con la serie de 18:00-18:10
CALL sp_registrar_serie('qa.reglas@correo.es', '2026-11-10', 'Remo con barra', 10, 50, '18:05', '18:15');
-- Composición · borrar la única serie del entrenamiento del 12/11
DELETE FROM SeriesEjercicio WHERE idEntrenamiento = fn_id_entrenamiento('qa.reglas@correo.es', '2026-11-12');
-- Composición · mover la única serie del 12/11 al entrenamiento del 10/11
UPDATE SeriesEjercicio SET idEntrenamiento = fn_id_entrenamiento('qa.reglas@correo.es', '2026-11-10'), horaInicio = '19:00', horaFin = '19:10' WHERE idEntrenamiento = fn_id_entrenamiento('qa.reglas@correo.es', '2026-11-12');
*/
