-- 008-procedimientos.sql — Procedimientos almacenados de la caja y del evento
--
-- Prácticas 9, 10, 11 y 12 · Ejercicio 4.3. Dos operaciones reales del salón
-- que tocan varias tablas y deben hacerse completas o no hacerse:
--
--   registrar_pago(evento, secuencial, monto, forma, cajero, [mesero, propina])
--       Valida la cuenta, el cajero, el monto y el saldo; inserta el pago y, si
--       la cuenta queda sin saldo y sin comandas pendientes, la cierra.
--       Toca pago y cuenta.
--
--   cerrar_evento(evento)
--       Cierra las cuentas abiertas que ya están liquidadas (la del anfitrión
--       al final, porque su saldo incluye lo que cubre del resto) y finaliza el
--       evento. Si alguna cuenta debe dinero o tiene comandas sin terminar, no
--       cambia nada y dice cuáles. Toca cuenta y evento.
--
-- Atomicidad: cada CALL es una sola sentencia, así que si algo falla el gestor
-- deshace todo lo que alcanzó a hacer el procedimiento. Los mensajes salen con
-- RAISE EXCEPTION. Los disparadores de la base (tg_pago_saldo, tg_cuenta_cierre)
-- siguen siendo la última defensa: los procedimientos solo validan antes para
-- dar un mensaje que diga qué hacer.
--
-- Se crean con los permisos de quien las llama (SECURITY INVOKER). La
-- migración 100-permisos-procedimientos.sql las vuelve SECURITY DEFINER.
-- El lenguaje es PL/pgSQL; en otro gestor habría que reescribirlas.

BEGIN;

CREATE PROCEDURE registrar_pago(
    p_evento           INTEGER,
    p_secuencial       SMALLINT,
    p_monto            NUMERIC,
    p_forma_pago       VARCHAR,
    p_cajero           INTEGER,
    p_mesero_propina   INTEGER  DEFAULT NULL,
    p_monto_propina    NUMERIC  DEFAULT NULL
)
LANGUAGE plpgsql AS $$
DECLARE
    v_estado    VARCHAR(8);
    v_saldo     NUMERIC(10,2);
    v_consumo   NUMERIC(10,2);
    v_pendiente BIGINT;
BEGIN
    IF p_monto IS NULL OR p_monto <= 0 THEN
        RAISE EXCEPTION 'el monto del pago debe ser mayor que cero (llegó %)', p_monto;
    END IF;
    IF p_forma_pago IS NULL OR p_forma_pago NOT IN ('efectivo', 'tarjeta', 'transferencia') THEN
        RAISE EXCEPTION 'la forma de pago "%" no existe; use efectivo, tarjeta o transferencia', p_forma_pago;
    END IF;
    IF (p_mesero_propina IS NULL) <> (p_monto_propina IS NULL) THEN
        RAISE EXCEPTION 'la propina va completa: indique el mesero y el monto, o ninguno de los dos';
    END IF;
    IF p_monto_propina IS NOT NULL AND (p_monto_propina < 0 OR p_monto_propina > p_monto) THEN
        RAISE EXCEPTION 'la propina (%) debe estar entre 0 y el monto del pago (%)', p_monto_propina, p_monto;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM cajero_admin WHERE id_usuario = p_cajero) THEN
        RAISE EXCEPTION 'el usuario % no es cajero ni administrador', p_cajero;
    END IF;
    IF p_mesero_propina IS NOT NULL AND NOT EXISTS (SELECT 1 FROM mesero WHERE id_usuario = p_mesero_propina) THEN
        RAISE EXCEPTION 'el usuario % no es mesero y no puede recibir propina', p_mesero_propina;
    END IF;

    -- Se bloquea la cuenta: dos cajeros a la vez no pueden pagar el mismo saldo.
    SELECT estado INTO v_estado FROM cuenta
     WHERE numero_evento = p_evento AND secuencial = p_secuencial
       FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'la cuenta % del evento % no existe', p_secuencial, p_evento;
    END IF;
    IF v_estado <> 'abierta' THEN
        RAISE EXCEPTION 'la cuenta % del evento % está cerrada y no recibe pagos', p_secuencial, p_evento;
    END IF;

    SELECT saldo INTO v_saldo FROM v_cuenta
     WHERE numero_evento = p_evento AND secuencial = p_secuencial;
    v_consumo := p_monto - COALESCE(p_monto_propina, 0);
    IF v_consumo > v_saldo THEN
        RAISE EXCEPTION 'el pago de consumo (%) excede el saldo de la cuenta (%)', v_consumo, v_saldo
            USING HINT = 'Cobre como máximo el saldo; lo que sobre solo puede ser propina.';
    END IF;

    INSERT INTO pago (monto, forma_pago, numero_evento, secuencial, id_cajero, id_mesero_propina, monto_propina)
    VALUES (p_monto, p_forma_pago, p_evento, p_secuencial, p_cajero, p_mesero_propina, p_monto_propina);

    IF v_saldo - v_consumo = 0 THEN
        SELECT count(*) INTO v_pendiente FROM comanda
         WHERE numero_evento = p_evento AND secuencial = p_secuencial
           AND estado NOT IN ('entregada', 'cancelada');
        IF v_pendiente = 0 THEN
            UPDATE cuenta SET estado = 'cerrada'
             WHERE numero_evento = p_evento AND secuencial = p_secuencial;
            RAISE NOTICE 'pago registrado; la cuenta % del evento % quedó sin saldo y se cerró', p_secuencial, p_evento;
        ELSE
            RAISE NOTICE 'pago registrado; la cuenta quedó sin saldo pero sigue abierta: tiene % comandas sin terminar', v_pendiente;
        END IF;
    ELSE
        RAISE NOTICE 'pago registrado; saldo pendiente de la cuenta: %', v_saldo - v_consumo;
    END IF;
END;
$$;

COMMENT ON PROCEDURE registrar_pago(INTEGER, SMALLINT, NUMERIC, VARCHAR, INTEGER, INTEGER, NUMERIC) IS
    'Registra un pago validando cuenta abierta, cajero, monto y saldo; cierra la cuenta si queda sin saldo ni comandas pendientes.';

CREATE PROCEDURE cerrar_evento(p_evento INTEGER)
LANGUAGE plpgsql AS $$
DECLARE
    v_estado     VARCHAR(12);
    v_anfitrion  SMALLINT;
    v_cuenta     RECORD;
    v_problemas  TEXT[] := ARRAY[]::TEXT[];
    v_cerradas   INTEGER := 0;
BEGIN
    SELECT estado, secuencial_anfitrion INTO v_estado, v_anfitrion
      FROM evento WHERE numero_evento = p_evento FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'el evento % no existe', p_evento;
    END IF;
    IF v_estado <> 'en_curso' THEN
        RAISE EXCEPTION 'el evento % está "%": solo se puede cerrar un evento en curso', p_evento, v_estado;
    END IF;

    FOR v_cuenta IN
        SELECT c.secuencial, c.folio, v.saldo
          FROM cuenta c
          JOIN v_cuenta v ON v.numero_evento = c.numero_evento AND v.secuencial = c.secuencial
         WHERE c.numero_evento = p_evento AND c.estado = 'abierta'
         ORDER BY (c.secuencial = v_anfitrion), c.secuencial   -- la del anfitrión al final
           FOR UPDATE OF c
    LOOP
        IF v_cuenta.saldo <> 0 THEN
            v_problemas := v_problemas || format('%s debe %s', v_cuenta.folio, v_cuenta.saldo);
        ELSIF EXISTS (SELECT 1 FROM comanda
                       WHERE numero_evento = p_evento AND secuencial = v_cuenta.secuencial
                         AND estado NOT IN ('entregada', 'cancelada')) THEN
            v_problemas := v_problemas || format('%s tiene comandas sin terminar', v_cuenta.folio);
        ELSE
            UPDATE cuenta SET estado = 'cerrada'
             WHERE numero_evento = p_evento AND secuencial = v_cuenta.secuencial;
            v_cerradas := v_cerradas + 1;
        END IF;
    END LOOP;

    IF cardinality(v_problemas) > 0 THEN
        RAISE EXCEPTION 'no se puede cerrar el evento %: % cuentas con problemas (%)', p_evento, cardinality(v_problemas),
                        array_to_string(v_problemas[1:5], '; ') || CASE WHEN cardinality(v_problemas) > 5 THEN '; ...' ELSE '' END
            USING HINT = 'Cobre o cancele lo pendiente y vuelva a intentarlo; no se cerró ninguna cuenta.';
    END IF;

    UPDATE evento SET estado = 'finalizado' WHERE numero_evento = p_evento;
    RAISE NOTICE 'evento % finalizado; se cerraron % cuentas', p_evento, v_cerradas;
END;
$$;

COMMENT ON PROCEDURE cerrar_evento(INTEGER) IS
    'Cierra las cuentas liquidadas de un evento en curso y lo finaliza; si algo debe dinero o está pendiente, no cambia nada.';

COMMIT;
