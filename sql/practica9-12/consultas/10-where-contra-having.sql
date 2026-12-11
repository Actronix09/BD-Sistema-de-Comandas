-- =====================================================================
--  10-where-contra-having.sql — Agrupación: WHERE contra HAVING
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 10. ¿Qué cuentas del evento 92 tienen al menos 8 comandas sin contar las canceladas?'
\echo

SELECT secuencial, count(*) AS comandas_vigentes
  FROM comanda
 WHERE numero_evento = 92
   AND estado <> 'cancelada'      -- WHERE filtra comandas antes de agrupar
 GROUP BY secuencial
HAVING count(*) >= 8             -- HAVING filtra cuentas ya agrupadas
 ORDER BY secuencial;
