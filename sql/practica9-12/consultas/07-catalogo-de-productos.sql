-- =====================================================================
--  07-catalogo-de-productos.sql — Funciones agregadas: COUNT(*) contra COUNT(columna)
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 07. ¿Cuántos productos hay, cuántos son variante de otro y qué rango de precios manejan?'
\echo

SELECT count(*)                       AS productos,
       count(id_producto_principal)   AS variantes,
       count(DISTINCT categoria)      AS categorias,
       min(precio)                    AS mas_barato,
       max(precio)                    AS mas_caro,
       round(avg(precio::numeric), 2) AS precio_promedio
  FROM producto;
