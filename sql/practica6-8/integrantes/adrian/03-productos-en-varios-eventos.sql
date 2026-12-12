-- =====================================================================
--  03-productos-en-varios-eventos.sql — Agrupación con filtro
--  Prácticas 6, 7 y 8 · Trabajo por integrante · Damas Garnica Adrian
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt.
--  Las líneas con sangría del \echo son la expresión que se pega tal cual
--  en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== I3. ¿Qué productos se pidieron en más de un evento?'
\echo
\echo '   pedidos = π id_producto, numero_evento (comanda)'
\echo '   veces = γ id_producto; count(*)→eventos (pedidos)'
\echo '   π id_producto, nombre, eventos (σ eventos > 1 (veces) ⋈ producto)'
\echo

-- La proyección quita las parejas repetidas (un producto pedido dos
-- veces en el mismo evento cuenta una sola vez); en SQL eso es DISTINCT.
SELECT p.id_producto, p.nombre, count(DISTINCT c.numero_evento) AS eventos
  FROM comanda c
  JOIN producto p ON p.id_producto = c.id_producto
 GROUP BY p.id_producto, p.nombre
HAVING count(DISTINCT c.numero_evento) > 1
 ORDER BY p.id_producto;
