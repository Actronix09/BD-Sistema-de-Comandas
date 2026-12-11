-- =====================================================================
--  24-cuentas-por-numero-de-comandas.sql — Subconsulta en FROM: contar los conteos
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 24. En el evento 173, ¿cuántas cuentas pidieron 3, 4, 5... comandas?'
\echo

SELECT n.comandas, count(*) AS cuentas
  FROM (SELECT secuencial, count(*) AS comandas
          FROM comanda
         WHERE numero_evento = 173
         GROUP BY secuencial) n
 GROUP BY n.comandas
 ORDER BY n.comandas;
