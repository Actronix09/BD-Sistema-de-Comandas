-- =====================================================================
--  19-productos-solo-en-una-cuenta.sql — Conjuntos: EXCEPT
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 19. ¿Qué productos entregó la cuenta 92-2 que la 92-1 no pidió?'
\echo

SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 2
   AND c.estado <> 'cancelada'
EXCEPT
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 1
   AND c.estado <> 'cancelada'
 ORDER BY id_producto;
