SET NAMES utf8mb4;
USE gymrank;

DELIMITER //

-- FUNCIONES DE APOYO: buscan un id a partir de un dato que lo identifica

DROP FUNCTION IF EXISTS fn_id_cliente//
CREATE FUNCTION fn_id_cliente(p_email VARCHAR(100)) RETURNS INT
READS SQL DATA
BEGIN
    RETURN (SELECT c.idCliente
              FROM Clientes c JOIN Usuarios u ON u.idUsuario = c.idCliente
             WHERE u.email = p_email);
END//

DROP FUNCTION IF EXISTS fn_id_entrenamiento//
CREATE FUNCTION fn_id_entrenamiento(p_email VARCHAR(100), p_fecha DATE) RETURNS INT
READS SQL DATA
BEGIN
    RETURN (SELECT e.idEntrenamiento
              FROM Entrenamientos e JOIN Usuarios u ON u.idUsuario = e.idCliente
             WHERE u.email = p_email AND e.fecha = p_fecha);
END//

DROP FUNCTION IF EXISTS fn_id_ejercicio//
CREATE FUNCTION fn_id_ejercicio(p_nombre VARCHAR(80)) RETURNS INT
READS SQL DATA
BEGIN
    RETURN (SELECT idEjercicio FROM Ejercicios WHERE nombre = p_nombre);
END//

DROP FUNCTION IF EXISTS fn_id_clasificacion//
CREATE FUNCTION fn_id_clasificacion(p_nombre VARCHAR(80)) RETURNS INT
READS SQL DATA
BEGIN
    RETURN (SELECT idClasificacion FROM Clasificaciones WHERE nombre = p_nombre);
END//

-- FUNCIONES DE ATRIBUTOS DERIVADOS

DROP FUNCTION IF EXISTS fn_edad//
CREATE FUNCTION fn_edad(p_fechaNacimiento DATE, p_fechaReferencia DATE) RETURNS INT
DETERMINISTIC
BEGIN
    RETURN TIMESTAMPDIFF(YEAR, p_fechaNacimiento, p_fechaReferencia);
END//
-- Prueba --
SELECT fn_edad('2011-12-14', '2026-12-14')//

DROP FUNCTION IF EXISTS fn_puntos_cliente//
CREATE FUNCTION fn_puntos_cliente(p_idCliente INT) RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    RETURN (SELECT COALESCE(SUM(s.puntosObtenidos), 0)
              FROM Entrenamientos e JOIN SeriesEjercicio s ON s.idEntrenamiento = e.idEntrenamiento
             WHERE e.idCliente = p_idCliente);
END//

DROP FUNCTION IF EXISTS fn_puntos_grupo//
CREATE FUNCTION fn_puntos_grupo(p_idCliente INT, p_grupo VARCHAR(10)) RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    RETURN (SELECT COALESCE(SUM(s.puntosObtenidos), 0)
              FROM Entrenamientos e
              JOIN SeriesEjercicio s ON s.idEntrenamiento = e.idEntrenamiento
              JOIN Ejercicios ej     ON ej.idEjercicio    = s.idEjercicio
             WHERE e.idCliente = p_idCliente AND ej.grupoMuscular = p_grupo);
END//

DROP FUNCTION IF EXISTS fn_nivel_progreso//
CREATE FUNCTION fn_nivel_progreso(p_puntos DECIMAL(12,2)) RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    RETURN CASE
               WHEN p_puntos >= 50000 THEN 'DORADO'
               WHEN p_puntos >= 25000 THEN 'MORADO'
               WHEN p_puntos >= 10000 THEN 'AZUL'
               WHEN p_puntos >=  3000 THEN 'VERDE'
               ELSE 'GRIS'
           END;
END//
-- Prueba --
SELECT fn_nivel_progreso(2999.99), fn_nivel_progreso(3000), fn_nivel_progreso(50000)//


-- PROCEDIMIENTOS DE ALTA (RG-1 a RG-5)

DROP PROCEDURE IF EXISTS sp_registrar_cliente//
CREATE PROCEDURE sp_registrar_cliente(IN p_email VARCHAR(100), IN p_contrasena VARCHAR(100),
                                      IN p_nombre VARCHAR(80), IN p_fechaNacimiento DATE)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
        INSERT INTO Usuarios (email, contrasena, nombre) VALUES (p_email, p_contrasena, p_nombre);
        INSERT INTO Clientes (idCliente, fechaNacimiento) VALUES (LAST_INSERT_ID(), p_fechaNacimiento);
    COMMIT;
END//

DROP PROCEDURE IF EXISTS sp_registrar_administrador//
CREATE PROCEDURE sp_registrar_administrador(IN p_email VARCHAR(100), IN p_contrasena VARCHAR(100),
                                            IN p_nombre VARCHAR(80))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
        INSERT INTO Usuarios (email, contrasena, nombre) VALUES (p_email, p_contrasena, p_nombre);
        INSERT INTO Administradores (idAdministrador) VALUES (LAST_INSERT_ID());
    COMMIT;
END//

DROP PROCEDURE IF EXISTS sp_crear_entrenamiento//
CREATE PROCEDURE sp_crear_entrenamiento(IN p_email VARCHAR(100), IN p_nombre VARCHAR(80),
                                        IN p_fecha DATE, IN p_ubicacion VARCHAR(100),
                                        IN p_ejercicio VARCHAR(80), IN p_repeticiones INT,
                                        IN p_peso DECIMAL(6,2), IN p_horaInicio TIME, IN p_horaFin TIME)
BEGIN
    DECLARE v_idCliente   INT DEFAULT fn_id_cliente(p_email);
    DECLARE v_idEjercicio INT DEFAULT fn_id_ejercicio(p_ejercicio);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    IF v_idCliente IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe ningún cliente con ese email';
    END IF;
    IF v_idEjercicio IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe ningún ejercicio con ese nombre';
    END IF;
    START TRANSACTION;
        INSERT INTO Entrenamientos (idCliente, nombre, fecha, ubicacion)
        VALUES (v_idCliente, p_nombre, p_fecha, p_ubicacion);
        INSERT INTO SeriesEjercicio (idEntrenamiento, idEjercicio, repeticiones, peso, horaInicio, horaFin)
        VALUES (LAST_INSERT_ID(), v_idEjercicio, p_repeticiones, p_peso, p_horaInicio, p_horaFin);
    COMMIT;
END//

DROP PROCEDURE IF EXISTS sp_registrar_serie//
CREATE PROCEDURE sp_registrar_serie(IN p_email VARCHAR(100), IN p_fecha DATE, IN p_ejercicio VARCHAR(80),
                                    IN p_repeticiones INT, IN p_peso DECIMAL(6,2),
                                    IN p_horaInicio TIME, IN p_horaFin TIME)
BEGIN
    DECLARE v_idEntrenamiento INT DEFAULT fn_id_entrenamiento(p_email, p_fecha);
    DECLARE v_idEjercicio     INT DEFAULT fn_id_ejercicio(p_ejercicio);
    IF v_idEntrenamiento IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El cliente no tiene ningún entrenamiento en esa fecha';
    END IF;
    IF v_idEjercicio IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe ningún ejercicio con ese nombre';
    END IF;
    INSERT INTO SeriesEjercicio (idEntrenamiento, idEjercicio, repeticiones, peso, horaInicio, horaFin)
    VALUES (v_idEntrenamiento, v_idEjercicio, p_repeticiones, p_peso, p_horaInicio, p_horaFin);
END//

DROP PROCEDURE IF EXISTS sp_unir_cliente_clasificacion//
CREATE PROCEDURE sp_unir_cliente_clasificacion(IN p_email VARCHAR(100), IN p_clasificacion VARCHAR(80))
BEGIN
    DECLARE v_idCliente       INT DEFAULT fn_id_cliente(p_email);
    DECLARE v_idClasificacion INT DEFAULT fn_id_clasificacion(p_clasificacion);
    IF v_idCliente IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe ningún cliente con ese email';
    END IF;
    IF v_idClasificacion IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No existe ninguna clasificación con ese nombre';
    END IF;
    INSERT INTO Participaciones (idClasificacion, idCliente) VALUES (v_idClasificacion, v_idCliente);
END//

DELIMITER ;