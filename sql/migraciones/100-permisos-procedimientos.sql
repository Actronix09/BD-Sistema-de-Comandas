-- 100-permisos-procedimientos.sql — La aplicación paga por el procedimiento, no por la tabla
--
-- Prácticas 9, 10, 11 y 12 · Ejercicio 4.4. Lleva el número 100 para correr
-- después de 099-permisos.sql y de las demás migraciones.
--
-- Hasta ahora comandas_app podía hacer INSERT directo en pago. Eso permite
-- registrar un pago sin pasar por las validaciones de registrar_pago (cajero,
-- propina, cierre de la cuenta). Se le quita ese permiso y se le da, en su
-- lugar, EXECUTE sobre el procedimiento.
--
-- Para que el procedimiento pueda escribir en pago se declara SECURITY DEFINER:
-- corre con los permisos de su dueño (el que hizo la migración), no con los del
-- que lo llama. Con SECURITY DEFINER hay que fijar el search_path: si no, quien
-- llama podría poner antes en la ruta un esquema propio con objetos del mismo
-- nombre y hacer que el procedimiento los use con los permisos del dueño. pg_temp
-- va al final por la misma razón.
--
-- cerrar_evento sigue con los permisos de quien lo llama: solo toca cuenta y
-- evento, donde comandas_app ya puede escribir. Solo se le da EXECUTE.
--
-- Los procedimientos se crean con EXECUTE para PUBLIC; se quita para que solo
-- los roles de la aplicación puedan llamarlos.

BEGIN;

ALTER PROCEDURE registrar_pago(INTEGER, SMALLINT, NUMERIC, VARCHAR, INTEGER, INTEGER, NUMERIC)
    SECURITY DEFINER
    SET search_path = public, pg_temp;

-- SECURITY DEFINER usa los permisos del dueño. Quien corre las migraciones es
-- el superusuario, y un procedimiento con sus permisos es más de lo que hace
-- falta: el dueño pasa a ser comandas_admin, que ya tiene todo sobre las tablas
-- y las secuencias (099-permisos) y es quien necesita: INSERT en pago, UPDATE en
-- cuenta y SELECT en cuenta, comanda, mesero, cajero_admin y v_cuenta.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_admin') THEN
        ALTER PROCEDURE registrar_pago(INTEGER, SMALLINT, NUMERIC, VARCHAR, INTEGER, INTEGER, NUMERIC)
            OWNER TO comandas_admin;
    END IF;
END;
$$;

REVOKE ALL ON PROCEDURE registrar_pago(INTEGER, SMALLINT, NUMERIC, VARCHAR, INTEGER, INTEGER, NUMERIC) FROM PUBLIC;
REVOKE ALL ON PROCEDURE cerrar_evento(INTEGER) FROM PUBLIC;

GRANT EXECUTE ON PROCEDURE registrar_pago(INTEGER, SMALLINT, NUMERIC, VARCHAR, INTEGER, INTEGER, NUMERIC)
    TO comandas_app, comandas_admin;
GRANT EXECUTE ON PROCEDURE cerrar_evento(INTEGER)
    TO comandas_app, comandas_admin;

-- El dinero recibido solo entra por registrar_pago.
REVOKE INSERT ON pago FROM comandas_app;

COMMIT;
