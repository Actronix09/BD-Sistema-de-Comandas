-- =====================================================================
--  26-alimentos-sin-pedir.sql — Correlacionada: NOT EXISTS
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 26. ¿Qué alimentos del menú no se han pedido nunca?'
\echo

SELECT p.id_producto, p.nombre, p.precio
  FROM producto p
 WHERE p.categoria = 'alimentos'
   AND NOT EXISTS (SELECT 1
                     FROM comanda c
                    WHERE c.id_producto = p.id_producto)
 ORDER BY p.id_producto;
