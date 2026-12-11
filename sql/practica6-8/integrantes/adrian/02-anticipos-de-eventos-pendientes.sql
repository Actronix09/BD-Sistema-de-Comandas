-- =====================================================================
--  02-anticipos-de-eventos-pendientes.sql — Agrupación y reunión natural
--  Prácticas 6, 7 y 8 · Trabajo por integrante · Damas Garnica Adrian
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 2. ¿Cuántos anticipos y cuánto dinero han dejado los eventos que todavía no terminan?'
\echo
\echo '   anticipado = γ numero_evento; count(*)→anticipos, sum(monto)→total (anticipo)'
\echo '   π numero_evento, tipo_evento, estado, anticipos, total (σ estado <> ''finalizado'' (evento) ⋈ anticipado)'
\echo

SELECT e.numero_evento, e.tipo_evento, e.estado,
       count(*) AS anticipos, sum(a.monto) AS total
  FROM evento e
  JOIN anticipo a USING (numero_evento)
 WHERE e.estado <> 'finalizado'
 GROUP BY e.numero_evento, e.tipo_evento, e.estado
 ORDER BY e.numero_evento;
