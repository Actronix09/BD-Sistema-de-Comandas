-- =====================================================================
--  13-cuentas-por-evento-fin-de-2026.sql — Reunión externa: eventos sin cuentas
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 13. ¿Cuántas cuentas tiene cada evento desde el 231, incluidos los que aún no se celebran?'
\echo

SELECT e.numero_evento, e.fecha, e.estado, count(c.secuencial) AS cuentas
  FROM evento e
  LEFT JOIN cuenta c ON c.numero_evento = e.numero_evento
 WHERE e.numero_evento >= 231
 GROUP BY e.numero_evento, e.fecha, e.estado
 ORDER BY e.numero_evento;
