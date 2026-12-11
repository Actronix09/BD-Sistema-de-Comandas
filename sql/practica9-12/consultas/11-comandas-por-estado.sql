-- =====================================================================
--  11-comandas-por-estado.sql — Agrupación: HAVING sobre un conteo
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 11. En el evento 231, que sigue en curso, ¿en qué estados hay 40 comandas o más?'
\echo

SELECT estado, count(*) AS comandas
  FROM comanda
 WHERE numero_evento = 231
 GROUP BY estado
HAVING count(*) >= 40
 ORDER BY comandas DESC;
