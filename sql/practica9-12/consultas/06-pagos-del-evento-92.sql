-- =====================================================================
--  06-pagos-del-evento-92.sql — Funciones agregadas y nulos
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 06. ¿Cuánto se cobró en el evento 92 y cuánto de eso fue propina?'
\echo

SELECT count(*)                                     AS pagos,
       count(monto_propina)                         AS pagos_con_propina,
       sum(monto)                                   AS cobrado,
       sum(monto_propina)                           AS propinas,
       avg(monto_propina)                           AS promedio_ignorando_nulos,
       avg(COALESCE(monto_propina, 0))              AS promedio_nulo_como_cero,
       min(monto_propina)                           AS propina_minima,
       max(monto_propina)                           AS propina_maxima
  FROM pago
 WHERE numero_evento = 92;
