-- =====================================================================
--  01-eventos-con-sus-acuerdos.sql — Reunión externa izquierda
--  Prácticas 6, 7 y 8 · Trabajo por integrante · Damas Garnica Adrian
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 1. ¿Qué productos tiene acordados cada evento, incluidos los que no acordaron ninguno?'
\echo
\echo '   π numero_evento, tipo_evento, estado, numero_paquete, id_producto, cantidad_acordada (evento ⟕ acuerdo)'
\echo

SELECT e.numero_evento, e.tipo_evento, e.estado,
       a.numero_paquete, a.id_producto, a.cantidad_acordada
  FROM evento e
  LEFT JOIN acuerdo a USING (numero_evento)
 ORDER BY e.numero_evento, a.id_producto;
