-- =====================================================================
--  10-cuentas-con-sus-pagos.sql — Reunión externa izquierda
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 10. ¿Qué pagos tiene cada cuenta, incluidas las que todavía no tienen ninguno?'
\echo
\echo '   π folio, estado, numero_pago, monto (cuenta ⟕ pago)'
\echo

SELECT c.folio, c.estado, p.numero_pago, p.monto
  FROM cuenta c
  LEFT JOIN pago p USING (numero_evento, secuencial)
 ORDER BY c.folio, p.numero_pago;
