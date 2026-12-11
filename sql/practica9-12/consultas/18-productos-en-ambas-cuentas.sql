-- =====================================================================
--  18-productos-en-ambas-cuentas.sql — Conjuntos: INTERSECT
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 18. ¿Qué productos pidieron a la vez las cuentas 92-3 y 92-4?'
\echo

SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 3
INTERSECT
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 4
 ORDER BY id_producto;
