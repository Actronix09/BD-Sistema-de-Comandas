-- =====================================================================
--  13-ingredientes-de-todas-las-preparadas.sql — División
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 13. ¿Qué ingredientes llevan todas las bebidas preparadas (preparadas y micheladas de 1 L)?'
\echo
\echo '   preparadas = π id_producto (σ id_producto_principal = 80 ∨ id_producto_principal = 88 (producto))'
\echo '   π id_ingrediente, nombre ((π id_ingrediente, id_producto (receta) ÷ preparadas) ⋈ ingrediente)'
\echo

-- SQL no tiene división: un ingrediente entra si no existe una bebida
-- preparada cuya receta no lo lleve (doble NOT EXISTS).
SELECT i.id_ingrediente, i.nombre
  FROM ingrediente i
 WHERE EXISTS (SELECT 1 FROM receta r WHERE r.id_ingrediente = i.id_ingrediente)
   AND NOT EXISTS (
         SELECT 1
           FROM producto p
          WHERE p.id_producto_principal IN (80, 88)
            AND NOT EXISTS (
                  SELECT 1
                    FROM receta r
                   WHERE r.id_producto = p.id_producto
                     AND r.id_ingrediente = i.id_ingrediente))
 ORDER BY i.id_ingrediente;
