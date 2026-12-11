-- =====================================================================
--  05-pagos-sin-propina.sql — Condiciones: NULL
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 05. ¿Cuántos pagos del evento 92 no llevan propina?'
\echo

SELECT count(*)                                      AS pagos,
       count(*) FILTER (WHERE monto_propina IS NULL) AS con_is_null,
       count(*) FILTER (WHERE monto_propina = NULL)  AS con_igual_null,
       count(*) FILTER (WHERE monto_propina <> 0)    AS con_distinto_de_cero,
       count(*) FILTER (WHERE monto_propina IS NOT NULL) AS con_propina
  FROM pago
 WHERE numero_evento = 92;
