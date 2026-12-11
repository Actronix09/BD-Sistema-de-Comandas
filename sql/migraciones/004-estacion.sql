-- 004-estacion.sql — El estado de la estación sale de bar_cocina (3FN)
--
-- Prácticas 6, 7 y 8 · Ejercicio 1.3. El diccionario de datos define
-- bar_cocina.estado como la "disponibilidad de la estación", pero cada fila de
-- bar_cocina es una persona:
--
--     id_usuario → estacion_asignada → estado
--
-- Es una dependencia transitiva: bar_cocina no está en 3FN. Se descompone en
--
--     bar_cocina (id_usuario, rol, estacion_asignada)   FK → estacion
--     estacion   (estacion, estado)
--
-- La reunión no pierde filas porque el atributo común, la estación, es la
-- clave de `estacion`; y las dos dependencias quedan cada una en su tabla.
--
-- Los renglones se mueven con INSERT … SELECT desde la tabla poblada; no se
-- vuelven a cargar. Los datos de la Práctica 4 traen un estado por persona y
-- se contradicen dentro de una misma estación. Para quedarse con uno solo se
-- usa la regla de la disponibilidad: la estación está desocupada si al menos
-- una persona de ella está desocupada (puede recibir otra comanda), y ocupada
-- si todas están ocupadas. Una estación sin personal queda desocupada.
--
-- Funciona sobre la base vacía (make cargar, la demo) y sobre la base poblada
-- (después de poblar.sql, como pide la práctica). Todo o nada.

BEGIN;

CREATE TABLE estacion (
    estacion  VARCHAR(6)   NOT NULL,
    estado    VARCHAR(10)  NOT NULL DEFAULT 'desocupado',
    CONSTRAINT pk_estacion PRIMARY KEY (estacion),
    CONSTRAINT ck_estacion_nombre CHECK (estacion IN ('bar', 'cocina')),
    CONSTRAINT ck_estacion_estado CHECK (estado IN ('ocupado', 'desocupado'))
);

COMMENT ON TABLE  estacion          IS 'Estación de preparación: bar o cocina.';
COMMENT ON COLUMN estacion.estacion IS 'Nombre de la estación: bar o cocina.';
COMMENT ON COLUMN estacion.estado   IS 'Disponibilidad de la estación: ocupado o desocupado.';

-- Una fila por estación, con el estado que resulta de su personal.
INSERT INTO estacion (estacion, estado)
SELECT e.estacion,
       CASE WHEN count(b.id_usuario) = 0                THEN 'desocupado'
            WHEN bool_or(b.estado = 'desocupado')       THEN 'desocupado'
            ELSE 'ocupado'
       END
  FROM (VALUES ('bar'), ('cocina')) AS e (estacion)
  LEFT JOIN bar_cocina b ON b.estacion_asignada = e.estacion
 GROUP BY e.estacion;

-- La estación de cada persona ahora apunta a su fila.
ALTER TABLE bar_cocina
    ADD CONSTRAINT fk_bar_cocina_estacion FOREIGN KEY (estacion_asignada)
        REFERENCES estacion (estacion)
        ON DELETE RESTRICT
        ON UPDATE CASCADE;

-- Comprobación antes de quitar la columna: todas las personas siguen en
-- bar_cocina y cada estación con personal quedó registrada.
DO $$
DECLARE
    v_personas   BIGINT;
    v_sin_fila   BIGINT;
BEGIN
    SELECT count(*) INTO v_personas FROM bar_cocina;
    SELECT count(*) INTO v_sin_fila
      FROM bar_cocina b
     WHERE NOT EXISTS (SELECT 1 FROM estacion e WHERE e.estacion = b.estacion_asignada);
    IF v_sin_fila > 0 THEN
        RAISE EXCEPTION '004: % personas de bar_cocina no tienen su estación', v_sin_fila;
    END IF;
    RAISE NOTICE '004: % personas en bar_cocina, % estaciones', v_personas, (SELECT count(*) FROM estacion);
END;
$$;

ALTER TABLE bar_cocina DROP COLUMN estado;

-- Si la migración corre después de 099-permisos (la base poblada de la
-- práctica), la tabla nueva necesita los mismos permisos que las demás. Si
-- corre antes, 099 los da. La aplicación solo cambia el estado.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_admin') THEN
        GRANT ALL ON estacion TO comandas_admin;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_consulta') THEN
        GRANT SELECT ON estacion TO comandas_consulta;
    END IF;
    IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'comandas_app') THEN
        GRANT SELECT, UPDATE (estado) ON estacion TO comandas_app;
    END IF;
END;
$$;

COMMIT;
