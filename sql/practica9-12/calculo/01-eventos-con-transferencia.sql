-- =====================================================================
--  01-eventos-con-transferencia.sql — Cálculo de tuplas con ∃
--  Prácticas 9, 10, 11 y 12 · Ejercicio 1.1 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de
--  sql/practica6-8/relax/grupo.txt (la deja relax/exportar-grupo.sh).
--  Las líneas con sangría del \echo son la expresión que se pega tal
--  cual en la pestaña TRC de RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 01. ¿Qué eventos tuvieron al menos un pago por transferencia?'
\echo
\echo '   { e.numero_evento, e.tipo_evento | evento(e) and exists p (pago(p) and p.numero_evento = e.numero_evento and p.forma_pago = ''transferencia'') }'
\echo

-- ∃ p ... se vuelve EXISTS: basta con que haya un pago así.
SELECT e.numero_evento, e.tipo_evento
  FROM evento e
 WHERE EXISTS (SELECT 1
                 FROM pago p
                WHERE p.numero_evento = e.numero_evento
                  AND p.forma_pago = 'transferencia')
 ORDER BY e.numero_evento;
