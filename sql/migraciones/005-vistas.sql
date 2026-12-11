-- 005-vistas.sql — Tres vistas: un reporte, una de seguridad y una actualizable
--
-- Prácticas 9 a 12 · Ejercicio 2.2. Cada vista tiene un propósito distinto:
--
--   v_venta_evento_mesero   reporte    esconde una reunión de cinco tablas
--   v_usuario_consulta      seguridad  deja fuera la contraseña y la fecha de nacimiento
--   v_bebida                edición    vista simple sobre una tabla: PostgreSQL la
--                                      acepta como actualizable sin escribir nada más
--
-- La vista de seguridad cambia además los permisos de comandas_consulta: se le
-- quita el acceso a la tabla `usuario` (incluidos los permisos por columna que
-- le dio 099-permisos) y se le da SELECT sobre la vista. Las vistas se ejecutan
-- con los permisos de su dueño, así que el rol lee la vista aunque ya no pueda
-- leer la tabla.
--
-- Va después de 099-permisos: si corriera antes, 099 volvería a darle al rol
-- sus permisos por columna sobre `usuario`. Como una vista nueva no hereda
-- los permisos de 099, los GRANT van aquí. Los roles son de todo el servidor
-- y pueden no existir todavía: se revisa antes de otorgar.

BEGIN;

-- =====================================================================
--  1. Reporte: ventas por evento y mesero
--     Reúne evento, cuenta, comanda, mesero y usuario (el nombre del mesero
--     está en `usuario`). Las canceladas no cuentan como venta.
-- =====================================================================

CREATE VIEW v_venta_evento_mesero AS
SELECT e.numero_evento,
       e.fecha,
       e.tipo_evento,
       m.id_usuario                       AS id_mesero,
       u.nombre                           AS mesero,
       COUNT(DISTINCT cu.secuencial)      AS cuentas_atendidas,
       COUNT(co.id_comanda)               AS comandas,
       SUM(co.precio_cobrado)::NUMERIC(10,2) AS total_vendido
  FROM comanda co
  JOIN cuenta  cu ON cu.numero_evento = co.numero_evento AND cu.secuencial = co.secuencial
  JOIN evento  e  ON e.numero_evento  = cu.numero_evento
  JOIN mesero  m  ON m.id_usuario     = co.id_mesero
  JOIN usuario u  ON u.id_usuario     = m.id_usuario
 WHERE co.estado <> 'cancelada'
 GROUP BY e.numero_evento, e.fecha, e.tipo_evento, m.id_usuario, u.nombre;

COMMENT ON VIEW v_venta_evento_mesero IS
    'Reporte: lo vendido por cada mesero en cada evento, sin comandas canceladas. No es actualizable: reúne varias tablas y agrupa.';

-- =====================================================================
--  2. Seguridad: usuarios sin contraseña ni fecha de nacimiento
--     La contraseña es lo obvio. La fecha de nacimiento (y sus tres
--     componentes generados) es un dato personal que un reporte no necesita.
--     security_barrier evita que un filtro con función del que consulta se
--     ejecute antes de la vista y pueda filtrar valores de lo que ella oculta.
-- =====================================================================

CREATE VIEW v_usuario_consulta WITH (security_barrier = true) AS
SELECT id_usuario, nombre, usuario, rol
  FROM usuario;

COMMENT ON VIEW v_usuario_consulta IS
    'Seguridad: usuario sin contrasena_hash ni fecha de nacimiento. Es lo único de usuario que ve comandas_consulta.';

-- =====================================================================
--  3. Actualizable: el catálogo de bebidas
--     Una sola tabla, sin DISTINCT, GROUP BY ni funciones de agregado:
--     PostgreSQL la acepta como actualizable. WITH LOCAL CHECK OPTION impide
--     que una edición saque a la fila de la vista (pasar una bebida a
--     «alimentos» la haría desaparecer de ella). La aplicación solo puede
--     editar nombre, descripción y precio; cambiar la categoría queda para
--     el administrador.
-- =====================================================================

CREATE VIEW v_bebida AS
SELECT id_producto, nombre, descripcion, categoria, precio
  FROM producto
 WHERE categoria = 'bebidas'
  WITH LOCAL CHECK OPTION;

COMMENT ON VIEW v_bebida IS
    'Edición: las bebidas del catálogo. Vista simple sobre producto, actualizable; por ella no se puede sacar una bebida de su categoría.';

-- =====================================================================
--  4. Permisos
-- =====================================================================

DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_admin') THEN
        GRANT ALL ON v_venta_evento_mesero, v_usuario_consulta, v_bebida TO comandas_admin;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_app') THEN
        GRANT SELECT ON v_venta_evento_mesero, v_usuario_consulta, v_bebida TO comandas_app;
        -- La aplicación ajusta nombre, descripción y precio de las bebidas.
        GRANT UPDATE (nombre, descripcion, precio) ON v_bebida TO comandas_app;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_consulta') THEN
        GRANT SELECT ON v_venta_evento_mesero, v_usuario_consulta, v_bebida TO comandas_consulta;
        -- Sin acceso directo a la tabla. REVOKE SELECT ON la tabla quita
        -- también los permisos por columna que dio 099-permisos.
        REVOKE SELECT ON usuario FROM comandas_consulta;
        -- La vista v_usuario del esquema original trae la fecha de nacimiento y
        -- 099-permisos le dio SELECT sobre todo: también se le quita.
        REVOKE SELECT ON v_usuario FROM comandas_consulta;
    END IF;
END;
$$;

COMMIT;
