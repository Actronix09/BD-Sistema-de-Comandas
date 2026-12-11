-- =====================================================================
--  42-disparadores.sql — Pruebas del ejercicio 4.2 (tres disparadores)
--  Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)
--
--  Corre contra la base del Sistema de Comandas con las migraciones hasta
--  007-auditoria aplicadas. Todo va dentro de una transacción que se revierte,
--  así que no cambia ningún dato y se puede repetir. Cada comprobación lanza un
--  error si el resultado no es el esperado; al final se miden las cargas de
--  cien mil filas (los tiempos son informativos y no hacen fallar la prueba).
--
--    A. tg_pago_saldo      BEFORE  INSERT en pago        (rechaza)
--    B. tg_producto_auditoria AFTER INSERT/UPDATE/DELETE en producto (audita)
--    C. tg_comanda_stock   AFTER   INSERT/UPDATE de estado en comanda (derivado)
-- =====================================================================

\set ON_ERROR_STOP on
\pset pager off
\timing off

BEGIN;

-- Ayudas temporales (desaparecen con el ROLLBACK).
-- exigir: lanza un error si la condición no se cumple; si se cumple, devuelve "ok".
CREATE FUNCTION pg_temp.exigir(p_condicion BOOLEAN, p_mensaje TEXT) RETURNS TEXT LANGUAGE plpgsql AS $$
BEGIN
    IF p_condicion IS NOT TRUE THEN
        RAISE EXCEPTION 'FALLA: %', p_mensaje;
    END IF;
    RETURN 'ok  ' || p_mensaje;
END;
$$;
-- rechazado: ejecuta la sentencia y devuelve el mensaje con que el gestor la
-- rechazó por una regla (check_violation); si la acepta, lanza un error.
CREATE FUNCTION pg_temp.rechazado(p_sql TEXT) RETURNS TEXT LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RAISE EXCEPTION 'FALLA: se aceptó una sentencia que debía rechazarse: %', p_sql;
EXCEPTION WHEN check_violation THEN
    RETURN 'ok  rechazada: ' || SQLERRM;
END;
$$;

-- Elige la cuenta abierta con saldo, un cajero y un mesero.
SELECT numero_evento AS ev, secuencial AS sec, saldo AS saldo_cuenta
  FROM v_cuenta WHERE estado = 'abierta' AND saldo > 1 ORDER BY saldo DESC LIMIT 1 \gset
SELECT id_usuario AS cajero FROM cajero_admin ORDER BY id_usuario LIMIT 1 \gset

\echo
\echo '#####  A. tg_pago_saldo (BEFORE INSERT en pago): el pago no puede pasar del saldo'
\echo '--- Cuenta elegida (evento, secuencial, saldo)'
SELECT numero_evento, secuencial, saldo FROM v_cuenta WHERE numero_evento = :ev AND secuencial = :sec;

\echo '--- A1. Debe actuar: un pago de saldo + 1 se rechaza y no deja ninguna fila'
SELECT count(*) AS pagos_antes FROM pago WHERE numero_evento = :ev AND secuencial = :sec \gset
SELECT pg_temp.rechazado(format('INSERT INTO pago (monto, forma_pago, numero_evento, secuencial, id_cajero) VALUES (%s, ''efectivo'', %s, %s, %s)',
                                 :saldo_cuenta + 1, :ev, :sec, :cajero)) AS resultado;
SELECT pg_temp.exigir((SELECT count(*) FROM pago WHERE numero_evento = :ev AND secuencial = :sec) = :pagos_antes, 'el pago rechazado no dejó ninguna fila') AS resultado;

\echo '--- A2. No debe actuar: un pago de la mitad del saldo se acepta y baja el saldo'
INSERT INTO pago (monto, forma_pago, numero_evento, secuencial, id_cajero)
VALUES (round(:saldo_cuenta / 2, 2), 'efectivo', :ev, :sec, :cajero);
SELECT numero_evento, secuencial, total_pagado, saldo FROM v_cuenta WHERE numero_evento = :ev AND secuencial = :sec;
SELECT pg_temp.exigir((SELECT saldo FROM v_cuenta WHERE numero_evento = :ev AND secuencial = :sec) = :saldo_cuenta - round(:saldo_cuenta / 2, 2),
                      'el pago válido se aceptó y el saldo bajó lo que se pagó') AS resultado;

\echo
\echo '#####  B. tg_producto_auditoria (AFTER ... en producto): quién cambió qué y cuándo'
SELECT count(*) AS bitacora_antes FROM bitacora \gset
SELECT id_producto AS prod, nombre AS prod_nombre, precio AS prod_precio FROM producto ORDER BY id_producto LIMIT 1 \gset

\echo '--- B1. Debe actuar: cambiar el precio de un producto, declarando el usuario de la aplicación'
SET app.usuario = 'adminDemo';
UPDATE producto SET precio = precio + 10 WHERE id_producto = :prod;
RESET app.usuario;
SELECT operacion, tabla, clave, antes, despues, usuario_app, usuario_bd = session_user AS usuario_bd_es_la_conexion
  FROM bitacora ORDER BY id_bitacora DESC LIMIT 1;
SELECT pg_temp.exigir(operacion = 'UPDATE' AND tabla = 'producto' AND usuario_app = 'adminDemo' AND usuario_bd = session_user
                      AND clave = jsonb_build_object('id_producto', :prod)
                      AND antes = jsonb_build_object('precio', :prod_precio)
                      AND despues = jsonb_build_object('precio', :prod_precio + 10),
                      'la bitácora guardó quién, qué y los valores antes y después') AS resultado
  FROM bitacora ORDER BY id_bitacora DESC LIMIT 1;

\echo '--- B2. No debe actuar: un UPDATE que deja los mismos valores no escribe en la bitácora'
SELECT count(*) AS n FROM bitacora \gset
UPDATE producto SET precio = precio WHERE id_producto = :prod;
SELECT count(*) = :n AS bitacora_igual FROM bitacora;

\echo '--- B3. No debe actuar: cambiar otra tabla (un ingrediente) no escribe en la bitácora'
UPDATE ingrediente SET stock_minimo = stock_minimo WHERE id_ingrediente = (SELECT min(id_ingrediente) FROM ingrediente);
SELECT count(*) = :n AS bitacora_igual FROM bitacora;
SELECT pg_temp.exigir((SELECT count(*) FROM bitacora) = :n, 'sin cambios reales, la bitácora no se mueve') AS resultado;

\echo '--- B4. Alta y baja: el INSERT guarda la fila completa en "despues", el DELETE en "antes"'
SELECT 900001 AS nuevo \gset
INSERT INTO producto (id_producto, nombre, categoria, precio) VALUES (:nuevo, 'Prueba de auditoría', 'bebidas', 55);
DELETE FROM producto WHERE id_producto = :nuevo;
SELECT operacion, clave, despues ->> 'nombre' AS nombre_despues, antes ->> 'nombre' AS nombre_antes
  FROM bitacora WHERE tabla = 'producto' AND (clave ->> 'id_producto')::int = :nuevo ORDER BY id_bitacora;
SELECT pg_temp.exigir((SELECT count(*) FROM bitacora WHERE tabla = 'producto' AND (clave ->> 'id_producto')::int = :nuevo) = 2,
                      'el alta y la baja dejaron dos renglones') AS resultado;

\echo '--- B5. Sin SET app.usuario el campo usuario_app queda nulo'
UPDATE producto SET precio = precio + 1 WHERE id_producto = :prod;
SELECT pg_temp.exigir(usuario_app IS NULL, 'sin SET app.usuario, usuario_app queda nulo') AS resultado FROM bitacora ORDER BY id_bitacora DESC LIMIT 1;

\echo
\echo '#####  C. tg_comanda_stock (AFTER ... en comanda): ingrediente.stock_actual se mantiene al preparar'
-- Una comanda pendiente de un producto con receta de un solo ingrediente,
-- y un cocinero o bartender de la estación que le toca.
SELECT c.id_comanda AS com_a, c.id_producto AS prod_a, r.id_ingrediente AS ing_a, r.cantidad_por_porcion AS porcion,
       (SELECT bc.id_usuario FROM bar_cocina bc
         WHERE bc.estacion_asignada = CASE WHEN p.categoria = 'bebidas' THEN 'bar' ELSE 'cocina' END
         ORDER BY bc.id_usuario LIMIT 1) AS preparador
  FROM comanda c
  JOIN producto p ON p.id_producto = c.id_producto
  JOIN receta r   ON r.id_producto = c.id_producto
 WHERE c.estado = 'pendiente'
   AND (SELECT count(*) FROM receta r2 WHERE r2.id_producto = c.id_producto) = 1
 ORDER BY c.id_comanda LIMIT 1 \gset
-- Otra comanda pendiente, que se va a cancelar.
SELECT id_comanda AS com_b FROM comanda WHERE estado = 'pendiente' AND id_comanda <> :com_a ORDER BY id_comanda LIMIT 1 \gset

-- Se asegura que el ingrediente alcance (dentro de la transacción).
UPDATE ingrediente SET stock_actual = stock_actual + 1000 WHERE id_ingrediente = :ing_a;
SELECT md5(string_agg(id_ingrediente || ':' || stock_actual, ',' ORDER BY id_ingrediente)) AS huella_stock FROM ingrediente \gset
SELECT stock_actual AS stock_antes FROM ingrediente WHERE id_ingrediente = :ing_a \gset
\echo '--- Comanda a preparar, porción de la receta y stock del ingrediente antes'
SELECT :com_a AS id_comanda, :porcion AS porcion_receta, :stock_antes AS stock_antes;

\echo '--- C1. Debe actuar: la comanda pasa de pendiente a en_preparacion y se descuenta una porción'
UPDATE comanda SET estado = 'en_preparacion', id_bar_cocina = :preparador WHERE id_comanda = :com_a;
SELECT stock_actual AS stock_despues FROM ingrediente WHERE id_ingrediente = :ing_a;
SELECT pg_temp.exigir((SELECT stock_actual FROM ingrediente WHERE id_ingrediente = :ing_a) = :stock_antes - :porcion, 'el stock bajó exactamente una porción') AS resultado;

\echo '--- C2. No debe actuar: pasar la misma comanda a lista (ya consumió) no vuelve a descontar'
UPDATE comanda SET estado = 'lista' WHERE id_comanda = :com_a;
SELECT pg_temp.exigir((SELECT stock_actual FROM ingrediente WHERE id_ingrediente = :ing_a) = :stock_antes - :porcion, 'no se descuenta dos veces') AS resultado;

\echo '--- C3. No debe actuar: cancelar una comanda pendiente no toca ningún ingrediente'
SELECT md5(string_agg(id_ingrediente || ':' || stock_actual, ',' ORDER BY id_ingrediente)) AS huella_antes FROM ingrediente \gset
UPDATE comanda SET estado = 'cancelada', id_cajero_cancela = :cajero WHERE id_comanda = :com_b;
SELECT pg_temp.exigir(md5(string_agg(id_ingrediente || ':' || stock_actual, ',' ORDER BY id_ingrediente)) = :'huella_antes',
                      'cancelar una pendiente no mueve el stock') AS resultado FROM ingrediente;

\echo '--- C4. El stock no queda negativo: con el ingrediente casi agotado, preparar otra se rechaza'
UPDATE ingrediente SET stock_actual = 0 WHERE id_ingrediente = :ing_a;
INSERT INTO comanda (numero_evento, secuencial, id_mesero, id_producto, estado)
SELECT numero_evento, secuencial, id_mesero, :prod_a, 'pendiente'
  FROM comanda WHERE id_comanda = :com_a RETURNING id_comanda AS com_c \gset
SELECT pg_temp.rechazado(format('UPDATE comanda SET estado = ''en_preparacion'', id_bar_cocina = %s WHERE id_comanda = %s', :preparador, :com_c)) AS resultado;

\echo
\echo '#####  Cien mil activaciones (informativo: los tiempos dependen de la máquina)'
-- Las tablas temporales copian las columnas de la tabla real y llevan el mismo
-- disparador, para medir sin tocar los datos reales.
\timing on

\echo '--- D1. Auditoría: 100000 filas insertadas sin el disparador'
CREATE TEMP TABLE med_producto (LIKE producto INCLUDING DEFAULTS INCLUDING IDENTITY);
INSERT INTO med_producto (id_producto, nombre, categoria, precio)
SELECT 100000 + g, 'med ' || g, 'bebidas', 10 FROM generate_series(1, 100000) g;
TRUNCATE med_producto;

\echo '--- D1. Auditoría por fila: las mismas 100000 filas, con auditar() FOR EACH ROW'
SELECT count(*) AS bitacora_antes FROM bitacora \gset
CREATE TRIGGER tg_med_auditoria AFTER INSERT OR UPDATE OR DELETE ON med_producto
    FOR EACH ROW EXECUTE FUNCTION auditar('id_producto');
INSERT INTO med_producto (id_producto, nombre, categoria, precio)
SELECT 100000 + g, 'med ' || g, 'bebidas', 10 FROM generate_series(1, 100000) g;
SELECT count(*) - :bitacora_antes AS renglones_nuevos_en_bitacora FROM bitacora;

\echo '--- D1. Auditoría por sentencia: un solo INSERT ... SELECT desde la tabla de transición'
DROP TRIGGER tg_med_auditoria ON med_producto;
TRUNCATE med_producto;
SELECT count(*) AS bitacora_antes FROM bitacora \gset
CREATE FUNCTION pg_temp.auditar_lote() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO bitacora (usuario_app, tabla, operacion, clave, despues)
    SELECT NULLIF(current_setting('app.usuario', true), ''), TG_TABLE_NAME, 'INSERT',
           jsonb_build_object('id_producto', n.id_producto), to_jsonb(n)
      FROM nuevas n;
    RETURN NULL;
END;
$$;
CREATE TRIGGER tg_med_lote AFTER INSERT ON med_producto
    REFERENCING NEW TABLE AS nuevas
    FOR EACH STATEMENT EXECUTE FUNCTION pg_temp.auditar_lote();
INSERT INTO med_producto (id_producto, nombre, categoria, precio)
SELECT 100000 + g, 'med ' || g, 'bebidas', 10 FROM generate_series(1, 100000) g;
SELECT count(*) - :bitacora_antes AS renglones_nuevos_en_bitacora FROM bitacora;

\echo '--- D2. tg_pago_saldo: 100000 pagos de un centavo, sin y con el disparador'
CREATE TEMP TABLE med_pago (LIKE pago INCLUDING DEFAULTS INCLUDING IDENTITY);
INSERT INTO med_pago (monto, forma_pago, numero_evento, secuencial, id_cajero)
SELECT 0.01, 'efectivo', :ev, :sec, :cajero FROM generate_series(1, 100000);
TRUNCATE med_pago;
CREATE TRIGGER tg_med_pago BEFORE INSERT ON med_pago FOR EACH ROW EXECUTE FUNCTION validar_pago_saldo();
INSERT INTO med_pago (monto, forma_pago, numero_evento, secuencial, id_cajero)
SELECT 0.01, 'efectivo', :ev, :sec, :cajero FROM generate_series(1, 100000);

\echo '--- D3. tg_comanda_stock: 10000 comandas en preparación del mismo producto, sin y con el disparador'
-- Se usan 10000 y no 100000 porque todas descuentan del mismo ingrediente: la misma
-- fila se actualiza una y otra vez y el tiempo crece más que proporcional (con
-- 100000 tardó 3 min 17 s en la medición que hicimos a mano).
UPDATE ingrediente SET stock_actual = 9999999 WHERE id_ingrediente = :ing_a;
CREATE TEMP TABLE med_comanda (LIKE comanda INCLUDING DEFAULTS INCLUDING IDENTITY);
INSERT INTO med_comanda (precio_cobrado, estado, numero_evento, secuencial, id_mesero, id_producto, id_bar_cocina)
SELECT 10, 'en_preparacion', :ev, :sec, 1, :prod_a, :preparador FROM generate_series(1, 10000);
TRUNCATE med_comanda;
CREATE TRIGGER tg_med_stock AFTER INSERT OR UPDATE OF estado ON med_comanda
    FOR EACH ROW EXECUTE FUNCTION descontar_stock();
INSERT INTO med_comanda (precio_cobrado, estado, numero_evento, secuencial, id_mesero, id_producto, id_bar_cocina)
SELECT 10, 'en_preparacion', :ev, :sec, 1, :prod_a, :preparador FROM generate_series(1, 10000);
\timing off
SELECT pg_temp.exigir(9999999 - stock_actual = 10000 * :porcion, 'las 10000 comandas descontaron 10000 porciones') AS resultado FROM ingrediente WHERE id_ingrediente = :ing_a;

ROLLBACK;

\echo
\echo '=== Después del ROLLBACK la bitácora y los pagos quedan como estaban'
SELECT (SELECT count(*) FROM bitacora) AS renglones_bitacora, (SELECT count(*) FROM pago) AS pagos;
