-- =====================================================================
--  25-cuentas-con-propina.sql — Correlacionada: EXISTS
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 25. En el evento 92, ¿qué cuentas tienen al menos un pago con propina?'
\echo

SELECT c.secuencial, c.nombre, c.numero_mesa
  FROM cuenta c
 WHERE c.numero_evento = 92
   AND EXISTS (SELECT 1
                 FROM pago p
                WHERE p.numero_evento = c.numero_evento
                  AND p.secuencial    = c.secuencial
                  AND p.monto_propina IS NOT NULL)
 ORDER BY c.secuencial;
