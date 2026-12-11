-- 006-historico.sql — Histórico de comandas de eventos viejos
--
-- Prácticas 9 a 12 · Ejercicio 2.4. Las comandas de un evento finalizado hace
-- tiempo no se consultan en el día a día, pero tampoco se pueden tirar: son
-- el registro de lo que se vendió. Se pasan a comanda_historica con
-- sql/practica9-12/2.4-archivar.sql.
--
-- comanda_historica guarda la comanda tal como estaba, con las mismas columnas
-- y los mismos CHECK, más la fecha en que se archivó. Decidimos que:
--
--   * No lleva claves foráneas. Un histórico debe sobrevivir a que algún día se
--     borre una cuenta o un producto viejo; si las llevara, ese borrado se
--     bloquearía por comandas que ya nadie usa. Lo que sí lleva es su clave
--     primaria, que es la misma id_comanda: así ninguna comanda puede estar
--     dos veces en el histórico.
--   * No copia las columnas generadas de fecha_hora (día, mes, año, hora):
--     salen de fecha_hora y se pueden volver a calcular.
--   * No lleva disparadores. Los de comanda protegen el flujo de trabajo del
--     salón (precio fijo, descuento de stock, cuenta abierta); nada de eso
--     aplica a un renglón que ya no se mueve.
--
-- evento recibe archivado_el: NULL mientras sus comandas viven en comanda, y la
-- fecha del archivado cuando se movieron.
--
-- Va después de 099-permisos: las tablas nuevas necesitan sus GRANT aquí.

BEGIN;

CREATE TABLE comanda_historica (
    id_comanda         INTEGER        NOT NULL,
    fecha_hora         TIMESTAMPTZ    NOT NULL,
    precio_cobrado     dinero         NOT NULL,
    estado             VARCHAR(14)    NOT NULL,
    detalles           VARCHAR(255)   NULL,
    numero_evento      INTEGER        NOT NULL,
    secuencial         SMALLINT       NOT NULL,
    id_mesero          INTEGER        NOT NULL,
    id_producto        INTEGER        NOT NULL,
    id_bar_cocina      INTEGER        NULL,
    id_cajero_cancela  INTEGER        NULL,
    tipo_cobro         VARCHAR(9)     NOT NULL,
    archivado_el       DATE           NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT pk_comanda_historica PRIMARY KEY (id_comanda),
    CONSTRAINT ck_comanda_historica_precio CHECK (precio_cobrado >= 0),
    CONSTRAINT ck_comanda_historica_estado CHECK (estado IN ('pendiente', 'en_preparacion', 'lista', 'entregada', 'cancelada')),
    CONSTRAINT ck_comanda_historica_cancelacion CHECK ((estado = 'cancelada') = (id_cajero_cancela IS NOT NULL)),
    CONSTRAINT ck_comanda_historica_tipo_cobro CHECK (tipo_cobro IN ('normal', 'paquete', 'anfitrion')),
    CONSTRAINT ck_comanda_historica_paquete CHECK (tipo_cobro <> 'paquete' OR precio_cobrado = 0)
);

CREATE INDEX ix_comanda_historica_evento ON comanda_historica (numero_evento, secuencial);

COMMENT ON TABLE comanda_historica IS
    'Comandas de eventos finalizados que ya salieron de comanda. Mismas columnas, sin claves foráneas ni disparadores.';
COMMENT ON COLUMN comanda_historica.archivado_el IS 'Día en que la comanda pasó de comanda a este histórico.';

ALTER TABLE evento ADD COLUMN archivado_el DATE NULL;

COMMENT ON COLUMN evento.archivado_el IS
    'NULL mientras las comandas del evento siguen en comanda; si no, el día en que se pasaron a comanda_historica.';

-- v_cuenta suma las comandas de una cuenta. Al archivar, esas comandas salen de
-- comanda: sin cambiar la vista, el total de una cuenta archivada pasaría a 0
-- y su saldo saldría negativo. Se redefine con las mismas columnas y el mismo
-- orden que la de 003-cobro-paquetes, pero el total suma comanda y
-- comanda_historica. Los disparadores de pago y de cuenta y los procedimientos
-- solo leen total_acumulado, total_pagado y saldo, así que siguen igual.
CREATE OR REPLACE VIEW v_cuenta AS
SELECT t.*,
       (t.total_acumulado - t.total_pagado)::NUMERIC(10,2) AS saldo
FROM (
    SELECT c.*,
        COALESCE((SELECT SUM(co.precio_cobrado)
                FROM (SELECT numero_evento, secuencial, estado, tipo_cobro, precio_cobrado FROM comanda
                      UNION ALL
                      SELECT numero_evento, secuencial, estado, tipo_cobro, precio_cobrado FROM comanda_historica) co
                WHERE co.numero_evento = c.numero_evento
                  AND co.estado       <> 'cancelada'
                  AND ((co.secuencial = c.secuencial AND co.tipo_cobro <> 'anfitrion')
                       OR (co.tipo_cobro = 'anfitrion'
                           AND EXISTS (SELECT 1 FROM evento e
                                        WHERE e.numero_evento = c.numero_evento
                                          AND e.secuencial_anfitrion = c.secuencial)))), 0)::NUMERIC(10,2) AS total_acumulado,
        COALESCE((SELECT SUM(p.monto - COALESCE(p.monto_propina, 0))
                FROM pago p
                WHERE p.numero_evento = c.numero_evento
                  AND p.secuencial    = c.secuencial), 0)::NUMERIC(10,2) AS total_pagado
    FROM cuenta c
) t;

-- Archivar borra de comanda, y la aplicación no borra comandas: lo hace el
-- administrador. Los demás roles solo leen el histórico.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_admin') THEN
        GRANT ALL ON comanda_historica TO comandas_admin;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_consulta') THEN
        GRANT SELECT ON comanda_historica TO comandas_consulta;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_app') THEN
        GRANT SELECT ON comanda_historica TO comandas_app;
    END IF;
END;
$$;

COMMIT;
