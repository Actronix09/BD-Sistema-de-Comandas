-- =====================================================================
--  06-ingrediente-de-alimento-y-bebida.sql — Intersección
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 06. ¿Qué ingredientes se usan a la vez en un alimento y en una bebida?'
\echo
\echo '   de_alimentos = π id_ingrediente (σ categoria = ''alimentos'' (producto) ⋈ receta)'
\echo '   de_bebidas = π id_ingrediente (σ categoria = ''bebidas'' (producto) ⋈ receta)'
\echo '   π id_ingrediente, nombre ((de_alimentos ∩ de_bebidas) ⋈ ingrediente)'
\echo

SELECT i.id_ingrediente, i.nombre
  FROM (SELECT r.id_ingrediente
          FROM producto p JOIN receta r USING (id_producto)
         WHERE p.categoria = 'alimentos'
        INTERSECT
        SELECT r.id_ingrediente
          FROM producto p JOIN receta r USING (id_producto)
         WHERE p.categoria = 'bebidas') AS compartidos
  JOIN ingrediente i USING (id_ingrediente)
 ORDER BY i.id_ingrediente;
