-- =====================================================================
--  05-productos-sin-pedir.sql — Diferencia
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 05. ¿Qué productos de la muestra nunca se han pedido en una comanda?'
\echo
\echo '   sin_pedir = π id_producto (producto) - π id_producto (comanda)'
\echo '   π id_producto, nombre, categoria (sin_pedir ⋈ producto)'
\echo

SELECT p.id_producto, p.nombre, p.categoria
  FROM (SELECT id_producto FROM producto
        EXCEPT
        SELECT id_producto FROM comanda) AS sin_pedir
  JOIN producto p USING (id_producto)
 ORDER BY p.id_producto;
