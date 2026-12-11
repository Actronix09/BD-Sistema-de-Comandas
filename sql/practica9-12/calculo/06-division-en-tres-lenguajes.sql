-- =====================================================================
--  06-division-en-tres-lenguajes.sql — La división de 6-8 en álgebra, cálculo de tuplas y SQL
--  Prácticas 9, 10, 11 y 12 · Ejercicio 1.3 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de
--  sql/practica6-8/relax/grupo.txt (la deja relax/exportar-grupo.sh).
--  Las líneas con sangría del \echo son la expresión que se pega tal
--  cual en la pestaña TRC de RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 06. ¿Qué ingredientes llevan todas las bebidas preparadas (preparadas y micheladas de 1 L)?'
\echo
\echo '   Álgebra (la de 6-8):'
\echo '   preparadas = π id_producto (σ id_producto_principal = 80 ∨ id_producto_principal = 88 (producto))'
\echo '   π id_ingrediente, nombre ((π id_ingrediente, id_producto (receta) ÷ preparadas) ⋈ ingrediente)'
\echo
\echo '   Cálculo de tuplas:'
\echo '   { i.id_ingrediente, i.nombre | ingrediente(i) and exists r (receta(r) and r.id_ingrediente = i.id_ingrediente) and not exists p (producto(p) and (p.id_producto_principal = 80 or p.id_producto_principal = 88) and not exists s (receta(s) and s.id_producto = p.id_producto and s.id_ingrediente = i.id_ingrediente)) }'
\echo

\echo '-- (a) Álgebra: R ÷ S = π(R) − π((π(R) × S) − R), con los operadores básicos'
WITH preparadas AS (
       SELECT id_producto FROM producto
        WHERE id_producto_principal = 80 OR id_producto_principal = 88),
     r AS (SELECT id_ingrediente, id_producto FROM receta),
     candidatos AS (SELECT id_ingrediente FROM r),
     faltan AS (SELECT id_ingrediente FROM
                  (SELECT c.id_ingrediente, s.id_producto
                     FROM candidatos c CROSS JOIN preparadas s
                    EXCEPT
                   SELECT id_ingrediente, id_producto FROM r) AS x),
     dividido AS (SELECT id_ingrediente FROM candidatos
                  EXCEPT
                  SELECT id_ingrediente FROM faltan)
SELECT i.id_ingrediente, i.nombre
  FROM dividido d JOIN ingrediente i USING (id_ingrediente)
 ORDER BY i.id_ingrediente;

\echo '-- (b) Cálculo de tuplas: el doble NOT EXISTS'
SELECT i.id_ingrediente, i.nombre
  FROM ingrediente i
 WHERE EXISTS (SELECT 1 FROM receta r WHERE r.id_ingrediente = i.id_ingrediente)
   AND NOT EXISTS (
         SELECT 1
           FROM producto p
          WHERE (p.id_producto_principal = 80 OR p.id_producto_principal = 88)
            AND NOT EXISTS (
                  SELECT 1
                    FROM receta s
                   WHERE s.id_producto = p.id_producto
                     AND s.id_ingrediente = i.id_ingrediente))
 ORDER BY i.id_ingrediente;

\echo '-- (c) SQL como lo escribimos en 6-8 (el archivo 13)'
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
