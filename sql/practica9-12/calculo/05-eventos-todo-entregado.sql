-- =====================================================================
--  05-eventos-todo-entregado.sql — Cálculo de tuplas con ∀ (como ¬∃¬)
--  Prácticas 9, 10, 11 y 12 · Ejercicio 1.1 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de
--  sql/practica6-8/relax/grupo.txt (la deja relax/exportar-grupo.sh).
--  Las líneas con sangría del \echo son la expresión que se pega tal
--  cual en la pestaña TRC de RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 05. ¿Qué eventos tienen comandas y todas están entregadas?'
\echo
\echo '   { e.numero_evento, e.tipo_evento | evento(e) and exists c (comanda(c) and c.numero_evento = e.numero_evento) and not exists d (comanda(d) and d.numero_evento = e.numero_evento and not (d.estado = ''entregada'')) }'
\echo

-- «Todas entregadas» = no existe una comanda que no lo esté. El primer
-- EXISTS evita que un evento sin comandas pase por vacuidad.
SELECT e.numero_evento, e.tipo_evento
  FROM evento e
 WHERE EXISTS (SELECT 1
                 FROM comanda c
                WHERE c.numero_evento = e.numero_evento)
   AND NOT EXISTS (SELECT 1
                     FROM comanda d
                    WHERE d.numero_evento = e.numero_evento
                      AND NOT (d.estado = 'entregada'))
 ORDER BY e.numero_evento;
