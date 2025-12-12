-- 02_esquema_avanzado.sql
-- Extensiones para módulo de cirugías

BEGIN;

-- Quirófanos
CREATE TABLE quirofano (
    quirofano_id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    ubicacion TEXT,
    descripcion TEXT
);

-- Programación de cirugías
-- Guardamos fecha y horarios como TIMESTAMP for precise overlap checks
CREATE TABLE programacion_cirugia (
    cirugia_id SERIAL PRIMARY KEY,
    mascota_id INTEGER NOT NULL REFERENCES mascota(mascota_id) ON DELETE CASCADE,
    veterinario_id INTEGER NOT NULL REFERENCES veterinario(veterinario_id),
    quirofano_id INTEGER NOT NULL REFERENCES quirofano(quirofano_id),
    inicio TIMESTAMP NOT NULL,
    fin TIMESTAMP NOT NULL,
    motivo TEXT,
    estado VARCHAR(50) DEFAULT 'PROGRAMADA',
    CHECK (fin > inicio)
);

-- Índice para acelerar búsquedas por quirófano y rango
CREATE INDEX idx_cirugia_quirofano_inicios ON programacion_cirugia (quirofano_id, inicio);
CREATE INDEX idx_cirugia_quirofano_fines ON programacion_cirugia (quirofano_id, fin);

COMMIT;
