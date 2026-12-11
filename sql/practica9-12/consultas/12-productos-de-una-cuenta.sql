-- =====================================================================
--  12-productos-de-una-cuenta.sql — Reunión interna
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 12. ¿Qué productos pidió la cuenta 92-2 y a qué precio de catálogo?'
\echo

SELECT c.id_comanda, p.nombre, p.precio AS precio_catalogo, c.precio_cobrado, c.estado
  FROM comanda c
  JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92
   AND c.secuencial = 2
 ORDER BY c.id_comanda;
