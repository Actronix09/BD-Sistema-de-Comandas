-- =====================================================================
--  04-eventos-fin-de-2026.sql — Condiciones: BETWEEN e IN
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 04. ¿Qué bodas, XV años y bailes caen entre el 1 de noviembre y el 31 de diciembre de 2026?'
\echo

SELECT numero_evento, fecha, tipo_evento, estado, numero_asistentes
  FROM evento
 WHERE fecha BETWEEN '2026-11-01' AND '2026-12-31'
   AND tipo_evento IN ('Boda', 'XV años', 'Baile')
 ORDER BY fecha;
