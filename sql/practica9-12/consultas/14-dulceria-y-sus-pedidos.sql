-- =====================================================================
--  14-dulceria-y-sus-pedidos.sql — Reunión externa: productos sin pedidos
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 14. ¿Cuántas veces se ha pedido cada producto de dulcería?'
\echo

SELECT p.id_producto, p.nombre, count(c.id_comanda) AS veces_pedido
  FROM producto p
  LEFT JOIN comanda c ON c.id_producto = p.id_producto
 WHERE p.categoria = 'dulceria'
 GROUP BY p.id_producto, p.nombre
 ORDER BY veces_pedido, p.id_producto;
