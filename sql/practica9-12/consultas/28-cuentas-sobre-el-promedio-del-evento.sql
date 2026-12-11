-- =====================================================================
--  28-cuentas-sobre-el-promedio-del-evento.sql — Analítica: expresión WITH
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 28. En el evento 173, ¿qué cuentas gastaron más que el promedio del evento?'
\echo

WITH total_cuenta AS (
    SELECT secuencial, sum(precio_cobrado) AS total
      FROM comanda
     WHERE numero_evento = 173
       AND estado <> 'cancelada'
     GROUP BY secuencial
), promedio AS (
    SELECT avg(total) AS prom FROM total_cuenta
)
SELECT t.secuencial, t.total, round(p.prom, 2) AS promedio_evento
  FROM total_cuenta t
  CROSS JOIN promedio p
 WHERE t.total > p.prom
 ORDER BY t.total DESC;
