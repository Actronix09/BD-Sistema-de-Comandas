-- =====================================================================
--  24-archivar.sql — Pruebas del archivado de comandas (2.4-archivar.sql)
--  Prácticas 9 a 12 · Ejercicio 2.4 · Bases de Datos (3CV4)
--
--  Corre con un superusuario sobre una base con las migraciones hasta la 006.
--  Todo va dentro de BEGIN … ROLLBACK: no deja nada. Archiva con un corte de
--  6 meses (para que haya qué mover aunque 2.4-archivar.sql ya haya corrido
--  con 12) y lanza una excepción si algo no pasa como debe.
--
--      docker exec -i practica1-postgres psql -X -v ON_ERROR_STOP=1 \
--          -U pg-practica1 -d comandas_p912_c3 -f - < sql/practica9-12/pruebas/24-archivar.sql
--
--  La salida está en evidencias/practica9-12/2.4-pruebas.txt.
-- =====================================================================

\set ON_ERROR_STOP on
\pset footer off

SET ROLE comandas_admin;
BEGIN;

CREATE TEMP TABLE control ON COMMIT DROP AS
SELECT (SELECT count(*) FROM comanda)                     AS vivas,
       (SELECT count(*) FROM comanda_historica)           AS historicas,
       (SELECT count(*) FROM evento WHERE archivado_el IS NOT NULL) AS archivados,
       (SELECT sum(precio_cobrado) FROM comanda)          AS importe,
       (SELECT count(*) FROM comanda c
         WHERE c.estado IN ('entregada', 'cancelada')
           AND c.numero_evento IN (SELECT numero_evento FROM evento
                                    WHERE estado = 'finalizado'
                                      AND fecha < CURRENT_DATE - make_interval(months => 6))) AS por_mover,
       (SELECT count(*) FROM comanda c JOIN evento e USING (numero_evento)
         WHERE e.estado <> 'finalizado') AS de_otros_eventos;

-- Saldo de cada cuenta antes de archivar (v_cuenta suma comanda y comanda_historica).
CREATE TEMP TABLE saldos_antes ON COMMIT DROP AS
SELECT numero_evento, secuencial, total_acumulado, total_pagado, saldo FROM v_cuenta;

\echo '== Antes'
SELECT vivas, historicas, archivados, por_mover FROM control;

INSERT INTO comanda_historica
       (id_comanda, fecha_hora, precio_cobrado, estado, detalles, numero_evento, secuencial,
        id_mesero, id_producto, id_bar_cocina, id_cajero_cancela, tipo_cobro)
SELECT c.id_comanda, c.fecha_hora, c.precio_cobrado, c.estado, c.detalles, c.numero_evento, c.secuencial,
       c.id_mesero, c.id_producto, c.id_bar_cocina, c.id_cajero_cancela, c.tipo_cobro
  FROM comanda c
 WHERE c.estado IN ('entregada', 'cancelada')
   AND c.numero_evento IN (SELECT e.numero_evento FROM evento e
                            WHERE e.estado = 'finalizado'
                              AND e.fecha < CURRENT_DATE - make_interval(months => 6))
   AND NOT EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda);

UPDATE evento e
   SET archivado_el = CURRENT_DATE
 WHERE e.archivado_el IS NULL
   AND e.estado = 'finalizado'
   AND e.fecha < CURRENT_DATE - make_interval(months => 6)
   AND EXISTS (SELECT 1 FROM comanda_historica h WHERE h.numero_evento = e.numero_evento)
   AND NOT EXISTS (SELECT 1 FROM comanda c
                    WHERE c.numero_evento = e.numero_evento
                      AND NOT EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda));

DELETE FROM comanda c
 WHERE EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda);

\echo
\echo '== Después'
SELECT (SELECT count(*) FROM comanda) AS vivas,
       (SELECT count(*) FROM comanda_historica) AS historicas,
       (SELECT count(*) FROM evento WHERE archivado_el IS NOT NULL) AS archivados;

DO $$
DECLARE
    k control%ROWTYPE;
    v_vivas BIGINT;
    v_hist  BIGINT;
BEGIN
    SELECT * INTO k FROM control;
    SELECT count(*) INTO v_vivas FROM comanda;
    SELECT count(*) INTO v_hist  FROM comanda_historica;

    IF k.por_mover = 0 THEN
        RAISE EXCEPTION 'la prueba no movió nada: no prueba nada';
    END IF;
    IF v_vivas + v_hist <> k.vivas + k.historicas THEN
        RAISE EXCEPTION 'se perdieron o duplicaron comandas: antes %, ahora %', k.vivas + k.historicas, v_vivas + v_hist;
    END IF;
    IF v_hist - k.historicas <> k.por_mover THEN
        RAISE EXCEPTION 'se movieron % y tocaban %', v_hist - k.historicas, k.por_mover;
    END IF;
    IF v_vivas <> k.vivas - k.por_mover THEN
        RAISE EXCEPTION 'quedaron % vivas y debían quedar %', v_vivas, k.vivas - k.por_mover;
    END IF;
    RAISE NOTICE 'ok: % comandas pasaron al histórico; vivas % + históricas % = %', k.por_mover, v_vivas, v_hist, v_vivas + v_hist;

    IF (SELECT sum(precio_cobrado) FROM comanda) + (SELECT COALESCE(sum(precio_cobrado), 0) FROM comanda_historica) <> k.importe THEN
        RAISE EXCEPTION 'el importe total cambió';
    END IF;
    RAISE NOTICE 'ok: el importe total no cambió (%)', k.importe;

    IF EXISTS (SELECT 1 FROM comanda JOIN comanda_historica USING (id_comanda)) THEN
        RAISE EXCEPTION 'hay comandas en las dos tablas';
    END IF;
    IF (SELECT count(*) FROM comanda_historica) <> (SELECT count(DISTINCT id_comanda) FROM comanda_historica) THEN
        RAISE EXCEPTION 'hay claves repetidas en el histórico';
    END IF;
    RAISE NOTICE 'ok: ninguna clave está en las dos tablas ni repetida';

    -- Lo que no era de un evento viejo y finalizado no se tocó.
    IF (SELECT count(*) FROM comanda c JOIN evento e USING (numero_evento) WHERE e.estado <> 'finalizado') <> k.de_otros_eventos THEN
        RAISE EXCEPTION 'se movieron comandas de eventos que no estaban finalizados';
    END IF;
    IF EXISTS (SELECT 1 FROM comanda_historica h JOIN evento e USING (numero_evento)
                WHERE e.estado <> 'finalizado' OR e.fecha >= CURRENT_DATE - make_interval(months => 6)) THEN
        RAISE EXCEPTION 'el histórico trae comandas de un evento reciente o no finalizado';
    END IF;
    RAISE NOTICE 'ok: solo se movieron comandas de eventos finalizados con más de 6 meses';

    -- v_cuenta suma también el histórico: ningún saldo cambia al archivar.
    IF (SELECT count(*) FROM saldos_antes) <> (SELECT count(*) FROM v_cuenta)
       OR EXISTS (SELECT 1 FROM saldos_antes a
                   JOIN v_cuenta v USING (numero_evento, secuencial)
                  WHERE (a.total_acumulado, a.total_pagado, a.saldo)
                        IS DISTINCT FROM (v.total_acumulado, v.total_pagado, v.saldo)) THEN
        RAISE EXCEPTION 'el saldo de alguna cuenta cambió al archivar';
    END IF;
    IF EXISTS (SELECT 1 FROM v_cuenta v JOIN evento e USING (numero_evento)
                WHERE e.archivado_el IS NOT NULL AND v.saldo < 0) THEN
        RAISE EXCEPTION 'una cuenta archivada tiene saldo negativo';
    END IF;
    RAISE NOTICE 'ok: el saldo de las % cuentas no cambió al archivar', (SELECT count(*) FROM saldos_antes);
END $$;

\echo
\echo '== Repetir el archivado no mueve nada (el NOT EXISTS evita duplicar)'
INSERT INTO comanda_historica
       (id_comanda, fecha_hora, precio_cobrado, estado, detalles, numero_evento, secuencial,
        id_mesero, id_producto, id_bar_cocina, id_cajero_cancela, tipo_cobro)
SELECT c.id_comanda, c.fecha_hora, c.precio_cobrado, c.estado, c.detalles, c.numero_evento, c.secuencial,
       c.id_mesero, c.id_producto, c.id_bar_cocina, c.id_cajero_cancela, c.tipo_cobro
  FROM comanda c
 WHERE c.estado IN ('entregada', 'cancelada')
   AND c.numero_evento IN (SELECT e.numero_evento FROM evento e
                            WHERE e.estado = 'finalizado'
                              AND e.fecha < CURRENT_DATE - make_interval(months => 6))
   AND NOT EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda);

\echo
\echo '== La clave primaria rechaza una comanda ya archivada'
DO $$
DECLARE
    v_id INTEGER;
BEGIN
    SELECT id_comanda INTO v_id FROM comanda_historica LIMIT 1;
    BEGIN
        INSERT INTO comanda_historica
               (id_comanda, fecha_hora, precio_cobrado, estado, numero_evento, secuencial, id_mesero, id_producto, tipo_cobro)
        SELECT id_comanda, fecha_hora, precio_cobrado, estado, numero_evento, secuencial, id_mesero, id_producto, tipo_cobro
          FROM comanda_historica WHERE id_comanda = v_id;
        RAISE EXCEPTION 'el histórico aceptó una clave repetida';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE 'ok: segunda copia de la comanda % -> %', v_id, SQLERRM;
    END;
END $$;

\echo
\echo '== Permisos: la aplicación y la consulta leen el histórico, pero no lo escriben'
RESET ROLE;
SET ROLE comandas_app;
DO $$
BEGIN
    PERFORM count(*) FROM comanda_historica;
    BEGIN
        DELETE FROM comanda_historica;
        RAISE EXCEPTION 'comandas_app pudo borrar del histórico';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'ok: DELETE de comandas_app sobre comanda_historica -> %', SQLERRM;
    END;
    BEGIN
        DELETE FROM comanda;
        RAISE EXCEPTION 'comandas_app pudo borrar comandas';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'ok: DELETE de comandas_app sobre comanda -> %', SQLERRM;
    END;
END $$;
RESET ROLE;
SET ROLE comandas_consulta;
DO $$
BEGIN
    PERFORM count(*) FROM comanda_historica;
    RAISE NOTICE 'ok: comandas_consulta lee el histórico';
END $$;
RESET ROLE;

\echo
\echo '== Todo correcto; se revierte para no dejar cambios'
ROLLBACK;
RESET ROLE;
