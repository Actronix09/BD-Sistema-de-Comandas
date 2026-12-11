-- =====================================================================
--  11-cobrado-por-evento.sql — Agregación por grupo
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 11. ¿Cuántos pagos se registraron y cuánto se cobró en cada evento?'
\echo
\echo '   γ numero_evento; count(*)→pagos, sum(monto)→cobrado (pago)'
\echo

SELECT numero_evento, count(*) AS pagos, sum(monto) AS cobrado
  FROM pago
 GROUP BY numero_evento
 ORDER BY numero_evento;
