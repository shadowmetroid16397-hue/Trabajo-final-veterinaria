-- 04_datos_prueba.sql
BEGIN;

-- Propietarios y teléfonos
INSERT INTO propietario (cedula, nombre, direccion) VALUES ('100200300', 'Juan Perez', 'Cll 123 #45-67') RETURNING propietario_id;
INSERT INTO propietario (cedula, nombre, direccion) VALUES ('200300400', 'Laura Gomez', 'Cll 9 #10-11');

INSERT INTO telefono_propietario (propietario_id, telefono, tipo) VALUES (1, '3001112222', 'movil');
INSERT INTO telefono_propietario (propietario_id, telefono, tipo) VALUES (1, '6012345678', 'casa');

-- Mascotas
INSERT INTO mascota (propietario_id, nombre, especie, raza, fecha_nacimiento)
VALUES (1, 'Toby', 'Perro', 'Labrador', '2018-05-10');

INSERT INTO mascota (propietario_id, nombre, especie, raza, fecha_nacimiento)
VALUES (2, 'Mishi', 'Gato', 'Siames', '2020-11-02');

-- Veterinarios
INSERT INTO veterinario (cedula, nombre, especialidad)
VALUES ('VET100', 'Dr. Carlos Ruiz', 'Cirugía');

INSERT INTO veterinario (cedula, nombre, especialidad)
VALUES ('VET200', 'Dra. Ana Morales', 'General');

-- Medicamentos y vacunas
INSERT INTO medicamento (nombre, descripcion) VALUES ('Antibiótico X', 'Antibiótico oral');
INSERT INTO vacuna (nombre, descripcion) VALUES ('Rabia', 'Vacuna contra la rabia');

-- Cita de ejemplo
INSERT INTO cita (mascota_id, veterinario_id, fecha, hora, motivo, diagnostico)
VALUES (1, 2, '2025-06-15', '10:00', 'Chequeo anual', 'Sin hallazgos');

-- Quirófanos
INSERT INTO quirofano (nombre, ubicacion) VALUES ('Quirófano A', 'Planta Baja');
INSERT INTO quirofano (nombre, ubicacion) VALUES ('Quirófano B', 'Planta 1');

COMMIT;

-- Prueba del procedimiento: caso exitoso
-- Llamada (usa timestamps)
SELECT sp_agendar_cirugia(1, 1, 1, '2025-12-20 08:00:00', '2025-12-20 09:30:00', 'Esterilización');

-- Intento conflictivo: debería fallar por solapamiento
-- Primero insertamos una cirugía que genera conflicto
SELECT sp_agendar_cirugia(2, 1, 1, '2025-12-20 09:00:00', '2025-12-20 10:00:00', 'Cirugía conflictiva');

-- La segunda llamada lanzará excepción debido a solapamiento con la primera (09:00-09:30)
