-- =====================================================================
--  30-pagos-acumulados-del-evento.sql — Analítica: función de ventana con acumulado
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 30. En el evento 173, ¿cuánto llevaba cobrado el salón después de cada pago?'
\echo

SELECT numero_pago, secuencial, monto,
       sum(monto) OVER (ORDER BY numero_pago) AS acumulado
  FROM pago
 WHERE numero_evento = 173
 ORDER BY numero_pago;
