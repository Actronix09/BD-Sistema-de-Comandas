-- =====================================================================
--  01-eventos-con-sus-comandas.sql — Reunión externa izquierda
--  Prácticas 6, 7 y 8 · Trabajo por integrante · Damas Garnica Adrian
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt.
--  Las líneas con sangría del \echo son la expresión que se pega tal cual
--  en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== I1. ¿Qué comandas se levantaron en cada evento, incluidos los que todavía no tienen ninguna?'
\echo
\echo '   π numero_evento, tipo_evento (evento) ⟕ π id_comanda, numero_evento, id_producto (comanda)'
\echo

-- Se proyecta antes de reunir porque evento y comanda comparten la
-- columna estado: la reunión natural compararía también ese atributo.
SELECT e.numero_evento, e.tipo_evento, c.id_comanda, c.id_producto
  FROM evento e
  LEFT JOIN comanda c ON c.numero_evento = e.numero_evento
 ORDER BY e.numero_evento, c.id_comanda;
