-- =====================================================================
--  15-cuentas-en-la-misma-mesa.sql — Reunión de una tabla consigo misma
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 15. En el evento 173, ¿qué pares de cuentas comparten mesa?'
\echo

SELECT a.numero_mesa,
       a.secuencial AS cuenta_a, a.nombre AS nombre_a,
       b.secuencial AS cuenta_b, b.nombre AS nombre_b
  FROM cuenta a
  JOIN cuenta b ON b.numero_evento = a.numero_evento
               AND b.numero_mesa   = a.numero_mesa
               AND b.secuencial    > a.secuencial
 WHERE a.numero_evento = 173
 ORDER BY a.numero_mesa, a.secuencial;
