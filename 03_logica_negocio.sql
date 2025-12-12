-- 03_logica_negocio.sql
-- Procedimiento almacenado sp_agendar_cirugia (PostgreSQL PL/pgSQL)
-- Garantiza ACID y evita overbooking en un quirófano usando bloqueo FOR UPDATE.

-- Si ya existe, lo eliminamos para redefinir:
DROP FUNCTION IF EXISTS sp_agendar_cirugia(
    IN p_mascota_id INTEGER,
    IN p_veterinario_id INTEGER,
    IN p_quirofano_id INTEGER,
    IN p_inicio TIMESTAMP,
    IN p_fin TIMESTAMP,
    IN p_motivo TEXT
);

CREATE OR REPLACE FUNCTION sp_agendar_cirugia(
    p_mascota_id INTEGER,
    p_veterinario_id INTEGER,
    p_quirofano_id INTEGER,
    p_inicio TIMESTAMP,
    p_fin TIMESTAMP,
    p_motivo TEXT
)
RETURNS INTEGER -- devuelve el id de la cirugía programada
LANGUAGE plpgsql
AS $$
DECLARE
    v_quirofano_row INTEGER;
    v_conflict_count INTEGER;
    v_new_id INTEGER;
BEGIN
    IF p_fin <= p_inicio THEN
        RAISE EXCEPTION 'La fecha/hora de fin debe ser mayor que la de inicio';
    END IF;

    -- Inicia implícitamente la transacción en la sesión que lo invoque.
    -- Bloqueamos la fila del quirófano para serializar intentos concurrentes
    SELECT quirofano_id INTO v_quirofano_row
    FROM quirofano
    WHERE quirofano_id = p_quirofano_id
    FOR UPDATE;  -- bloqueo exclusivo de la fila del quirófano

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Quirófano % no existe', p_quirofano_id;
    END IF;

    -- Verificamos si existe alguna cirugía que se solape:
    SELECT COUNT(*) INTO v_conflict_count
    FROM programacion_cirugia pc
    WHERE pc.quirofano_id = p_quirofano_id
        AND NOT (p_fin <= pc.inicio OR p_inicio >= pc.fin)
        AND pc.estado <> 'CANCELADA';

    IF v_conflict_count > 0 THEN
        RAISE EXCEPTION 'Conflicto: el quirófano % ya está ocupado en el rango solicitado', p_quirofano_id;
    END IF;

    -- Si no hay conflicto, insertamos la programación
    INSERT INTO programacion_cirugia (mascota_id, veterinario_id, quirofano_id, inicio, fin, motivo, estado)
    VALUES (p_mascota_id, p_veterinario_id, p_quirofano_id, p_inicio, p_fin, p_motivo, 'PROGRAMADA')
    RETURNING cirugia_id INTO v_new_id;

    -- Si llegamos aquí, la inserción fue exitosa y la transacción del llamador puede confirmarse.
    RETURN v_new_id;

EXCEPTION
    WHEN others THEN
        -- Lanzamos la excepción hacia afuera para que la transacción pueda manejarse (ROLLBACK) si se desea.
        RAISE;
END;
$$;
