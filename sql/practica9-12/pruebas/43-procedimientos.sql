-- =====================================================================
--  43-procedimientos.sql — Pruebas del ejercicio 4.3 (procedimientos)
--  Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)
--
--  Corre contra la base del Sistema de Comandas con la migración
--  008-procedimientos aplicada. Todo va dentro de una transacción que se
--  revierte: no cambia ningún dato y se puede repetir. Cada prueba muestra los
--  conteos antes y después y lanza un error si no son los esperados.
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
-- rechazado: ejecuta la sentencia y devuelve el mensaje con que el gestor la rechazó.
CREATE FUNCTION pg_temp.rechazado(p_sql TEXT) RETURNS TEXT LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        EXECUTE p_sql;
    EXCEPTION WHEN OTHERS THEN
        RETURN 'ok  rechazada: ' || SQLERRM;
    END;
    RAISE EXCEPTION 'FALLA: se aceptó una sentencia que debía rechazarse: %', p_sql;
END;
$$;

CREATE TEMP VIEW conteos AS
SELECT (SELECT count(*) FROM pago)                                   AS pagos,
       (SELECT coalesce(sum(monto - coalesce(monto_propina, 0)), 0)
          FROM pago WHERE numero_evento = 231)                       AS pagado_evento_231,
       (SELECT count(*) FROM cuenta WHERE estado = 'abierta')        AS cuentas_abiertas,
       (SELECT count(*) FROM cuenta WHERE estado = 'cerrada')        AS cuentas_cerradas,
       (SELECT count(*) FROM evento WHERE estado = 'en_curso')       AS eventos_en_curso;

SAVEPOINT inicio;

SELECT id_usuario AS cajero FROM cajero_admin ORDER BY id_usuario LIMIT 1 \gset
-- Una cuenta abierta del evento 231 con saldo, sin comandas pendientes si hay.
SELECT v.secuencial AS sec, v.saldo AS saldo_cuenta
  FROM v_cuenta v
 WHERE v.numero_evento = 231 AND v.estado = 'abierta' AND v.saldo > 10
 ORDER BY (SELECT count(*) FROM comanda c WHERE c.numero_evento = 231 AND c.secuencial = v.secuencial
                AND c.estado NOT IN ('entregada', 'cancelada')), v.secuencial
 LIMIT 1 \gset
\echo
\echo '=== Cuenta elegida: evento 231, secuencial :sec'
SELECT folio, estado, total_acumulado, total_pagado, saldo FROM v_cuenta WHERE numero_evento = 231 AND secuencial = :sec;

\echo
\echo '##### registrar_pago'
\echo '--- Conteos antes'
SELECT * FROM conteos;

\echo '--- 1. Rechazada: un pago mayor que el saldo (saldo + 1)'
SELECT pg_temp.rechazado(format('CALL registrar_pago(231, %s::smallint, %s, ''efectivo'', %s)', :sec, :saldo_cuenta + 1, :cajero)) AS resultado;
SELECT * FROM conteos;

\echo '--- 2. Rechazada: forma de pago que no existe'
SELECT pg_temp.rechazado(format('CALL registrar_pago(231, %s::smallint, 10, ''cheque'', %s)', :sec, :cajero)) AS resultado;

\echo '--- 3. Rechazada: una cuenta que no existe'
SELECT pg_temp.rechazado(format('CALL registrar_pago(231, 9999::smallint, 10, ''efectivo'', %s)', :cajero)) AS resultado;

\echo '--- 4. Rechazada: propina a medias (mesero sin monto)'
SELECT pg_temp.rechazado(format('CALL registrar_pago(231, %s::smallint, 10, ''efectivo'', %s, 1)', :sec, :cajero)) AS resultado;

\echo '--- Conteos después de los cuatro rechazos: no cambió nada'
SELECT * FROM conteos;

SELECT pagos AS pagos_antes, cuentas_abiertas AS abiertas_antes FROM conteos \gset

\echo '--- 5. Exitosa: pago parcial (la mitad del saldo); la cuenta sigue abierta'
CALL registrar_pago(231, :sec::smallint, round(:saldo_cuenta / 2, 2), 'tarjeta', :cajero);
SELECT * FROM conteos;
SELECT pg_temp.exigir((SELECT pagos FROM conteos) = :pagos_antes + 1 AND (SELECT cuentas_abiertas FROM conteos) = :abiertas_antes,
                      'un pago más y la cuenta sigue abierta') AS resultado;

\echo '--- 6. Exitosa: se paga el resto con propina; el saldo queda en 0'
SELECT saldo AS resto, id_usuario AS mesero_propina
  FROM v_cuenta, (SELECT id_usuario FROM mesero ORDER BY id_usuario LIMIT 1) m
 WHERE numero_evento = 231 AND secuencial = :sec \gset
CALL registrar_pago(231, :sec::smallint, :resto + 5, 'efectivo', :cajero, :mesero_propina, 5);
SELECT folio, estado, total_pagado, saldo FROM v_cuenta WHERE numero_evento = 231 AND secuencial = :sec;
SELECT * FROM conteos;
SELECT pg_temp.exigir((SELECT saldo FROM v_cuenta WHERE numero_evento = 231 AND secuencial = :sec) = 0
                      AND (SELECT pagos FROM conteos) = :pagos_antes + 2,
                      'saldo en 0 con dos pagos nuevos (la propina no cuenta como consumo)') AS resultado;
\echo '    (la cuenta sigue abierta porque tiene comandas sin terminar: cerrarla ahora haría fallar a tg_cuenta_cierre)'

\echo '--- 7. Exitosa y con cierre: otra cuenta, sin comandas pendientes, se liquida y se cierra sola'
SELECT v.secuencial AS sec2
  FROM v_cuenta v
 WHERE v.numero_evento = 231 AND v.estado = 'abierta' AND v.secuencial <> :sec
   AND EXISTS (SELECT 1 FROM comanda c WHERE c.numero_evento = 231 AND c.secuencial = v.secuencial
                  AND c.estado = 'entregada' AND c.precio_cobrado::numeric > 0)
 ORDER BY v.secuencial LIMIT 1 \gset
UPDATE comanda SET estado = 'cancelada', id_cajero_cancela = :cajero
 WHERE numero_evento = 231 AND secuencial = :sec2 AND estado NOT IN ('entregada', 'cancelada');
SELECT folio, estado, total_acumulado, total_pagado, saldo FROM v_cuenta WHERE numero_evento = 231 AND secuencial = :sec2;
SELECT * FROM conteos;
SELECT saldo AS saldo2 FROM v_cuenta WHERE numero_evento = 231 AND secuencial = :sec2 \gset
CALL registrar_pago(231, :sec2::smallint, :saldo2, 'transferencia', :cajero);
SELECT folio, estado, total_pagado, saldo FROM v_cuenta WHERE numero_evento = 231 AND secuencial = :sec2;
SELECT * FROM conteos;
SELECT pg_temp.exigir((SELECT estado FROM cuenta WHERE numero_evento = 231 AND secuencial = :sec2) = 'cerrada'
                      AND (SELECT cuentas_abiertas FROM conteos) = :abiertas_antes - 1,
                      'la cuenta quedó cerrada: una abierta menos') AS resultado;
\echo '--- 8. Rechazada: pagar una cuenta que ya está cerrada'
SELECT pg_temp.rechazado(format('CALL registrar_pago(231, %s::smallint, 10, ''efectivo'', %s)', :sec2, :cajero)) AS resultado;

\echo
\echo '##### cerrar_evento'
\echo '--- Conteos antes (el evento 231 sigue en curso y sus cuentas deben dinero)'
SELECT * FROM conteos;

\echo '--- 9. Rechazada: el evento tiene cuentas con adeudo; no se cierra ninguna'
SELECT pg_temp.rechazado('CALL cerrar_evento(231)') AS resultado;
SELECT * FROM conteos;

\echo '--- 10. Rechazada: un evento que ya terminó'
SELECT pg_temp.rechazado(format('CALL cerrar_evento(%s)', (SELECT min(numero_evento) FROM evento WHERE estado = 'finalizado'))) AS resultado;

-- Se deshacen los pagos de las pruebas anteriores para partir del estado original.
ROLLBACK TO inicio;
\echo '--- 11. Exitosa: se cancelan las comandas pendientes, se cobra todo y se cierra el evento'
UPDATE comanda SET estado = 'cancelada', id_cajero_cancela = :cajero
 WHERE numero_evento = 231 AND estado NOT IN ('entregada', 'cancelada');
DO $$
DECLARE
    v      RECORD;
    v_cajero  INTEGER := (SELECT min(id_usuario) FROM cajero_admin);
    v_saldo   NUMERIC;
BEGIN
    FOR v IN SELECT c.secuencial FROM cuenta c JOIN evento e USING (numero_evento)
              WHERE c.numero_evento = 231 AND c.estado = 'abierta'
              ORDER BY (c.secuencial = e.secuencial_anfitrion), c.secuencial
    LOOP
        SELECT saldo INTO v_saldo FROM v_cuenta WHERE numero_evento = 231 AND secuencial = v.secuencial;
        IF v_saldo > 0 THEN
            CALL registrar_pago(231, v.secuencial, v_saldo, 'efectivo', v_cajero);
        END IF;
    END LOOP;
END $$;
SELECT * FROM conteos;
CALL cerrar_evento(231);
SELECT * FROM conteos;
SELECT numero_evento, estado FROM evento WHERE numero_evento = 231;
SELECT pg_temp.exigir((SELECT estado FROM evento WHERE numero_evento = 231) = 'finalizado'
                      AND NOT EXISTS (SELECT 1 FROM cuenta WHERE numero_evento = 231 AND estado = 'abierta'),
                      'el evento quedó finalizado y sin cuentas abiertas') AS resultado;

ROLLBACK;

\echo
\echo '=== Después del ROLLBACK todo queda como estaba'
SELECT (SELECT count(*) FROM pago) AS pagos,
       (SELECT count(*) FROM cuenta WHERE estado = 'abierta') AS cuentas_abiertas,
       (SELECT count(*) FROM evento WHERE estado = 'en_curso') AS eventos_en_curso;
