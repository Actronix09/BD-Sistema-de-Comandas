-- =====================================================================
--  02-nombres-de-cuenta.sql — Proyección: duplicados y orden
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 02. ¿Qué nombres de cuenta se usaron en los eventos 92 y 173?'
\echo

SELECT DISTINCT nombre
  FROM cuenta
 WHERE numero_evento IN (92, 173)
 ORDER BY nombre;
