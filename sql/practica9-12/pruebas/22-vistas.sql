-- =====================================================================
--  22-vistas.sql — Pruebas de las vistas de 005-vistas.sql
--  Prácticas 9 a 12 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre con un superusuario sobre una base que ya tenga las migraciones
--  hasta la 005, y no deja nada: todo va dentro de BEGIN … ROLLBACK. Cada
--  comprobación es un bloque DO que lanza una excepción si algo no pasa
--  como debe; con ON_ERROR_STOP el script termina con error.
--
--      docker exec -i practica1-postgres psql -X -v ON_ERROR_STOP=1 \
--          -U pg-practica1 -d comandas_p912_c3 -f - < sql/practica9-12/pruebas/22-vistas.sql
--
--  La salida está en evidencias/practica9-12/2.2-vistas.txt.
-- =====================================================================

\set ON_ERROR_STOP on
\pset footer off

BEGIN;

\echo '== 1. Reporte: la vista reúne cinco tablas y da lo mismo que la consulta larga'
DO $$
DECLARE
    v_vista NUMERIC;
    v_larga NUMERIC;
BEGIN
    SELECT SUM(total_vendido) INTO v_vista FROM v_venta_evento_mesero;
    SELECT SUM(co.precio_cobrado) INTO v_larga
      FROM comanda co
      JOIN cuenta  cu ON cu.numero_evento = co.numero_evento AND cu.secuencial = co.secuencial
      JOIN evento  e  ON e.numero_evento  = cu.numero_evento
      JOIN mesero  m  ON m.id_usuario     = co.id_mesero
      JOIN usuario u  ON u.id_usuario     = m.id_usuario
     WHERE co.estado <> 'cancelada';
    IF v_vista IS NULL OR v_vista <> v_larga THEN
        RAISE EXCEPTION 'la vista de reporte suma %, la consulta larga %', v_vista, v_larga;
    END IF;
    RAISE NOTICE 'ok: ambas suman %', v_vista;
END $$;

SELECT numero_evento, mesero, comandas, total_vendido
  FROM v_venta_evento_mesero
 WHERE numero_evento = 1
 ORDER BY id_mesero
 LIMIT 3;

\echo
\echo '== 2. Seguridad: comandas_consulta no lee la tabla usuario, pero sí la vista'
SET ROLE comandas_consulta;

DO $$
BEGIN
    BEGIN
        PERFORM count(*) FROM usuario;
        RAISE EXCEPTION 'comandas_consulta pudo leer la tabla usuario';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'ok: SELECT sobre usuario -> %', SQLERRM;
    END;

    -- El permiso por columna de 099 tampoco debe sobrevivir.
    BEGIN
        PERFORM nombre FROM usuario LIMIT 1;
        RAISE EXCEPTION 'comandas_consulta pudo leer una columna de usuario';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'ok: SELECT nombre FROM usuario -> %', SQLERRM;
    END;

    -- La vista vieja del esquema original trae la fecha de nacimiento.
    BEGIN
        PERFORM count(*) FROM v_usuario;
        RAISE EXCEPTION 'comandas_consulta pudo leer la vista v_usuario';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'ok: SELECT sobre v_usuario -> %', SQLERRM;
    END;

    BEGIN
        PERFORM contrasena_hash FROM v_usuario_consulta LIMIT 1;
        RAISE EXCEPTION 'la vista de seguridad deja ver contrasena_hash';
    EXCEPTION WHEN undefined_column THEN
        RAISE NOTICE 'ok: la vista no tiene contrasena_hash -> %', SQLERRM;
    END;

    BEGIN
        PERFORM fecha_nacimiento FROM v_usuario_consulta LIMIT 1;
        RAISE EXCEPTION 'la vista de seguridad deja ver fecha_nacimiento';
    EXCEPTION WHEN undefined_column THEN
        RAISE NOTICE 'ok: la vista no tiene fecha_nacimiento -> %', SQLERRM;
    END;
END $$;

DO $$
DECLARE
    v_vista BIGINT;
BEGIN
    SELECT count(*) INTO v_vista FROM v_usuario_consulta;
    IF v_vista = 0 THEN
        RAISE EXCEPTION 'comandas_consulta no ve renglones en la vista';
    END IF;
    RAISE NOTICE 'ok: comandas_consulta lee % usuarios por la vista', v_vista;
END $$;

SELECT id_usuario, nombre, usuario, rol FROM v_usuario_consulta ORDER BY id_usuario LIMIT 3;

-- También puede leer el reporte, pero ninguna de las vistas le permite escribir.
DO $$
BEGIN
    PERFORM count(*) FROM v_venta_evento_mesero;
    BEGIN
        UPDATE v_bebida SET precio = precio + 1;
        RAISE EXCEPTION 'comandas_consulta pudo actualizar v_bebida';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'ok: UPDATE de comandas_consulta sobre v_bebida -> %', SQLERRM;
    END;
END $$;

RESET ROLE;

\echo
\echo '== 3. Actualizable: v_bebida acepta UPDATE; la de reporte no'
SELECT is_updatable, table_name
  FROM information_schema.views
 WHERE table_schema = 'public'
   AND table_name IN ('v_bebida', 'v_usuario_consulta', 'v_venta_evento_mesero')
 ORDER BY table_name;

SET ROLE comandas_app;

DO $$
DECLARE
    v_id     INTEGER;
    v_antes  NUMERIC;
    v_despues NUMERIC;
    v_tabla  NUMERIC;
BEGIN
    SELECT id_producto, precio INTO v_id, v_antes FROM v_bebida ORDER BY id_producto LIMIT 1;
    UPDATE v_bebida SET precio = precio + 5 WHERE id_producto = v_id;
    SELECT precio INTO v_tabla FROM producto WHERE id_producto = v_id;
    SELECT precio INTO v_despues FROM v_bebida WHERE id_producto = v_id;
    IF v_tabla <> v_antes + 5 OR v_despues <> v_antes + 5 THEN
        RAISE EXCEPTION 'el UPDATE por v_bebida no cambió la fila de producto (antes %, tabla %, vista %)', v_antes, v_tabla, v_despues;
    END IF;
    RAISE NOTICE 'ok: bebida % pasó de % a % por la vista y la tabla producto cambió igual', v_id, v_antes, v_tabla;

    -- La aplicación no puede cambiar la categoría por la vista.
    BEGIN
        UPDATE v_bebida SET categoria = 'alimentos' WHERE id_producto = v_id;
        RAISE EXCEPTION 'comandas_app pudo cambiar la categoría por v_bebida';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'ok: cambiar categoria con comandas_app -> %', SQLERRM;
    END;
END $$;

-- No es actualizable: reúne tablas y agrupa.
RESET ROLE;

DO $$
BEGIN
    BEGIN
        UPDATE v_venta_evento_mesero SET total_vendido = 0;
        RAISE EXCEPTION 'el gestor dejó actualizar la vista de reporte';
    EXCEPTION WHEN object_not_in_prerequisite_state THEN
        RAISE NOTICE 'ok: UPDATE de v_venta_evento_mesero -> %', SQLERRM;
    END;
END $$;

-- WITH LOCAL CHECK OPTION: ni el administrador saca una bebida de su vista.
SET ROLE comandas_admin;

DO $$
DECLARE
    v_id INTEGER;
BEGIN
    SELECT id_producto INTO v_id FROM v_bebida ORDER BY id_producto LIMIT 1;
    BEGIN
        UPDATE v_bebida SET categoria = 'alimentos' WHERE id_producto = v_id;
        RAISE EXCEPTION 'la vista dejó sacar una bebida de su categoría';
    EXCEPTION WHEN with_check_option_violation THEN
        RAISE NOTICE 'ok: cambiar categoria por v_bebida -> %', SQLERRM;
    END;
END $$;

RESET ROLE;

\echo
\echo '== Todo correcto; se revierte para no dejar cambios'
ROLLBACK;
