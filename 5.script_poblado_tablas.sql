USE gymrank;

-- RG-1 · Usuarios

CALL sp_registrar_administrador('laura.gomez@gymrank.es', 'AdminGym2026', 'Laura Gómez');
CALL sp_registrar_cliente('ana.perez@correo.es',       'ClaveAna2026',    'Ana Pérez',          '1999-04-12');
CALL sp_registrar_cliente('luis.garcia@correo.es',     'ClaveLuis2026',   'Luis García',        '1995-09-30');
CALL sp_registrar_cliente('lucia.fernandez@correo.es', 'ClaveLucia2026',  'Lucía Fernández',    '1992-12-01');
CALL sp_registrar_cliente('marta.lopez@correo.es',     'ClaveMarta2026',  'Marta López',        '2001-02-18');
CALL sp_registrar_cliente('carlos.ruiz@correo.es',     'ClaveCarlos2026', 'Carlos Ruiz',        '2005-03-09');
CALL sp_registrar_cliente('javier.moreno@correo.es',   'ClaveJavier2026', 'Javier Moreno',      '2010-10-10');
CALL sp_registrar_cliente('elena.diaz@correo.es',      'ClaveElena2026',  'Elena Díaz',         '2010-03-15');
CALL sp_registrar_cliente('hugo.sanchez@correo.es',    'ClaveHugo2026',   'Hugo Sánchez',       '1985-03-03');
CALL sp_registrar_cliente('pablo.navarro@correo.es',   'ClavePablo2026',  'Pablo Navarro',      '1969-01-15');
CALL sp_registrar_cliente('qa.reglas@correo.es',       'ClaveQA2026x',    'Cliente de Pruebas', '1990-06-15');

-- RG-3 · Catálogo de ejercicios

INSERT INTO Ejercicios (nombre, grupoMuscular) VALUES
    ('Press banca', 'PECHO'), ('Press inclinado con mancuernas', 'PECHO'),
    ('Aperturas con mancuernas', 'PECHO'), ('Fondos en paralelas', 'PECHO'),
    ('Curl de bíceps con barra', 'BRAZO'), ('Curl martillo', 'BRAZO'),
    ('Press francés', 'BRAZO'), ('Extensión de tríceps en polea', 'BRAZO'),
    ('Sentadilla', 'PIERNA'), ('Prensa de piernas', 'PIERNA'),
    ('Peso muerto rumano', 'PIERNA'), ('Elevación de gemelos', 'PIERNA'),
    ('Dominadas', 'ESPALDA'), ('Remo con barra', 'ESPALDA'),
    ('Jalón al pecho', 'ESPALDA'), ('Peso muerto', 'ESPALDA');

-- RG-2 y RG-4 · Entrenamientos y series

CALL sp_crear_entrenamiento('luis.garcia@correo.es', 'Pierna A', '2026-11-02', 'Gimnasio Triana', 'Prensa de piernas', 25, 320, '18:00', '18:08');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-02', 'Elevación de gemelos', 25, 240, '18:10', '18:18');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-02', 'Sentadilla',           12, 170, '18:20', '18:28');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-02', 'Peso muerto rumano',   12, 150, '18:30', '18:38');
CALL sp_crear_entrenamiento('luis.garcia@correo.es', 'Espalda A', '2026-11-04', 'Gimnasio Triana', 'Peso muerto', 12, 200, '18:00', '18:08');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-04', 'Remo con barra', 12, 100, '18:10', '18:18');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-04', 'Jalón al pecho', 15,  90, '18:20', '18:28');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-04', 'Dominadas',      12,  40, '18:30', '18:38');
CALL sp_crear_entrenamiento('luis.garcia@correo.es', 'Empuje y brazo', '2026-11-06', 'Gimnasio Triana', 'Press banca', 10, 100, '18:00', '18:08');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-06', 'Press inclinado con mancuernas', 10,  36, '18:10', '18:18');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-06', 'Aperturas con mancuernas',       12,  20, '18:20', '18:28');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-06', 'Curl de bíceps con barra',       10,  45, '18:30', '18:38');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-06', 'Curl martillo',                  12,  22, '18:40', '18:48');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-06', 'Extensión de tríceps en polea',  12,  35, '18:50', '18:58');
CALL sp_crear_entrenamiento('luis.garcia@correo.es', 'Pierna B', '2026-11-09', 'Gimnasio Triana', 'Prensa de piernas', 25, 320, '18:00', '18:08');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-09', 'Elevación de gemelos', 25, 240, '18:10', '18:18');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-09', 'Sentadilla',           12, 170, '18:20', '18:28');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-09', 'Peso muerto rumano',   12, 150, '18:30', '18:38');
CALL sp_crear_entrenamiento('luis.garcia@correo.es', 'Espalda B', '2026-11-11', 'Gimnasio Triana', 'Peso muerto', 12, 200, '18:00', '18:08');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-11', 'Remo con barra', 12, 100, '18:10', '18:18');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-11', 'Jalón al pecho', 15,  90, '18:20', '18:28');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-11', 'Dominadas',      12,  40, '18:30', '18:38');
CALL sp_crear_entrenamiento('luis.garcia@correo.es', 'Pierna C', '2026-11-16', 'Gimnasio Triana', 'Prensa de piernas', 25, 320, '18:00', '18:08');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-16', 'Elevación de gemelos', 25, 240, '18:10', '18:18');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-16', 'Sentadilla',           12, 170, '18:20', '18:28');
CALL sp_registrar_serie('luis.garcia@correo.es', '2026-11-16', 'Peso muerto rumano',   12, 150, '18:30', '18:38');

CALL sp_crear_entrenamiento('ana.perez@correo.es', 'Empuje A', '2026-09-28', 'Gimnasio Triana', 'Press banca', 10, 60, '18:00', '18:08');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-09-28', 'Aperturas con mancuernas',       12, 14, '18:10', '18:18');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-09-28', 'Press inclinado con mancuernas', 10, 24, '18:20', '18:28');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-09-28', 'Extensión de tríceps en polea',  12, 25, '18:30', '18:38');
CALL sp_crear_entrenamiento('ana.perez@correo.es', 'Tracción A', '2026-10-01', 'Gimnasio Triana', 'Remo con barra', 10, 60, '18:00', '18:08');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-01', 'Jalón al pecho', 10, 50, '18:10', '18:18');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-01', 'Dominadas',       8, 30, '18:20', '18:28');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-01', 'Curl martillo',  12, 14, '18:30', '18:38');
CALL sp_crear_entrenamiento('ana.perez@correo.es', 'Pierna A', '2026-10-03', 'Gimnasio Triana', 'Prensa de piernas', 25, 200, '18:00', '18:08');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-03', 'Elevación de gemelos', 25, 120, '18:10', '18:18');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-03', 'Sentadilla',           12,  90, '18:20', '18:28');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-03', 'Peso muerto rumano',   12,  80, '18:30', '18:38');
CALL sp_crear_entrenamiento('ana.perez@correo.es', 'Pierna B', '2026-10-20', 'Gimnasio Triana', 'Prensa de piernas', 25, 200, '18:00', '18:08');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-20', 'Elevación de gemelos', 25, 120, '18:10', '18:18');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-20', 'Sentadilla',           12,  90, '18:20', '18:28');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-10-20', 'Peso muerto rumano',   12,  80, '18:30', '18:38');
CALL sp_crear_entrenamiento('ana.perez@correo.es', 'Pierna C', '2026-11-05', 'Gimnasio Triana', 'Prensa de piernas', 25, 200, '18:00', '18:08');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-11-05', 'Elevación de gemelos', 25, 120, '18:10', '18:18');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-11-05', 'Sentadilla',           12,  90, '18:20', '18:28');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-11-05', 'Peso muerto rumano',   12,  80, '18:30', '18:38');
CALL sp_crear_entrenamiento('ana.perez@correo.es', 'Empuje B', '2026-11-10', 'Gimnasio Triana', 'Press banca', 10, 65, '18:00', '18:08');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-11-10', 'Aperturas con mancuernas',       12, 15,   '18:10', '18:18');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-11-10', 'Press inclinado con mancuernas', 10, 26,   '18:20', '18:28');
CALL sp_registrar_serie('ana.perez@correo.es', '2026-11-10', 'Extensión de tríceps en polea',  12, 27.5, '18:30', '18:38');

CALL sp_crear_entrenamiento('lucia.fernandez@correo.es', 'Cuerpo completo A', '2026-10-06', 'Gimnasio Triana', 'Sentadilla', 10, 70, '19:00', '19:08');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-10-06', 'Press banca',              10, 45, '19:10', '19:18');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-10-06', 'Remo con barra',           10, 45, '19:20', '19:28');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-10-06', 'Curl de bíceps con barra', 10, 20, '19:30', '19:38');
CALL sp_crear_entrenamiento('lucia.fernandez@correo.es', 'Pierna A', '2026-10-15', 'Gimnasio Triana', 'Prensa de piernas', 20, 150, '19:00', '19:08');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-10-15', 'Elevación de gemelos', 20, 100, '19:10', '19:18');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-10-15', 'Peso muerto rumano',   10,  60, '19:20', '19:28');
CALL sp_crear_entrenamiento('lucia.fernandez@correo.es', 'Cuerpo completo B', '2026-11-03', 'Gimnasio Triana', 'Sentadilla', 10, 75, '19:00', '19:08');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-11-03', 'Press banca',    10, 47.5, '19:10', '19:18');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-11-03', 'Remo con barra', 10, 47.5, '19:20', '19:28');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-11-03', 'Curl martillo',  12, 12,   '19:30', '19:38');
CALL sp_crear_entrenamiento('lucia.fernandez@correo.es', 'Pierna B', '2026-11-20', 'Gimnasio Triana', 'Prensa de piernas', 20, 160, '19:00', '19:08');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-11-20', 'Elevación de gemelos', 20, 110, '19:10', '19:18');
CALL sp_registrar_serie('lucia.fernandez@correo.es', '2026-11-20', 'Peso muerto rumano',   10,  65, '19:20', '19:28');

CALL sp_crear_entrenamiento('marta.lopez@correo.es', 'Torso A', '2026-09-21', 'Gimnasio Nervión', 'Press banca', 10, 40, '17:00', '17:08');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-09-21', 'Remo con barra',           10, 40, '17:10', '17:18');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-09-21', 'Jalón al pecho',           12, 35, '17:20', '17:28');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-09-21', 'Curl de bíceps con barra', 12, 15, '17:30', '17:38');
CALL sp_crear_entrenamiento('marta.lopez@correo.es', 'Pierna A', '2026-09-24', 'Gimnasio Nervión', 'Sentadilla', 10, 60, '17:00', '17:08');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-09-24', 'Prensa de piernas',    15, 120, '17:10', '17:18');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-09-24', 'Elevación de gemelos', 15,  60, '17:20', '17:28');
CALL sp_crear_entrenamiento('marta.lopez@correo.es', 'Torso B', '2026-10-01', 'Gimnasio Nervión', 'Press banca', 10, 42.5, '17:00', '17:08');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-10-01', 'Remo con barra', 10, 42.5, '17:10', '17:18');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-10-01', 'Jalón al pecho', 12, 37.5, '17:20', '17:28');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-10-01', 'Curl martillo',  12, 10,   '17:30', '17:38');
CALL sp_crear_entrenamiento('marta.lopez@correo.es', 'Pierna B', '2026-10-08', 'Gimnasio Nervión', 'Sentadilla', 10, 62.5, '17:00', '17:08');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-10-08', 'Prensa de piernas',    15, 125,   '17:10', '17:18');
CALL sp_registrar_serie('marta.lopez@correo.es', '2026-10-08', 'Elevación de gemelos', 15,  62.5, '17:20', '17:28');

CALL sp_crear_entrenamiento('carlos.ruiz@correo.es', 'Empuje', '2026-10-10', 'Gimnasio Nervión', 'Press banca', 8, 70, '20:00', '20:08');
CALL sp_registrar_serie('carlos.ruiz@correo.es', '2026-10-10', 'Press inclinado con mancuernas', 10, 28, '20:10', '20:18');
CALL sp_registrar_serie('carlos.ruiz@correo.es', '2026-10-10', 'Extensión de tríceps en polea',  12, 30, '20:20', '20:28');
CALL sp_crear_entrenamiento('carlos.ruiz@correo.es', 'Pierna', '2026-11-14', 'Gimnasio Nervión', 'Sentadilla', 8, 100, '20:00', '20:08');
CALL sp_registrar_serie('carlos.ruiz@correo.es', '2026-11-14', 'Prensa de piernas', 12, 180, '20:10', '20:18');
CALL sp_crear_entrenamiento('carlos.ruiz@correo.es', 'Tracción', '2026-11-25', 'Gimnasio Nervión', 'Peso muerto', 6, 140, '20:00', '20:08');
CALL sp_registrar_serie('carlos.ruiz@correo.es', '2026-11-25', 'Remo con barra', 10,  70, '20:10', '20:18');
CALL sp_registrar_serie('carlos.ruiz@correo.es', '2026-11-25', 'Dominadas',       8,  20, '20:20', '20:28');

CALL sp_crear_entrenamiento('javier.moreno@correo.es', 'Iniciación A', '2026-11-15', 'Gimnasio Los Remedios', 'Press banca', 12, 30, '16:00', '16:08');
CALL sp_registrar_serie('javier.moreno@correo.es', '2026-11-15', 'Sentadilla',     12, 40, '16:10', '16:18');
CALL sp_registrar_serie('javier.moreno@correo.es', '2026-11-15', 'Jalón al pecho', 12, 30, '16:20', '16:28');
CALL sp_crear_entrenamiento('javier.moreno@correo.es', 'Iniciación B', '2026-11-18', 'Gimnasio Los Remedios', 'Curl de bíceps con barra', 12, 12, '16:00', '16:08');
CALL sp_registrar_serie('javier.moreno@correo.es', '2026-11-18', 'Remo con barra',           12, 25, '16:10', '16:18');
CALL sp_registrar_serie('javier.moreno@correo.es', '2026-11-18', 'Prensa de piernas',        15, 60, '16:20', '16:28');

CALL sp_crear_entrenamiento('pablo.navarro@correo.es', 'Mantenimiento A', '2026-09-10', 'Gimnasio Nervión', 'Press banca', 10, 50, '10:00', '10:08');
CALL sp_registrar_serie('pablo.navarro@correo.es', '2026-09-10', 'Sentadilla',     10, 60, '10:10', '10:18');
CALL sp_registrar_serie('pablo.navarro@correo.es', '2026-09-10', 'Remo con barra', 10, 50, '10:20', '10:28');
CALL sp_crear_entrenamiento('pablo.navarro@correo.es', 'Mantenimiento B', '2026-09-14', 'Gimnasio Nervión', 'Jalón al pecho', 12, 45, '10:00', '10:08');
CALL sp_registrar_serie('pablo.navarro@correo.es', '2026-09-14', 'Prensa de piernas', 15, 100, '10:10', '10:18');
CALL sp_registrar_serie('pablo.navarro@correo.es', '2026-09-14', 'Curl martillo',     12,  12, '10:20', '10:28');

CALL sp_crear_entrenamiento('qa.reglas@correo.es', 'Pruebas 1', '2026-11-10', 'Gimnasio Central', 'Press banca', 10, 100, '18:00', '18:10');
CALL sp_crear_entrenamiento('qa.reglas@correo.es', 'Pruebas 2', '2026-11-12', 'Gimnasio Central', 'Jalón al pecho', 10, 50, '18:00', '18:10');
CALL sp_crear_entrenamiento('qa.reglas@correo.es', 'Pruebas 3', '2026-11-20', 'Gimnasio Central', 'Remo con barra', 10, 60, '18:00', '18:10');
CALL sp_crear_entrenamiento('qa.reglas@correo.es', 'Pruebas 4', '2026-11-30', 'Gimnasio Central', 'Remo con barra', 10, 60, '18:00', '18:10');

-- RG-5 · Clasificaciones y participantes

INSERT INTO Clasificaciones (nombre) VALUES
    ('Ranking General'), ('Amigos de Triana'), ('Gimnasio Nervión'), ('Retos de otoño');

INSERT INTO Participaciones (idClasificacion, idCliente)
SELECT fn_id_clasificacion('Ranking General'), idCliente FROM Clientes;

CALL sp_unir_cliente_clasificacion('ana.perez@correo.es',       'Amigos de Triana');
CALL sp_unir_cliente_clasificacion('luis.garcia@correo.es',     'Amigos de Triana');
CALL sp_unir_cliente_clasificacion('lucia.fernandez@correo.es', 'Amigos de Triana');
CALL sp_unir_cliente_clasificacion('marta.lopez@correo.es',     'Gimnasio Nervión');
CALL sp_unir_cliente_clasificacion('carlos.ruiz@correo.es',     'Gimnasio Nervión');
CALL sp_unir_cliente_clasificacion('pablo.navarro@correo.es',   'Gimnasio Nervión');
CALL sp_unir_cliente_clasificacion('javier.moreno@correo.es',   'Retos de otoño');

-- Comprobación: número de filas de cada tabla

/*SELECT 'Usuarios' AS tabla, COUNT(*) AS filas FROM Usuarios
UNION ALL SELECT 'Clientes', COUNT(*) FROM Clientes
UNION ALL SELECT 'Administradores', COUNT(*) FROM Administradores
UNION ALL SELECT 'Ejercicios', COUNT(*) FROM Ejercicios
UNION ALL SELECT 'Entrenamientos', COUNT(*) FROM Entrenamientos
UNION ALL SELECT 'SeriesEjercicio', COUNT(*) FROM SeriesEjercicio
UNION ALL SELECT 'Clasificaciones', COUNT(*) FROM Clasificaciones
UNION ALL SELECT 'Participaciones', COUNT(*) FROM Participaciones;*/

