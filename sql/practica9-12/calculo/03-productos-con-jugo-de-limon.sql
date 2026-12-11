-- =====================================================================
--  03-productos-con-jugo-de-limon.sql — Cálculo de tuplas con ∃ anidados
--  Prácticas 9, 10, 11 y 12 · Ejercicio 1.1 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de
--  sql/practica6-8/relax/grupo.txt (la deja relax/exportar-grupo.sh).
--  Las líneas con sangría del \echo son la expresión que se pega tal
--  cual en la pestaña TRC de RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 03. ¿Qué productos llevan jugo de limón en su receta?'
\echo
\echo '   { p.id_producto, p.nombre | producto(p) and exists r (receta(r) and r.id_producto = p.id_producto and exists i (ingrediente(i) and i.id_ingrediente = r.id_ingrediente and i.nombre = ''Jugo de limón'')) }'
\echo

-- Un ∃ dentro de otro: EXISTS dentro de EXISTS, cada uno atado a su tabla.
SELECT p.id_producto, p.nombre
  FROM producto p
 WHERE EXISTS (SELECT 1
                 FROM receta r
                WHERE r.id_producto = p.id_producto
                  AND EXISTS (SELECT 1
                                FROM ingrediente i
                               WHERE i.id_ingrediente = r.id_ingrediente
                                 AND i.nombre = 'Jugo de limón'))
 ORDER BY p.id_producto;
