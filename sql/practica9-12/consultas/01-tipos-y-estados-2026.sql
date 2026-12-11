-- =====================================================================
--  01-tipos-y-estados-2026.sql — Proyección: DISTINCT y ORDER BY de varias columnas
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 01. ¿Qué combinaciones de tipo y estado de evento hay en 2026?'
\echo

SELECT DISTINCT tipo_evento, estado
  FROM evento
 WHERE fecha_anio = 2026
 ORDER BY tipo_evento, estado DESC;
