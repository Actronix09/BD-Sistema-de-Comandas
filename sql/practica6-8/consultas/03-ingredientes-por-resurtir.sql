-- =====================================================================
--  03-ingredientes-por-resurtir.sql — Selección que compara dos atributos
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 03. ¿Qué ingredientes están por debajo de su stock mínimo?'
\echo
\echo '   π nombre, unidad_medida, stock_actual, stock_minimo (σ stock_actual < stock_minimo (ingrediente))'
\echo

SELECT nombre, unidad_medida, stock_actual, stock_minimo
  FROM ingrediente
 WHERE stock_actual < stock_minimo
 ORDER BY nombre;
