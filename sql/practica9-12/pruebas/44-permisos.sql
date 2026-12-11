-- =====================================================================
--  44-permisos.sql — Pruebas del ejercicio 4.4 (permisos sobre procedimientos)
--  Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)
--
--  Corre contra la base del Sistema de Comandas con 100-permisos-procedimientos
--  aplicada. Necesita que quien la corre pueda hacer SET ROLE comandas_app (el
--  dueño de la base puede). Todo va dentro de una transacción que se revierte.
-- =====================================================================

\set ON_ERROR_STOP on
\pset pager off

BEGIN;

CREATE FUNCTION pg_temp.exigir(p_condicion BOOLEAN, p_mensaje TEXT) RETURNS TEXT LANGUAGE plpgsql AS $$
BEGIN
    IF p_condicion IS NOT TRUE THEN
        RAISE EXCEPTION 'FALLA: %', p_mensaje;
    END IF;
    RETURN 'ok  ' || p_mensaje;
END;
$$;
-- negado: ejecuta la sentencia como comandas_app y devuelve el mensaje con que el
-- gestor la negó por falta de permiso; si la acepta, lanza un error.
CREATE FUNCTION pg_temp.negado(p_sql TEXT) RETURNS TEXT LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        SET LOCAL ROLE comandas_app;
        EXECUTE p_sql;
    EXCEPTION WHEN insufficient_privilege THEN
        RETURN 'ok  negada: ' || SQLERRM;
    END;
    RAISE EXCEPTION 'FALLA: comandas_app pudo ejecutar: %', p_sql;
END;
$$;

-- rechazado_app: como comandas_app, una llamada que el procedimiento rechaza con su propio mensaje.
CREATE FUNCTION pg_temp.rechazado_app(p_sql TEXT) RETURNS TEXT LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        SET LOCAL ROLE comandas_app;
        EXECUTE p_sql;
    EXCEPTION WHEN raise_exception THEN
        RETURN 'ok  rechazada: ' || SQLERRM;
    END;
    RAISE EXCEPTION 'FALLA: el procedimiento aceptó: %', p_sql;
END;
$$;

SELECT id_usuario AS cajero FROM cajero_admin ORDER BY id_usuario LIMIT 1 \gset
SELECT secuencial AS sec, saldo AS saldo_cuenta FROM v_cuenta WHERE numero_evento = 231 AND estado = 'abierta' AND saldo > 10 ORDER BY secuencial LIMIT 1 \gset

\echo
\echo '=== Permisos de comandas_app según el catálogo'
SELECT has_table_privilege('comandas_app', 'pago', 'SELECT') AS select_pago,
       has_table_privilege('comandas_app', 'pago', 'INSERT') AS insert_pago,
       has_table_privilege('comandas_app', 'pago', 'UPDATE') AS update_pago,
       has_table_privilege('comandas_app', 'pago', 'DELETE') AS delete_pago,
       has_function_privilege('comandas_app', 'registrar_pago(integer, smallint, numeric, varchar, integer, integer, numeric)', 'EXECUTE') AS execute_registrar_pago;
SELECT p.proname AS procedimiento, p.prosecdef AS security_definer, p.proconfig AS ajustes
  FROM pg_proc p WHERE p.proname IN ('registrar_pago', 'cerrar_evento') ORDER BY 1;
SELECT pg_temp.exigir(NOT has_table_privilege('comandas_app', 'pago', 'INSERT')
                      AND has_function_privilege('comandas_app', 'registrar_pago(integer, smallint, numeric, varchar, integer, integer, numeric)', 'EXECUTE')
                      AND (SELECT prosecdef FROM pg_proc WHERE proname = 'registrar_pago'),
                      'comandas_app no inserta en pago, ejecuta registrar_pago y este es SECURITY DEFINER') AS resultado;

\echo
\echo '=== 1. Como comandas_app: escribir directo en pago falla'
SELECT count(*) AS pagos_antes FROM pago \gset
SELECT pg_temp.negado(format('INSERT INTO pago (monto, forma_pago, numero_evento, secuencial, id_cajero) VALUES (10, ''efectivo'', 231, %s, %s)', :sec, :cajero)) AS resultado;
SELECT pg_temp.negado('UPDATE pago SET monto = monto + 1') AS resultado;
SELECT pg_temp.negado('DELETE FROM pago') AS resultado;
SELECT pg_temp.exigir((SELECT count(*) FROM pago) = :pagos_antes, 'ninguna escritura directa dejó filas') AS resultado;

\echo
\echo '=== 2. Como comandas_app: llamar al procedimiento funciona'
SET ROLE comandas_app;
SELECT current_user AS rol_que_llama;
CALL registrar_pago(231, :sec::smallint, round(:saldo_cuenta / 2, 2), 'efectivo', :cajero);
RESET ROLE;
SELECT count(*) AS pagos_despues FROM pago;
SELECT pg_temp.exigir((SELECT count(*) FROM pago) = :pagos_antes + 1, 'el pago entró por el procedimiento') AS resultado;

\echo
\echo '=== 3. Como comandas_app: el procedimiento sigue validando (pago mayor que el saldo)'
SELECT pg_temp.rechazado_app(format('CALL registrar_pago(231, %s::smallint, %s, ''efectivo'', %s)', :sec, :saldo_cuenta + 100, :cajero)) AS resultado;
SELECT pg_temp.exigir((SELECT count(*) FROM pago) = :pagos_antes + 1, 'la llamada rechazada no dejó ningún pago') AS resultado;

\echo
\echo '=== 4. Un rol sin permiso no puede llamar al procedimiento (PUBLIC ya no tiene EXECUTE)'
SELECT pg_temp.exigir(NOT has_function_privilege('comandas_consulta', 'registrar_pago(integer, smallint, numeric, varchar, integer, integer, numeric)', 'EXECUTE'),
                      'comandas_consulta no puede ejecutar registrar_pago') AS resultado;

ROLLBACK;

\echo
\echo '=== Después del ROLLBACK'
SELECT count(*) AS pagos FROM pago;
