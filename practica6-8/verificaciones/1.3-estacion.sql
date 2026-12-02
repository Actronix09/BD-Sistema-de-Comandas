-- =====================================================================
--  1.3-estacion.sql — bar_cocina antes y después de la migración 004
--  Prácticas 6, 7 y 8 · Ejercicio 1.3 · Bases de Datos (3CV4)
--
--  Solo lee. Se corre dos veces sobre una copia de la base poblada
--  (comandas_normalizada, copia de comandas_carga): antes y después de
--  aplicar sql/migraciones/004-estacion.sql. Detecta solo en qué estado está.
--
--      docker exec -i practica1-postgres psql -X -U pg-practica1 \
--          -d comandas_normalizada -f - < practica6-8/verificaciones/1.3-estacion.sql
--
--  La salida de la secuencia completa está en
--  practica6-8/evidencias/1.3-migracion-004.txt.
-- =====================================================================

\pset footer off

SELECT to_regclass('public.estacion') IS NOT NULL AS migrada \gset

\if :migrada
\echo '== Después de la 004'
\echo '-- columnas de bar_cocina'
SELECT column_name AS columna
  FROM information_schema.columns
 WHERE table_schema = 'public' AND table_name = 'bar_cocina'
 ORDER BY ordinal_position;

\echo '-- estacion: una fila por estación'
SELECT estacion, estado FROM estacion ORDER BY estacion;

\echo '-- reunión sin pérdida: bar_cocina ⋈ estacion tiene las mismas filas que bar_cocina'
SELECT (SELECT count(*) FROM bar_cocina) AS personas,
       (SELECT count(*) FROM bar_cocina b JOIN estacion e ON e.estacion = b.estacion_asignada) AS filas_de_la_reunion;

\echo '-- personas por estación'
SELECT estacion_asignada, count(*) AS personas
  FROM bar_cocina
 GROUP BY estacion_asignada
 ORDER BY estacion_asignada;

\echo '-- las comandas siguen apuntando a su estación'
SELECT count(*) AS comandas_preparadas,
       count(*) FILTER (WHERE b.id_usuario IS NULL) AS sin_persona
  FROM comanda c
  LEFT JOIN bar_cocina b ON b.id_usuario = c.id_bar_cocina
 WHERE c.id_bar_cocina IS NOT NULL;
\else
\echo '== Antes de la 004'
\echo '-- bar_cocina guarda un estado por persona'
SELECT estacion_asignada, estado, count(*) AS personas
  FROM bar_cocina
 GROUP BY estacion_asignada, estado
 ORDER BY estacion_asignada, estado;

SELECT count(*) AS personas FROM bar_cocina;

\echo '-- comandas preparadas por una persona de bar_cocina'
SELECT count(*) AS comandas_preparadas,
       count(*) FILTER (WHERE b.id_usuario IS NULL) AS sin_persona
  FROM comanda c
  LEFT JOIN bar_cocina b ON b.id_usuario = c.id_bar_cocina
 WHERE c.id_bar_cocina IS NOT NULL;
\endif
