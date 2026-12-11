-- =====================================================================
--  4.1-disparadores-inscritos.sql — grupos.inscritos se mantiene solo
--  Prácticas 9, 10, 11 y 12 · Ejercicio 4.1 · Bases de Datos (3CV4)
--
--  Regla: grupos.inscritos es el número de filas de inscripciones del grupo.
--
--  Un disparador AFTER por fila cubre las tres operaciones:
--      alta           → recalcula el grupo nuevo
--      baja           → recalcula el grupo del que salió
--      cambio de grupo → recalcula el viejo y el nuevo
--
--  Recalcula con un conteo en vez de sumar o restar uno. Así el resultado es
--  el mismo aunque el cambio llegue por una cascada (ON UPDATE CASCADE sobre
--  grupos.id_grupo, ON DELETE CASCADE desde estudiantes): sumar y restar daría
--  un valor incorrecto cuando la fila de grupos ya cambió de clave.
--
--  Se declara FOR EACH ROW porque el conteo es de un grupo concreto. En
--  PostgreSQL los borrados en cascada sí activan disparadores.
--  Es idempotente: se puede volver a correr.
-- =====================================================================

CREATE OR REPLACE FUNCTION mantener_inscritos() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP IN ('UPDATE', 'DELETE') THEN
        UPDATE grupos g
           SET inscritos = (SELECT count(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo)
         WHERE g.id_grupo = OLD.id_grupo;
    END IF;
    IF TG_OP IN ('INSERT', 'UPDATE') THEN
        UPDATE grupos g
           SET inscritos = (SELECT count(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo)
         WHERE g.id_grupo = NEW.id_grupo;
    END IF;
    RETURN NULL;  -- AFTER: el valor de retorno se ignora
END;
$$;

DROP TRIGGER IF EXISTS tg_inscripciones_inscritos ON inscripciones;
CREATE TRIGGER tg_inscripciones_inscritos
    AFTER INSERT OR DELETE OR UPDATE OF id_grupo ON inscripciones
    FOR EACH ROW EXECUTE FUNCTION mantener_inscritos();
