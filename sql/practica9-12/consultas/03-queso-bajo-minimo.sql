-- =====================================================================
--  03-queso-bajo-minimo.sql — Condiciones: LIKE
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 03. ¿Qué ingredientes con queso están por debajo de su stock mínimo?'
\echo

SELECT nombre, unidad_medida, stock_actual, stock_minimo
  FROM ingrediente
 WHERE nombre LIKE 'Queso%'
   AND stock_actual < stock_minimo
 ORDER BY nombre;
