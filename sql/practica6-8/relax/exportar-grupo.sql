-- =====================================================================
--  exportar-grupo.sql — Muestra de la base normalizada para RelaX
--  Prácticas 6, 7 y 8 · Ejercicio 2.1 · Bases de Datos (3CV4)
--
--  1. Copia una muestra de la base al esquema `relax` (borra el anterior).
--     Las consultas del 2.2 corren su SQL sobre ese esquema, así que
--     PostgreSQL y RelaX ven exactamente las mismas filas.
--  2. Revisa que cada clave foránea de la muestra apunte a una fila que
--     también está en la muestra. Si falta una, se detiene con error.
--  3. Escribe en la salida estándar el grupo en el formato de RelaX.
--
--  No se corre directo: lo llama exportar-grupo.sh, que guarda la salida
--  en relax/grupo.txt. No toca las tablas de `public`.
-- =====================================================================

\set ON_ERROR_STOP on
\set QUIET on
SET client_min_messages = warning;

-- ---------------------------------------------------------------------
--  Qué entra en la muestra
-- ---------------------------------------------------------------------
--  Eventos: los cinco finalizados de diciembre de 2025 (177 tiene paquete),
--  el evento en curso (231, con cuentas abiertas y sin pagos) y cuatro
--  programados de diciembre de 2026 (con mesas montadas, acuerdos y anticipos,
--  pero todavía sin cuentas).
\set eventos '171, 176, 177, 178, 179, 180, 231, 236, 237, 240'
--  Cuentas por evento y comandas por cuenta. Solo entran comandas de los
--  productos más pedidos de toda la base, y entre ellas se prefieren las que
--  preparó la persona de bar o cocina que más se repite en la muestra. Así la
--  muestra no trae medio catálogo ni medio personal, y repite productos entre
--  eventos (lo necesita la división del 2.2).
\set cuentas_por_evento 2
\set comandas_por_cuenta 2
\set productos_mas_pedidos 25
--  Mesas de cada evento que no tiene cuentas.
\set mesas_sin_cuenta 1
--  Productos del catálogo que nadie pidió, aparte de los de la muestra. Con 0
--  basta: los acuerdos del evento programado ya traen productos sin pedir.
\set productos_sin_pedir 0
--  Recetas: máximo de renglones.
\set renglones_receta 30

BEGIN;

DROP SCHEMA IF EXISTS relax CASCADE;
CREATE SCHEMA relax;

CREATE TABLE relax.evento AS
SELECT * FROM public.evento WHERE numero_evento IN (:eventos);

-- Las cuentas de cada evento se toman de la misma mesa (la de más cuentas),
-- para que las atienda un solo mesero.
CREATE TABLE relax.cuenta AS
SELECT c.*
  FROM (SELECT c.*, row_number() OVER (PARTITION BY numero_evento
                                        ORDER BY cuentas_en_mesa DESC, numero_mesa, secuencial) AS n
          FROM (SELECT c.*, count(*) OVER (PARTITION BY numero_evento, numero_mesa) AS cuentas_en_mesa
                  FROM public.cuenta c
                 WHERE numero_evento IN (:eventos)) c) c
 WHERE n <= :cuentas_por_evento;
ALTER TABLE relax.cuenta DROP COLUMN n, DROP COLUMN cuentas_en_mesa;

CREATE TABLE relax.comanda AS
WITH popularidad AS (
    SELECT id_producto, count(*) AS veces FROM public.comanda
     GROUP BY id_producto ORDER BY veces DESC, id_producto LIMIT :productos_mas_pedidos
), candidatas AS (
    SELECT c.*, p.veces,
           count(*) OVER (PARTITION BY c.id_bar_cocina) AS veces_preparador
      FROM public.comanda c
      JOIN popularidad p USING (id_producto)
      JOIN relax.cuenta USING (numero_evento, secuencial)
)
SELECT c.*
  FROM (SELECT c.*, row_number() OVER (PARTITION BY numero_evento, secuencial
                                        ORDER BY veces_preparador DESC, veces DESC, id_comanda) AS n
          FROM candidatas c) c
 WHERE n <= :comandas_por_cuenta;
ALTER TABLE relax.comanda DROP COLUMN veces, DROP COLUMN veces_preparador;
ALTER TABLE relax.comanda DROP COLUMN n;

CREATE TABLE relax.pago AS
SELECT p.* FROM public.pago p JOIN relax.cuenta USING (numero_evento, secuencial);

CREATE TABLE relax.anticipo AS
SELECT * FROM public.anticipo WHERE numero_evento IN (:eventos);

CREATE TABLE relax.evento_organizador AS
SELECT * FROM public.evento_organizador WHERE numero_evento IN (:eventos);

-- Las mesas de las cuentas, más unas del evento que todavía no tiene cuentas.
CREATE TABLE relax.mesa AS
SELECT m.*
  FROM public.mesa m
 WHERE (m.numero_evento, m.numero_mesa) IN (SELECT numero_evento, numero_mesa FROM relax.cuenta)
    OR (m.numero_evento NOT IN (SELECT numero_evento FROM relax.cuenta)
        AND m.numero_evento IN (:eventos)
        AND m.numero_mesa <= :mesas_sin_cuenta);

CREATE TABLE relax.acuerdo AS
SELECT * FROM public.acuerdo WHERE numero_evento IN (:eventos);

CREATE TABLE relax.paquete AS
SELECT * FROM public.paquete WHERE numero_paquete IN (SELECT numero_paquete FROM relax.acuerdo);

-- Productos: los pedidos, los acordados, el principal de cada variante y
-- algunos que nadie pidió.
CREATE TABLE relax.producto AS
WITH usados AS (
    SELECT id_producto FROM relax.comanda
    UNION SELECT id_producto FROM relax.acuerdo
), con_principal AS (
    SELECT id_producto FROM usados
    UNION
    SELECT p.id_producto_principal FROM public.producto p
     WHERE p.id_producto IN (SELECT id_producto FROM usados) AND p.id_producto_principal IS NOT NULL
), sin_pedir AS (
    SELECT p.id_producto FROM public.producto p
     WHERE p.id_producto NOT IN (SELECT id_producto FROM con_principal)
       AND p.id_producto_principal IS NULL
     ORDER BY p.id_producto
     LIMIT :productos_sin_pedir
)
SELECT * FROM public.producto
 WHERE id_producto IN (SELECT id_producto FROM con_principal UNION SELECT id_producto FROM sin_pedir);

-- Del contenido base de los paquetes, solo los productos que ya están en la muestra.
CREATE TABLE relax.paquete_producto AS
SELECT * FROM public.paquete_producto
 WHERE numero_paquete IN (SELECT numero_paquete FROM relax.paquete)
   AND id_producto IN (SELECT id_producto FROM relax.producto);

-- Recetas completas (nunca a medias) de los productos más pedidos de la
-- muestra, hasta juntar el máximo de renglones.
CREATE TABLE relax.receta AS
WITH orden AS (
    SELECT p.id_producto, row_number() OVER (ORDER BY count(c.id_comanda) DESC, p.id_producto) AS lugar
      FROM relax.producto p
      LEFT JOIN relax.comanda c USING (id_producto)
     GROUP BY p.id_producto
), acumulado AS (
    SELECT r.*, sum(count(*)) OVER (ORDER BY o.lugar) AS hasta_aqui
      FROM public.receta r
      JOIN orden o USING (id_producto)
     GROUP BY r.id_producto, r.id_ingrediente, r.cantidad_por_porcion, o.lugar
)
SELECT id_producto, id_ingrediente, cantidad_por_porcion
  FROM public.receta
 WHERE id_producto IN (SELECT id_producto FROM acumulado WHERE hasta_aqui <= :renglones_receta);

CREATE TABLE relax.ingrediente AS
SELECT * FROM public.ingrediente WHERE id_ingrediente IN (SELECT id_ingrediente FROM relax.receta);

-- Personal: el que aparece en la muestra. La contraseña no se exporta.
CREATE TABLE relax.usuario AS
WITH ids AS (
    SELECT id_mesero AS id FROM relax.mesa
    UNION SELECT id_mesero FROM relax.comanda
    UNION SELECT id_bar_cocina FROM relax.comanda
    UNION SELECT id_cajero_cancela FROM relax.comanda
    UNION SELECT id_cajero FROM relax.pago
    UNION SELECT id_mesero_propina FROM relax.pago
)
SELECT * FROM public.usuario WHERE id_usuario IN (SELECT id FROM ids WHERE id IS NOT NULL);
ALTER TABLE relax.usuario DROP COLUMN contrasena_hash;

CREATE TABLE relax.mesero AS
SELECT * FROM public.mesero WHERE id_usuario IN (SELECT id_usuario FROM relax.usuario);
CREATE TABLE relax.bar_cocina AS
SELECT * FROM public.bar_cocina WHERE id_usuario IN (SELECT id_usuario FROM relax.usuario);
CREATE TABLE relax.cajero_admin AS
SELECT * FROM public.cajero_admin WHERE id_usuario IN (SELECT id_usuario FROM relax.usuario);
CREATE TABLE relax.estacion AS
SELECT * FROM public.estacion;

-- ---------------------------------------------------------------------
--  Integridad de la muestra: cada clave foránea de `public` entre dos
--  tablas de la muestra se revisa sobre las copias. El aviso sale por la
--  salida de errores, no en el grupo.
-- ---------------------------------------------------------------------
SET client_min_messages = notice;
DO $$
DECLARE
    fk          RECORD;
    v_huerfanas BIGINT;
    v_revisadas INT := 0;
BEGIN
    FOR fk IN
        SELECT c.conname,
               c.conrelid::regclass::text  AS hija,
               c.confrelid::regclass::text AS padre,
               (SELECT string_agg(format('h.%I = p.%I', a.attname, b.attname), ' AND ')
                  FROM unnest(c.conkey, c.confkey) AS k (hc, pc)
                  JOIN pg_attribute a ON a.attrelid = c.conrelid  AND a.attnum = k.hc
                  JOIN pg_attribute b ON b.attrelid = c.confrelid AND b.attnum = k.pc) AS igual,
               (SELECT string_agg(format('h.%I IS NOT NULL', a.attname), ' AND ')
                  FROM unnest(c.conkey) AS k (hc)
                  JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.hc) AS no_nula
          FROM pg_constraint c
         WHERE c.contype = 'f'
           AND c.connamespace = 'public'::regnamespace
         ORDER BY c.conname
    LOOP
        IF to_regclass('relax.' || fk.hija) IS NULL OR to_regclass('relax.' || fk.padre) IS NULL THEN
            CONTINUE;
        END IF;
        -- La columna `rol` de los subtipos no se revisa por separado: viaja con id_usuario.
        EXECUTE format('SELECT count(*) FROM relax.%I h WHERE %s AND NOT EXISTS (SELECT 1 FROM relax.%I p WHERE %s)',
                       fk.hija, fk.no_nula, fk.padre, fk.igual)
           INTO v_huerfanas;
        IF v_huerfanas > 0 THEN
            RAISE EXCEPTION 'la muestra rompe %: % filas de % sin su fila en %',
                            fk.conname, v_huerfanas, fk.hija, fk.padre;
        END IF;
        v_revisadas := v_revisadas + 1;
    END LOOP;
    RAISE NOTICE 'integridad de la muestra: % claves foráneas revisadas', v_revisadas;
END;
$$;

COMMIT;

-- ---------------------------------------------------------------------
--  El grupo en el formato de RelaX
-- ---------------------------------------------------------------------
--  Tipos: los números son `number`, las fechas `date` y todo lo demás
--  `string`. Las fechas con hora se escriben en la hora del salón
--  ('2025-12-11 21:54') y las horas solas como '21:54:00'. NULL se escribe `null`. Una comilla simple
--  dentro de un texto se cambia por ’, porque RelaX la tomaría como fin de cadena.
CREATE FUNCTION pg_temp.relacion(p_tabla TEXT) RETURNS TEXT
LANGUAGE plpgsql AS $$
DECLARE
    v_cabecera TEXT;
    v_filas    TEXT;
    v_tipos    JSONB;
BEGIN
    SELECT string_agg(format('%s:%s', column_name,
                             CASE WHEN data_type IN ('integer', 'smallint', 'bigint', 'numeric') THEN 'number'
                                  WHEN data_type = 'date' THEN 'date'
                                  ELSE 'string' END), ', ' ORDER BY ordinal_position),
           jsonb_object_agg(column_name, data_type)
      INTO v_cabecera, v_tipos
      FROM information_schema.columns
     WHERE table_schema = 'relax' AND table_name = p_tabla;

    EXECUTE format($q$
        SELECT string_agg('  ' || (
                   SELECT string_agg(
                              CASE WHEN j.value::text = 'null' THEN 'null'
                                   WHEN $1 ->> j.key IN ('integer', 'smallint', 'bigint', 'numeric', 'date') THEN j.value #>> '{}'
                                   WHEN $1 ->> j.key = 'timestamp with time zone'
                                       THEN '''' || to_char((j.value #>> '{}')::timestamptz AT TIME ZONE 'America/Mexico_City',
                                                            'YYYY-MM-DD HH24:MI') || ''''
                                   ELSE '''' || replace(j.value #>> '{}', '''', '’') || ''''
                              END, ', ')
                     FROM json_each(row_to_json(r)) AS j), E'\n' ORDER BY r)
          FROM relax.%I r $q$, p_tabla)
      USING v_tipos
      INTO v_filas;

    RETURN format(E'%s = {\n  %s\n%s\n}\n', p_tabla, v_cabecera, coalesce(v_filas, ''));
END;
$$;

\pset tuples_only on
\pset format unaligned
SELECT format(E'group: Sistema de Comandas\ndescription[[ Muestra de la base normalizada del Sistema de Comandas (Prácticas 6, 7 y 8).\nEventos %s. Generada por sql/practica6-8/relax/exportar-grupo.sh el %s; no se edita a mano. ]]\n',
              :'eventos', to_char(now() AT TIME ZONE 'America/Mexico_City', 'YYYY-MM-DD'))
       || E'\n'
       || string_agg(pg_temp.relacion(t), E'\n' ORDER BY n)
  FROM unnest(ARRAY['evento', 'evento_organizador', 'anticipo', 'mesa', 'cuenta',
                    'usuario', 'mesero', 'bar_cocina', 'cajero_admin', 'estacion',
                    'producto', 'ingrediente', 'receta', 'paquete', 'paquete_producto', 'acuerdo',
                    'comanda', 'pago']) WITH ORDINALITY AS x (t, n);
