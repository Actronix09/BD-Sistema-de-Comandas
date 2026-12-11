-- =====================================================================
--  22-alimentos-mas-caros-que-toda-bebida.sql — Subconsulta en WHERE: ALL
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 22. ¿Qué alimentos cuestan más que cualquier bebida?'
\echo

SELECT id_producto, nombre, precio
  FROM producto
 WHERE categoria = 'alimentos'
   AND precio > ALL (SELECT precio
                       FROM producto
                      WHERE categoria = 'bebidas')
 ORDER BY precio DESC, nombre;
