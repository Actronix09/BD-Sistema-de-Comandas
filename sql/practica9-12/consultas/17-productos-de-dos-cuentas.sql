-- =====================================================================
--  17-productos-de-dos-cuentas.sql — Conjuntos: UNION
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 17. ¿Qué productos pidieron las cuentas 92-1 y 92-5, sin repetir?'
\echo

SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 1
UNION
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 5
 ORDER BY id_producto;
