SET NAMES utf8mb4;

DROP DATABASE IF EXISTS gymrank;
CREATE DATABASE gymrank CHARACTER SET utf8mb4;
USE gymrank;

-- Usuarios · MC: clase abstracta Usuario (RI-1)
CREATE TABLE Usuarios (
    idUsuario   INT          NOT NULL AUTO_INCREMENT,
    email       VARCHAR(100) NOT NULL,
    contrasena  VARCHAR(100) NOT NULL,
    nombre      VARCHAR(80)  NOT NULL,
    CONSTRAINT PK_Usuarios PRIMARY KEY (idUsuario),
    CONSTRAINT UQ_Usuarios_email UNIQUE (email),
    CONSTRAINT CK_Usuarios_RN02_contrasena CHECK (CHAR_LENGTH(contrasena) > 8)   
);

-- Clientes · MC: clase Cliente (RI-1). 
CREATE TABLE Clientes (
    idCliente        INT  NOT NULL,
    fechaNacimiento  DATE NOT NULL,
    CONSTRAINT PK_Clientes PRIMARY KEY (idCliente),
    CONSTRAINT FK_Clientes_Usuarios FOREIGN KEY (idCliente)
        REFERENCES Usuarios (idUsuario) ON DELETE CASCADE
);

-- Administradores · MC: clase Administrador (RI-1)
CREATE TABLE Administradores (
    idAdministrador  INT NOT NULL,
    CONSTRAINT PK_Administradores PRIMARY KEY (idAdministrador),
    CONSTRAINT FK_Administradores_Usuarios FOREIGN KEY (idAdministrador)
        REFERENCES Usuarios (idUsuario) ON DELETE CASCADE
);

-- Ejercicios · MC: clase Ejercicio y enumeración GrupoMuscular (RI-3)
CREATE TABLE Ejercicios (
    idEjercicio    INT         NOT NULL AUTO_INCREMENT,
    nombre         VARCHAR(80) NOT NULL,
    grupoMuscular  ENUM('PECHO', 'BRAZO', 'PIERNA', 'ESPALDA') NOT NULL,
    CONSTRAINT PK_Ejercicios PRIMARY KEY (idEjercicio),
    CONSTRAINT UQ_Ejercicios_nombre UNIQUE (nombre)
);

-- Entrenamientos · MC: clase Entrenamiento y asociación «realiza» (RI-2)
CREATE TABLE Entrenamientos (
    idEntrenamiento  INT          NOT NULL AUTO_INCREMENT,
    idCliente        INT          NOT NULL,
    nombre           VARCHAR(80)  NOT NULL,
    fecha            DATE         NOT NULL,
    ubicacion        VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Entrenamientos PRIMARY KEY (idEntrenamiento),
    CONSTRAINT FK_Entrenamientos_Clientes FOREIGN KEY (idCliente)
        REFERENCES Clientes (idCliente) ON DELETE CASCADE,
    CONSTRAINT UQ_Entrenamientos_RN04 UNIQUE (idCliente, fecha)                   
);

CREATE TABLE SeriesEjercicio (
    idSerie          INT          NOT NULL AUTO_INCREMENT,
    idEntrenamiento  INT          NOT NULL,
    idEjercicio      INT          NOT NULL,
    repeticiones     INT          NOT NULL,
    peso             DECIMAL(6,2) NOT NULL,                                       
    horaInicio       TIME         NOT NULL,
    horaFin          TIME         NOT NULL,
    puntosObtenidos  DECIMAL(10,2) GENERATED ALWAYS AS (repeticiones * peso) STORED, 
    CONSTRAINT PK_SeriesEjercicio PRIMARY KEY (idSerie),
    CONSTRAINT FK_Series_Entrenamientos FOREIGN KEY (idEntrenamiento)
        REFERENCES Entrenamientos (idEntrenamiento) ON DELETE CASCADE,            
    CONSTRAINT FK_Series_Ejercicios FOREIGN KEY (idEjercicio)
        REFERENCES Ejercicios (idEjercicio) ON DELETE RESTRICT,
    CONSTRAINT CK_Series_RN07 CHECK (repeticiones > 0 AND peso > 0),               
    CONSTRAINT CK_Series_RN09 CHECK (horaFin > horaInicio)                         
);

CREATE TABLE Clasificaciones (
    idClasificacion  INT         NOT NULL AUTO_INCREMENT,
    nombre           VARCHAR(80) NOT NULL,
    CONSTRAINT PK_Clasificaciones PRIMARY KEY (idClasificacion),
    CONSTRAINT UQ_Clasificaciones_nombre UNIQUE (nombre)
);

CREATE TABLE Participaciones (
    idClasificacion  INT NOT NULL,
    idCliente        INT NOT NULL,
    CONSTRAINT PK_Participaciones PRIMARY KEY (idClasificacion, idCliente),
    CONSTRAINT FK_Participaciones_Clasificaciones FOREIGN KEY (idClasificacion)
        REFERENCES Clasificaciones (idClasificacion) ON DELETE CASCADE,
    CONSTRAINT FK_Participaciones_Clientes FOREIGN KEY (idCliente)
        REFERENCES Clientes (idCliente) ON DELETE CASCADE
);

-- Pruebas (deben dar un resultado fallido) --
/*
-- RN-02 · contraseña de 8 caracteres -> CONSTRAINT `CK_Usuarios_RN02_contrasena` failed
INSERT INTO Usuarios (email, contrasena, nombre) VALUES ('corta@correo.es', 'Corta123', 'Contraseña corta');
-- RN-04 · segundo entrenamiento del mismo cliente el mismo día -> Duplicate entry
CALL sp_crear_entrenamiento('qa.reglas@correo.es', 'Duplicado', '2026-11-10', 'Gimnasio Central', 'Sentadilla', 10, 50, '19:00', '19:10');
-- RN-07 · repeticiones = 0 -> CONSTRAINT `CK_Series_RN07` failed
CALL sp_registrar_serie('qa.reglas@correo.es', '2026-11-10', 'Remo con barra', 0, 50, '19:00', '19:10');
-- RN-09 · la serie termina antes de empezar -> CONSTRAINT `CK_Series_RN09` failed
CALL sp_registrar_serie('qa.reglas@correo.es', '2026-11-10', 'Remo con barra', 10, 50, '19:10', '19:00');
*/
