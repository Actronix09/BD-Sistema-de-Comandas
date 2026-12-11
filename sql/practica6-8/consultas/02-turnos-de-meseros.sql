-- =====================================================================
--  02-turnos-de-meseros.sql — Proyección sin repetidos
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 02. ¿En qué turnos trabajan los meseros?'
\echo
\echo '   π turno_asignado (mesero)'
\echo

-- La proyección del álgebra devuelve un conjunto; en SQL hace falta DISTINCT.
SELECT DISTINCT turno_asignado
  FROM mesero
 ORDER BY turno_asignado;
