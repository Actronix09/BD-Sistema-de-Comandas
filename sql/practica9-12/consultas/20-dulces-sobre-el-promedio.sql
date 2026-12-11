-- =====================================================================
--  20-dulces-sobre-el-promedio.sql — Subconsulta en WHERE: de una sola fila
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 20. ¿Qué productos de dulcería cuestan más que el precio promedio de la dulcería?'
\echo

SELECT id_producto, nombre, precio
  FROM producto
 WHERE categoria = 'dulceria'
   AND precio > (SELECT avg(precio::numeric)
                   FROM producto
                  WHERE categoria = 'dulceria')
 ORDER BY precio DESC, nombre;
