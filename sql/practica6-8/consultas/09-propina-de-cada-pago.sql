-- =====================================================================
--  09-propina-de-cada-pago.sql — Reunión theta
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 09. ¿Qué mesero recibió la propina de cada pago y en qué turno trabaja?'
\echo
\echo '   π numero_pago, monto_propina, id_usuario, turno_asignado (pago ⋈ id_mesero_propina = id_usuario mesero)'
\echo

-- Los pagos sin propina tienen id_mesero_propina nulo y no cumplen la condición.
SELECT p.numero_pago, p.monto_propina, m.id_usuario, m.turno_asignado
  FROM pago p
  JOIN mesero m ON p.id_mesero_propina = m.id_usuario
 ORDER BY p.numero_pago;
