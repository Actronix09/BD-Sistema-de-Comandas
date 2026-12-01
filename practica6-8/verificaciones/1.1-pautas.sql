-- =====================================================================
--  1.1-pautas.sql — Números que respaldan la revisión de las cuatro pautas
--  Prácticas 6, 7 y 8 · Ejercicio 1.1 · Bases de Datos (3CV4)
--
--  Solo lee: no modifica nada. Se corre sobre la base poblada de la
--  Práctica 4 (comandas_carga):
--      docker exec -i practica1-postgres psql -X -U pg-practica1 \
--          -d comandas_carga -f - < practica6-8/verificaciones/1.1-pautas.sql
--
--  La salida se guarda en practica6-8/evidencias/1.1-pautas.txt.
-- =====================================================================

\pset footer off

\echo '== Pauta 3: columnas que admiten NULL y cuántas filas lo tienen'
SELECT 'producto'  AS tabla, 'id_producto_principal' AS columna,
       count(*) AS filas, count(*) FILTER (WHERE id_producto_principal IS NULL) AS nulos
  FROM producto
UNION ALL
SELECT 'producto', 'descripcion', count(*), count(*) FILTER (WHERE descripcion IS NULL) FROM producto
UNION ALL
SELECT 'comanda', 'id_bar_cocina', count(*), count(*) FILTER (WHERE id_bar_cocina IS NULL) FROM comanda
UNION ALL
SELECT 'comanda', 'id_cajero_cancela', count(*), count(*) FILTER (WHERE id_cajero_cancela IS NULL) FROM comanda
UNION ALL
SELECT 'comanda', 'detalles', count(*), count(*) FILTER (WHERE detalles IS NULL) FROM comanda
UNION ALL
SELECT 'pago', 'id_mesero_propina y monto_propina', count(*), count(*) FILTER (WHERE id_mesero_propina IS NULL) FROM pago;

\echo '== Pauta 4: reunir por algo que no es clave produce tuplas espurias'
\echo '-- comanda y pago reunidas por la cuenta: cada comanda se repite por cada pago'
SELECT (SELECT count(*) FROM comanda co
         WHERE EXISTS (SELECT 1 FROM pago p
                        WHERE p.numero_evento = co.numero_evento
                          AND p.secuencial = co.secuencial)) AS comandas_con_pago,
       (SELECT count(*) FROM comanda co
          JOIN pago p USING (numero_evento, secuencial))     AS filas_de_la_reunion;

\echo '-- cuenta y mesa reunidas solo por numero_mesa, sin numero_evento'
SELECT (SELECT count(*) FROM cuenta c JOIN mesa m USING (numero_evento, numero_mesa)) AS con_clave_completa,
       (SELECT count(*) FROM cuenta c JOIN mesa m ON m.numero_mesa = c.numero_mesa)  AS solo_numero_mesa;

\echo '== Pauta 2: el paquete contratado por un evento solo existe a través de acuerdo'
SELECT count(*) AS eventos,
       count(*) FILTER (WHERE EXISTS (SELECT 1 FROM acuerdo a
                                       WHERE a.numero_evento = e.numero_evento)) AS eventos_con_paquete
  FROM evento e;

\echo '== Dato, no dependencia: el mesero de la comanda contra el mesero de la mesa'
SELECT count(*) AS comandas,
       count(*) FILTER (WHERE co.id_mesero <> m.id_mesero) AS mesero_distinto
  FROM comanda co
  JOIN cuenta c USING (numero_evento, secuencial)
  JOIN mesa m ON m.numero_evento = c.numero_evento AND m.numero_mesa = c.numero_mesa;
