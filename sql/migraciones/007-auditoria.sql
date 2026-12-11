-- 007-auditoria.sql — Bitácora de cambios y disparador AFTER de auditoría
--
-- Prácticas 9, 10, 11 y 12 · Ejercicio 4.2. El menú del salón lo edita el
-- administrador desde la aplicación; un cambio de precio afecta lo que se cobra
-- y, si alguien lo cambia por error o por mala fe, hoy no queda rastro. La
-- bitácora responde quién cambió qué y cuándo.
--
--     bitacora (id_bitacora, fecha_hora, usuario_bd, usuario_app, tabla,
--               operacion, clave, antes, despues)
--
-- · usuario_bd   : el usuario con el que entró a la base (session_user).
-- · usuario_app  : el usuario de la aplicación, si la sesión lo declaró con
--                  SET app.usuario = 'nombre' (o set_config('app.usuario', ...)).
--                  La aplicación usa un solo usuario de base de datos, así que
--                  sin este ajuste todos los cambios dirían "app_comandas".
-- · clave        : la clave primaria de la fila, en jsonb.
-- · antes/despues: en un UPDATE, solo las columnas que cambiaron; en un INSERT
--                  solo "despues" y en un DELETE solo "antes", con la fila completa.
--
-- auditar() sirve para cualquier tabla: la clave se le pasa como argumento del
-- disparador. Aquí se instala en producto. Es SECURITY DEFINER para que nadie
-- escriba en la bitácora más que el propio disparador (la aplicación no recibe
-- INSERT sobre ella); por eso registra session_user, porque dentro de una
-- función SECURITY DEFINER current_user sería el dueño de la función.
--
-- Un UPDATE que no cambia ningún valor no deja rastro. Todo o nada.

BEGIN;

CREATE TABLE bitacora (
    id_bitacora  BIGINT       GENERATED ALWAYS AS IDENTITY,
    fecha_hora   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    usuario_bd   TEXT         NOT NULL DEFAULT session_user,
    usuario_app  TEXT         NULL,
    tabla        TEXT         NOT NULL,
    operacion    TEXT         NOT NULL,
    clave        JSONB        NOT NULL,
    antes        JSONB        NULL,
    despues      JSONB        NULL,
    CONSTRAINT pk_bitacora PRIMARY KEY (id_bitacora),
    CONSTRAINT ck_bitacora_operacion CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE'))
);

CREATE INDEX ix_bitacora_tabla_fecha ON bitacora (tabla, fecha_hora);

COMMENT ON TABLE  bitacora             IS 'Quién cambió qué y cuándo. La llena el disparador auditar(); nadie escribe en ella a mano.';
COMMENT ON COLUMN bitacora.usuario_bd  IS 'Usuario de la conexión a la base (session_user).';
COMMENT ON COLUMN bitacora.usuario_app IS 'Usuario de la aplicación, tomado de SET app.usuario; NULL si la sesión no lo declaró.';
COMMENT ON COLUMN bitacora.clave       IS 'Clave primaria de la fila afectada.';
COMMENT ON COLUMN bitacora.antes       IS 'Valores anteriores (solo las columnas que cambiaron en un UPDATE; la fila completa en un DELETE).';
COMMENT ON COLUMN bitacora.despues     IS 'Valores nuevos (solo las columnas que cambiaron en un UPDATE; la fila completa en un INSERT).';

-- Argumentos del disparador: los nombres de las columnas de la clave primaria.
CREATE FUNCTION auditar() RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_antes    JSONB;
    v_despues  JSONB;
    v_clave    JSONB;
    v_fila     JSONB := to_jsonb(COALESCE(NEW, OLD));
BEGIN
    IF TG_OP = 'UPDATE' THEN
        SELECT jsonb_object_agg(o.key, o.value), jsonb_object_agg(o.key, n.value)
          INTO v_antes, v_despues
          FROM jsonb_each(to_jsonb(OLD)) o
          JOIN jsonb_each(to_jsonb(NEW)) n USING (key)
         WHERE o.value IS DISTINCT FROM n.value;
        IF v_antes IS NULL THEN
            RETURN NULL;  -- no cambió ningún valor: nada que auditar
        END IF;
    ELSIF TG_OP = 'INSERT' THEN
        v_despues := to_jsonb(NEW);
    ELSE
        v_antes := to_jsonb(OLD);
    END IF;

    SELECT jsonb_object_agg(k, v_fila -> k) INTO v_clave FROM unnest(TG_ARGV) AS k;

    INSERT INTO bitacora (usuario_app, tabla, operacion, clave, antes, despues)
    VALUES (NULLIF(current_setting('app.usuario', true), ''), TG_TABLE_NAME, TG_OP, v_clave, v_antes, v_despues);
    RETURN NULL;  -- AFTER: el valor de retorno se ignora
END;
$$;

REVOKE ALL ON FUNCTION auditar() FROM PUBLIC;

CREATE TRIGGER tg_producto_auditoria
    AFTER INSERT OR UPDATE OR DELETE ON producto
    FOR EACH ROW EXECUTE FUNCTION auditar('id_producto');

-- Permisos (099 ya corrió en una base poblada, o corrió antes en una nueva).
-- Todos leen la bitácora; nadie la escribe directamente.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_admin') THEN
        GRANT SELECT ON bitacora TO comandas_admin;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_consulta') THEN
        GRANT SELECT ON bitacora TO comandas_consulta;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_app') THEN
        GRANT SELECT ON bitacora TO comandas_app;
    END IF;
END;
$$;

COMMIT;
