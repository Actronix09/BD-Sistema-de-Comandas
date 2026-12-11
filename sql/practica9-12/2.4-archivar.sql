-- =====================================================================
--  2.4-archivar.sql — Archivar las comandas de eventos viejos, en lote
--  Prácticas 9 a 12 · Ejercicio 2.4 · Bases de Datos (3CV4)
--
--  Pasa a comanda_historica las comandas de los eventos finalizados hace más
--  de :meses meses (12 por omisión), marca esos eventos como archivados y
--  borra las comandas de comanda. Todo va en una sola transacción: o se mueve
--  todo y las comprobaciones cuadran, o no se mueve nada.
--
--      INSERT … SELECT   copia las comandas al histórico
--      UPDATE            marca el evento con la fecha de archivado (subconsulta)
--      DELETE            borra de comanda solo lo que ya está en el histórico
--
--  Necesita la migración 006-historico.sql y entra como comandas_admin, el
--  único rol que borra comandas. Se puede repetir: la segunda vez no encuentra
--  nada que mover.
--
--      docker exec -i practica1-postgres psql -X -v ON_ERROR_STOP=1 \
--          -U pg-practica1 -d comandas_p912_c3 -f - < sql/practica9-12/2.4-archivar.sql
--
--  Variables de psql (con -v nombre=valor):
--      meses      antigüedad mínima del evento, en meses (12)
--      confirmar  true confirma la transacción; false la revierte (true)
--
--  La salida está en evidencias/practica9-12/2.4-archivar.txt.
-- =====================================================================

\set ON_ERROR_STOP on
\pset footer off

\if :{?meses}
\else
    \set meses 12
\endif
\if :{?confirmar}
\else
    \set confirmar true
\endif

SET ROLE comandas_admin;

BEGIN;

\echo == Se archivan las comandas de eventos finalizados hace más de :meses meses

-- Los números de antes, para comparar al final. Viven en una tabla temporal
-- porque un bloque DO no ve las variables de psql.
CREATE TEMP TABLE control ON COMMIT DROP AS
SELECT (SELECT count(*) FROM comanda)                               AS vivas_antes,
       (SELECT count(*) FROM comanda_historica)                     AS historicas_antes,
       (SELECT COALESCE(sum(precio_cobrado), 0) FROM comanda)       AS importe_vivas_antes,
       (SELECT COALESCE(sum(precio_cobrado), 0) FROM comanda_historica) AS importe_historicas_antes,
       (SELECT count(*)
          FROM comanda c
         WHERE c.estado IN ('entregada', 'cancelada')
           AND c.numero_evento IN (SELECT e.numero_evento FROM evento e
                                    WHERE e.estado = 'finalizado'
                                      AND e.fecha < CURRENT_DATE - make_interval(months => :meses))
           AND NOT EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda)
       )                                                            AS por_mover;

\echo
\echo '-- Antes'
SELECT vivas_antes AS en_comanda, historicas_antes AS en_historico,
       vivas_antes + historicas_antes AS total, por_mover AS por_mover
  FROM control;

-- 1. Copiar. Solo comandas ya terminadas (entregadas o canceladas) y que no
--    estén ya en el histórico.
INSERT INTO comanda_historica
       (id_comanda, fecha_hora, precio_cobrado, estado, detalles, numero_evento, secuencial,
        id_mesero, id_producto, id_bar_cocina, id_cajero_cancela, tipo_cobro)
SELECT c.id_comanda, c.fecha_hora, c.precio_cobrado, c.estado, c.detalles, c.numero_evento, c.secuencial,
       c.id_mesero, c.id_producto, c.id_bar_cocina, c.id_cajero_cancela, c.tipo_cobro
  FROM comanda c
 WHERE c.estado IN ('entregada', 'cancelada')
   AND c.numero_evento IN (SELECT e.numero_evento FROM evento e
                            WHERE e.estado = 'finalizado'
                              AND e.fecha < CURRENT_DATE - make_interval(months => :meses))
   AND NOT EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda);

-- 2. Marcar los eventos cuyas comandas quedaron todas copiadas.
UPDATE evento e
   SET archivado_el = CURRENT_DATE
 WHERE e.archivado_el IS NULL
   AND e.estado = 'finalizado'
   AND e.fecha < CURRENT_DATE - make_interval(months => :meses)
   AND EXISTS (SELECT 1 FROM comanda_historica h WHERE h.numero_evento = e.numero_evento)
   AND NOT EXISTS (SELECT 1 FROM comanda c
                    WHERE c.numero_evento = e.numero_evento
                      AND NOT EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda));

-- 3. Borrar de comanda lo que ya está en el histórico y nada más. Ninguna
--    tabla apunta a comanda con clave foránea, y comanda no tiene disparadores
--    de DELETE (los tg_comanda_* son de INSERT y de UPDATE).
DELETE FROM comanda c
 WHERE EXISTS (SELECT 1 FROM comanda_historica h WHERE h.id_comanda = c.id_comanda);

\echo
\echo '-- Después'
SELECT (SELECT count(*) FROM comanda)           AS en_comanda,
       (SELECT count(*) FROM comanda_historica) AS en_historico,
       (SELECT count(*) FROM comanda) + (SELECT count(*) FROM comanda_historica) AS total,
       (SELECT count(*) FROM evento WHERE archivado_el IS NOT NULL) AS eventos_archivados;

\echo
\echo '-- Comprobaciones (cada una debe dar t)'
SELECT 'ninguna se perdió: vivas + históricas = original' AS comprobacion,
       (SELECT count(*) FROM comanda) + (SELECT count(*) FROM comanda_historica)
         = vivas_antes + historicas_antes AS cuadra
  FROM control
UNION ALL
SELECT 'el importe tampoco cambió',
       (SELECT COALESCE(sum(precio_cobrado), 0) FROM comanda)
         + (SELECT COALESCE(sum(precio_cobrado), 0) FROM comanda_historica)
         = importe_vivas_antes + importe_historicas_antes
  FROM control
UNION ALL
SELECT 'se movieron exactamente las que tocaban',
       (SELECT count(*) FROM comanda_historica) - historicas_antes = por_mover
  FROM control
UNION ALL
SELECT 'ninguna quedó en las dos tablas',
       NOT EXISTS (SELECT 1 FROM comanda c JOIN comanda_historica h USING (id_comanda))
UNION ALL
SELECT 'ninguna clave repetida entre las dos',
       (SELECT count(*) FROM (SELECT id_comanda FROM comanda
                               UNION ALL
                              SELECT id_comanda FROM comanda_historica) t)
         = (SELECT count(DISTINCT id_comanda) FROM (SELECT id_comanda FROM comanda
                                                     UNION ALL
                                                    SELECT id_comanda FROM comanda_historica) t)
UNION ALL
SELECT 'los eventos archivados ya no tienen comandas vivas',
       NOT EXISTS (SELECT 1 FROM comanda c JOIN evento e USING (numero_evento) WHERE e.archivado_el IS NOT NULL);

-- Lo mismo, pero con excepción: si algo no cuadra, el script se detiene y la
-- transacción no se confirma.
DO $$
DECLARE
    k control%ROWTYPE;
    v_vivas BIGINT;
    v_hist  BIGINT;
BEGIN
    SELECT * INTO k FROM control;
    SELECT count(*) INTO v_vivas FROM comanda;
    SELECT count(*) INTO v_hist  FROM comanda_historica;

    IF v_vivas + v_hist <> k.vivas_antes + k.historicas_antes THEN
        RAISE EXCEPTION 'se perdieron o se duplicaron comandas: antes %, ahora %',
                        k.vivas_antes + k.historicas_antes, v_vivas + v_hist;
    END IF;
    IF v_hist - k.historicas_antes <> k.por_mover THEN
        RAISE EXCEPTION 'se movieron % comandas y tocaban %', v_hist - k.historicas_antes, k.por_mover;
    END IF;
    IF EXISTS (SELECT 1 FROM comanda c JOIN comanda_historica h USING (id_comanda)) THEN
        RAISE EXCEPTION 'hay comandas en las dos tablas';
    END IF;
    IF EXISTS (SELECT 1 FROM comanda c JOIN evento e USING (numero_evento) WHERE e.archivado_el IS NOT NULL) THEN
        RAISE EXCEPTION 'un evento archivado conserva comandas vivas';
    END IF;
END $$;

\if :confirmar
    COMMIT;
    \echo
    \echo '== Confirmado'
\else
    ROLLBACK;
    \echo
    \echo '== Revertido (confirmar = false)'
\endif

RESET ROLE;
