-- 01_esquema_basico.sql
-- Esquema base para VetSalud (PostgreSQL)

BEGIN;

-- Tabla Dueños (Propietarios)
CREATE TABLE propietario (
    propietario_id SERIAL PRIMARY KEY,
    cedula VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    direccion TEXT
);

-- Teléfonos multivaluados -> tabla separada
CREATE TABLE telefono_propietario (
    telefono_id SERIAL PRIMARY KEY,
    propietario_id INTEGER NOT NULL REFERENCES propietario(propietario_id) ON DELETE CASCADE,
    telefono VARCHAR(50) NOT NULL,
    tipo VARCHAR(50) -- (opcional: movil, casa, trabajo)
);

-- Mascotas (pertenecen a un único dueño)
CREATE TABLE mascota (
    mascota_id SERIAL PRIMARY KEY,
    propietario_id INTEGER NOT NULL REFERENCES propietario(propietario_id) ON DELETE CASCADE,
    nombre VARCHAR(150) NOT NULL,
    especie VARCHAR(100) NOT NULL,
    raza VARCHAR(100),
    fecha_nacimiento DATE
);

-- Veterinarios
CREATE TABLE veterinario (
    veterinario_id SERIAL PRIMARY KEY,
    cedula VARCHAR(20) UNIQUE NOT NULL,
    nombre VARCHAR(200) NOT NULL,
    especialidad VARCHAR(150)
);

-- Citas
CREATE TABLE cita (
    cita_id SERIAL PRIMARY KEY,
    mascota_id INTEGER NOT NULL REFERENCES mascota(mascota_id) ON DELETE CASCADE,
    veterinario_id INTEGER NOT NULL REFERENCES veterinario(veterinario_id),
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    motivo TEXT,
    diagnostico TEXT,
    CONSTRAINT cita_unica_mascota_fecha_hora UNIQUE (mascota_id, fecha, hora)
);

-- Medicamentos (catálogo)
CREATE TABLE medicamento (
    medicamento_id SERIAL PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT
);

-- Recetas (N:M entre cita y medicamento) -> cada receta es una fila con dosis
CREATE TABLE receta (
    receta_id SERIAL PRIMARY KEY,
    cita_id INTEGER NOT NULL REFERENCES cita(cita_id) ON DELETE CASCADE,
    medicamento_id INTEGER NOT NULL REFERENCES medicamento(medicamento_id),
    dosis VARCHAR(100),
    instrucciones TEXT
);

-- Catálogo de vacunas (opcional, para normalizar historial)
CREATE TABLE vacuna (
    vacuna_id SERIAL PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    descripcion TEXT
);

-- Historial de vacunación -> entidad débil vinculada a mascota
CREATE TABLE historial_vacunacion (
    historial_id SERIAL PRIMARY KEY,
    mascota_id INTEGER NOT NULL REFERENCES mascota(mascota_id) ON DELETE CASCADE,
    vacuna_id INTEGER NOT NULL REFERENCES vacuna(vacuna_id),
    fecha_vacunacion DATE NOT NULL,
    lote VARCHAR(100),
    observaciones TEXT,
    CONSTRAINT unica_vacuna_fecha UNIQUE (mascota_id, vacuna_id, fecha_vacunacion)
);

COMMIT;
