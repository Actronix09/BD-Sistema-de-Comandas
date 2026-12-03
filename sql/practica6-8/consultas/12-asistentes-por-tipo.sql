-- =====================================================================
--  12-asistentes-por-tipo.sql — Agregación con varias funciones
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 12. ¿Cuántos eventos hay de cada tipo, con cuántos asistentes en total y cuál fue el más grande?'
\echo
\echo '   γ tipo_evento; count(*)→eventos, sum(numero_asistentes)→asistentes, max(numero_asistentes)→mayor (evento)'
\echo

SELECT tipo_evento,
       count(*)               AS eventos,
       sum(numero_asistentes) AS asistentes,
       max(numero_asistentes) AS mayor
  FROM evento
 GROUP BY tipo_evento
 ORDER BY eventos DESC, tipo_evento;
