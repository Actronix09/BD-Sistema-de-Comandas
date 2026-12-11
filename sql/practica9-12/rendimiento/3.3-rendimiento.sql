-- =====================================================================
--  3.3-rendimiento.sql — Plan de ejecución antes y después de un índice
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.3 · Bases de Datos (3CV4)
--
--  Se puede repetir: borra lo que crea al empezar. Corre sobre una copia
--  de la base de comandas ya poblada (usa evento, producto y mesero):
--      psql -a -X -v ON_ERROR_STOP=1 -d <base> -f 3.3-rendimiento.sql
--  No toca las tablas del sistema; todo vive en comanda_masiva e
--  ins_prueba, y las funciones auxiliares se borran al final.
-- =====================================================================
\set ON_ERROR_STOP on
\pset pager off
SELECT version();

-- ---------------------------------------------------------------------
--  0. Limpieza para poder repetir el script
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS comanda_masiva;
DROP TABLE IF EXISTS ins_prueba;
DROP TABLE IF EXISTS medicion;
DROP FUNCTION IF EXISTS medir_plan(text, integer);
DROP FUNCTION IF EXISTS medir_insercion(boolean, integer);

-- ---------------------------------------------------------------------
--  1. La tabla de 300,000 comandas
--     Misma forma que comanda (sin disparadores ni claves foráneas, para
--     poder cargarla de golpe). Eventos, meseros y productos son los
--     reales: cada comanda toma uno al azar y cobra el precio del
--     producto. La semilla fija deja la tabla igual en cada corrida.
-- ---------------------------------------------------------------------
CREATE TABLE comanda_masiva (
    id_comanda      INTEGER      NOT NULL,
    fecha_hora      TIMESTAMPTZ  NOT NULL,
    precio_cobrado  dinero       NOT NULL,
    estado          VARCHAR(14)  NOT NULL,
    numero_evento   INTEGER      NOT NULL,
    id_mesero       INTEGER      NOT NULL,
    id_producto     INTEGER      NOT NULL,
    tipo_cobro      VARCHAR(9)   NOT NULL DEFAULT 'normal',
    CONSTRAINT pk_comanda_masiva PRIMARY KEY (id_comanda)
);

SELECT setseed(0.42);

INSERT INTO comanda_masiva
       (id_comanda, fecha_hora, precio_cobrado, estado, numero_evento, id_mesero, id_producto)
WITH
eventos   AS (SELECT row_number() OVER (ORDER BY numero_evento) AS n, numero_evento, fecha FROM evento),
productos AS (SELECT row_number() OVER (ORDER BY id_producto)   AS n, id_producto, precio  FROM producto),
meseros   AS (SELECT row_number() OVER (ORDER BY id_usuario)    AS n, id_usuario           FROM mesero),
azar AS MATERIALIZED (
    SELECT g,
           1 + floor(random() * (SELECT count(*) FROM eventos))::int   AS ne,
           1 + floor(random() * (SELECT count(*) FROM productos))::int AS np,
           1 + floor(random() * (SELECT count(*) FROM meseros))::int   AS nm,
           random() AS r_estado,
           random() AS r_hora
      FROM generate_series(1, 300000) AS g
)
SELECT a.g,
       (e.fecha + time '18:00') AT TIME ZONE 'America/Mexico_City'
           + a.r_hora * interval '8 hours',
       p.precio,
       CASE WHEN a.r_estado < 0.95 THEN 'entregada' ELSE 'cancelada' END,
       e.numero_evento,
       m.id_usuario,
       p.id_producto
  FROM azar a
  JOIN eventos   e ON e.n = a.ne
  JOIN productos p ON p.n = a.np
  JOIN meseros   m ON m.n = a.nm;

ANALYZE comanda_masiva;

\echo
\echo '== Renglones y tamaño de la tabla (sin índice propio, solo la llave primaria)'
SELECT count(*) AS renglones,
       count(DISTINCT id_producto) AS productos_distintos,
       pg_size_pretty(pg_relation_size('comanda_masiva')) AS tabla
  FROM comanda_masiva;
SELECT pg_size_pretty(pg_relation_size('pk_comanda_masiva')) AS llave_primaria;

-- ---------------------------------------------------------------------
--  2. Funciones para medir: repiten EXPLAIN (ANALYZE) n veces y regresan
--     la mediana del «Execution Time». Así una sola corrida con la caché
--     fría no decide el resultado.
-- ---------------------------------------------------------------------
CREATE FUNCTION medir_plan(q text, n integer DEFAULT 9) RETURNS numeric
LANGUAGE plpgsql AS $$
DECLARE
    j  json;
    t  numeric[] := '{}';
BEGIN
    FOR i IN 1..n LOOP
        EXECUTE 'EXPLAIN (ANALYZE, FORMAT JSON) ' || q INTO j;
        t := t || (j->0->>'Execution Time')::numeric;
    END LOOP;
    RETURN (SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY x) FROM unnest(t) AS x);
END;
$$;

-- Inserta 100,000 renglones de comanda_masiva en ins_prueba, n veces
-- (vaciándola entre una y otra), con o sin el índice por producto.
CREATE FUNCTION medir_insercion(con_indice boolean, n integer DEFAULT 5) RETURNS numeric
LANGUAGE plpgsql AS $$
DECLARE
    t   numeric[] := '{}';
    t0  timestamptz;
BEGIN
    DROP TABLE IF EXISTS ins_prueba;
    CREATE TABLE ins_prueba (LIKE comanda_masiva INCLUDING DEFAULTS);
    ALTER TABLE ins_prueba ADD CONSTRAINT pk_ins_prueba PRIMARY KEY (id_comanda);
    IF con_indice THEN
        CREATE INDEX ix_ins_prueba_producto ON ins_prueba (id_producto);
    END IF;
    FOR i IN 1..n LOOP
        TRUNCATE ins_prueba;
        t0 := clock_timestamp();
        INSERT INTO ins_prueba SELECT * FROM comanda_masiva WHERE id_comanda <= 100000;
        t := t || (extract(epoch FROM clock_timestamp() - t0) * 1000)::numeric;
    END LOOP;
    DROP TABLE ins_prueba;
    RETURN (SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY x) FROM unnest(t) AS x);
END;
$$;

CREATE TABLE medicion (
    etapa     TEXT,
    consulta  TEXT,
    ms        NUMERIC(10,3)
);

-- ---------------------------------------------------------------------
--  3. La consulta con filtro: ¿cuántas comandas tuvo un producto y
--     cuánto se cobró por él? (id_producto = 57 es un producto del
--     catálogo real; cada producto tiene cerca de 0.5 % de los renglones.)
-- ---------------------------------------------------------------------
\echo
\echo '== 3.1 Plan ANTES del índice (ANALYZE ya corrió arriba)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS comandas, sum(precio_cobrado) AS cobrado
  FROM comanda_masiva
 WHERE id_producto = 57;

INSERT INTO medicion
SELECT 'antes', 'Q1 id_producto = 57',
       medir_plan('SELECT count(*), sum(precio_cobrado) FROM comanda_masiva WHERE id_producto = 57');

-- ---------------------------------------------------------------------
--  4. El índice, ANALYZE y el mismo plan
-- ---------------------------------------------------------------------
\echo
\echo '== 4.1 Crear el índice y actualizar estadísticas'
CREATE INDEX ix_comanda_masiva_producto ON comanda_masiva (id_producto);
ANALYZE comanda_masiva;

\echo
\echo '== 4.2 Plan DESPUÉS del índice'
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS comandas, sum(precio_cobrado) AS cobrado
  FROM comanda_masiva
 WHERE id_producto = 57;

INSERT INTO medicion
SELECT 'después', 'Q1 id_producto = 57',
       medir_plan('SELECT count(*), sum(precio_cobrado) FROM comanda_masiva WHERE id_producto = 57');

-- ---------------------------------------------------------------------
--  5. Consultas que NO aprovechan el índice
--     5.1 función sobre la columna: id_producto::text = '57'
--     5.2 poca selectividad: casi todos los renglones cumplen el filtro
-- ---------------------------------------------------------------------
\echo
\echo '== 5.1 Función sobre la columna indexada (no es sargable)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS comandas, sum(precio_cobrado) AS cobrado
  FROM comanda_masiva
 WHERE id_producto::text = '57';

INSERT INTO medicion
SELECT 'después', 'Q2 id_producto::text = ''57''',
       medir_plan('SELECT count(*), sum(precio_cobrado) FROM comanda_masiva WHERE id_producto::text = ''57''');

\echo
\echo '== 5.2 Poca selectividad: id_producto <> 57 (casi toda la tabla)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS comandas, sum(precio_cobrado) AS cobrado
  FROM comanda_masiva
 WHERE id_producto <> 57;

INSERT INTO medicion
SELECT 'después', 'Q3 id_producto <> 57',
       medir_plan('SELECT count(*), sum(precio_cobrado) FROM comanda_masiva WHERE id_producto <> 57');

\echo
\echo '== 5.3 Mismo filtro de 5.1, pero escrito sin función (sí usa el índice)'
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS comandas, sum(precio_cobrado) AS cobrado
  FROM comanda_masiva
 WHERE id_producto = '57'::int;

-- ---------------------------------------------------------------------
--  6. El costo del índice
-- ---------------------------------------------------------------------
\echo
\echo '== 6.1 Tamaños'
SELECT pg_size_pretty(pg_relation_size('comanda_masiva'))           AS tabla,
       pg_size_pretty(pg_relation_size('pk_comanda_masiva'))        AS llave_primaria,
       pg_size_pretty(pg_relation_size('ix_comanda_masiva_producto')) AS indice_producto,
       pg_relation_size('ix_comanda_masiva_producto')               AS indice_bytes,
       round(100.0 * pg_relation_size('ix_comanda_masiva_producto')
                   / pg_relation_size('comanda_masiva'), 1)         AS indice_pct_de_la_tabla;

\echo
\echo '== 6.2 INSERT de 100,000 renglones (mediana de 5 corridas, en ms)'
INSERT INTO medicion SELECT 'insert', 'sin índice por producto', medir_insercion(false, 5);
INSERT INTO medicion SELECT 'insert', 'con índice por producto', medir_insercion(true, 5);

-- ---------------------------------------------------------------------
--  7. Resumen
-- ---------------------------------------------------------------------
\echo
\echo '== 7. Medianas (ms)'
SELECT etapa, consulta, ms FROM medicion ORDER BY ctid;

SELECT round(a.ms / d.ms, 1) AS veces_mas_rapida
  FROM medicion a, medicion d
 WHERE a.etapa = 'antes' AND d.etapa = 'después' AND d.consulta = a.consulta;

SELECT round(c.ms / s.ms, 2) AS veces_mas_lento_el_insert
  FROM medicion c, medicion s
 WHERE c.consulta = 'con índice por producto' AND s.consulta = 'sin índice por producto';

-- ---------------------------------------------------------------------
--  8. Limpieza (se deja comanda_masiva para poder inspeccionarla)
-- ---------------------------------------------------------------------
DROP FUNCTION medir_plan(text, integer);
DROP FUNCTION medir_insercion(boolean, integer);
