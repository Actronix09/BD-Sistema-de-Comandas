-- =====================================================================
--  09-meseros-con-mas-propinas.sql — Agrupación: GROUP BY con HAVING
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 09. ¿Qué meseros han recibido más de 1,400 pesos en propinas?'
\echo

SELECT id_mesero_propina AS id_mesero,
       count(*)          AS pagos_con_propina,
       sum(monto_propina) AS propinas
  FROM pago
 WHERE monto_propina IS NOT NULL
 GROUP BY id_mesero_propina
HAVING sum(monto_propina) > 1400
 ORDER BY propinas DESC;
