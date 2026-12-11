-- =====================================================================
--  29-los-dos-mas-caros-por-categoria.sql — Analítica: función de ventana RANK
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 29. ¿Cuáles son los dos productos más caros de cada categoría, con empates?'
\echo

SELECT categoria, nombre, precio, lugar
  FROM (SELECT categoria, nombre, precio,
               RANK() OVER (PARTITION BY categoria
                            ORDER BY precio DESC) AS lugar
          FROM producto) r
 WHERE lugar <= 2
 ORDER BY categoria, lugar, nombre;
