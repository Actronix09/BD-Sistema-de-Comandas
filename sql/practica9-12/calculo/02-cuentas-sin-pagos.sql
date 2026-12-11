-- =====================================================================
--  02-cuentas-sin-pagos.sql — Cálculo de tuplas con ¬∃
--  Prácticas 9, 10, 11 y 12 · Ejercicio 1.1 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de
--  sql/practica6-8/relax/grupo.txt (la deja relax/exportar-grupo.sh).
--  Las líneas con sangría del \echo son la expresión que se pega tal
--  cual en la pestaña TRC de RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 02. ¿Qué cuentas no tienen ningún pago?'
\echo
\echo '   { c.folio, c.nombre, c.estado | cuenta(c) and not exists p (pago(p) and p.numero_evento = c.numero_evento and p.secuencial = c.secuencial) }'
\echo

-- ¬∃ p ... se vuelve NOT EXISTS: no hay ningún pago de esa cuenta.
SELECT c.folio, c.nombre, c.estado
  FROM cuenta c
 WHERE NOT EXISTS (SELECT 1
                     FROM pago p
                    WHERE p.numero_evento = c.numero_evento
                      AND p.secuencial = c.secuencial)
 ORDER BY c.folio;
