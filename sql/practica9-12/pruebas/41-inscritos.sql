-- =====================================================================
--  41-inscritos.sql — Prueba del ejercicio 4.1 (grupos.inscritos)
--  Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)
--
--  Corre contra una base universidad_avanzada que ya tiene aplicados
--  universidad/4.1-recalcular-inscritos.sql y 4.1-disparadores-inscritos.sql
--  (correr.sh lo hace antes). Todo va dentro de una transacción que se revierte:
--  no cambia ningún dato y se puede repetir. Falla con un error si algún grupo
--  queda descuadrado.
-- =====================================================================

\set ON_ERROR_STOP on
\pset pager off

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'tg_inscripciones_inscritos' AND NOT tgisinternal) THEN
        RAISE EXCEPTION 'falta el disparador tg_inscripciones_inscritos: aplique primero 4.1-disparadores-inscritos.sql';
    END IF;
END $$;

BEGIN;

-- Los grupos cuyo contador no coincide con las inscripciones reales.
CREATE FUNCTION pg_temp.descuadrados() RETURNS BIGINT LANGUAGE sql AS $$
    SELECT count(*) FROM grupos g
     WHERE g.inscritos IS DISTINCT FROM (SELECT count(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo)
$$;

CREATE PROCEDURE pg_temp.exigir_cuadrado(p_paso TEXT) LANGUAGE plpgsql AS $$
BEGIN
    IF pg_temp.descuadrados() <> 0 THEN
        RAISE EXCEPTION 'FALLA en "%": % grupos descuadrados', p_paso, pg_temp.descuadrados();
    END IF;
    RAISE NOTICE 'ok  %: 0 grupos descuadrados', p_paso;
END;
$$;

\echo
\echo '=== Punto de partida'
SELECT pg_temp.descuadrados() AS grupos_descuadrados, (SELECT count(*) FROM inscripciones) AS inscripciones;
CALL pg_temp.exigir_cuadrado('estado inicial');

-- Un estudiante y un grupo en el que todavía no está inscrito, y otro grupo distinto.
SELECT e.matricula AS mat, g1.id_grupo AS g_a, g2.id_grupo AS g_b
  FROM estudiantes e
  CROSS JOIN LATERAL (SELECT id_grupo FROM grupos g
                       WHERE NOT EXISTS (SELECT 1 FROM inscripciones i
                                          WHERE i.matricula_estudiante = e.matricula AND i.id_grupo = g.id_grupo)
                       ORDER BY id_grupo LIMIT 1) g1
  CROSS JOIN LATERAL (SELECT id_grupo FROM grupos g
                       WHERE g.id_grupo <> g1.id_grupo
                         AND NOT EXISTS (SELECT 1 FROM inscripciones i
                                          WHERE i.matricula_estudiante = e.matricula AND i.id_grupo = g.id_grupo)
                       ORDER BY id_grupo DESC LIMIT 1) g2
 WHERE e.matricula = '2021-003'
\gset

\echo
\echo '=== 1. Alta: un estudiante se inscribe en un grupo nuevo (g_a)'
SELECT id_grupo, inscritos FROM grupos WHERE id_grupo = :g_a;
INSERT INTO inscripciones (matricula_estudiante, id_grupo, fecha_inscripcion) VALUES (:'mat', :g_a, CURRENT_DATE);
SELECT id_grupo, inscritos FROM grupos WHERE id_grupo = :g_a;
CALL pg_temp.exigir_cuadrado('alta');

\echo
\echo '=== 2. Cambio de grupo: la inscripción pasa de g_a a otro grupo (g_b)'
SELECT id_grupo, inscritos FROM grupos WHERE id_grupo IN (:g_a, :g_b) ORDER BY id_grupo;
UPDATE inscripciones SET id_grupo = :g_b WHERE matricula_estudiante = :'mat' AND id_grupo = :g_a;
SELECT id_grupo, inscritos FROM grupos WHERE id_grupo IN (:g_a, :g_b) ORDER BY id_grupo;
CALL pg_temp.exigir_cuadrado('cambio de grupo');

\echo
\echo '=== 3. Baja: se borra esa inscripción de g_b'
DELETE FROM inscripciones WHERE matricula_estudiante = :'mat' AND id_grupo = :g_b;
SELECT id_grupo, inscritos FROM grupos WHERE id_grupo IN (:g_a, :g_b) ORDER BY id_grupo;
CALL pg_temp.exigir_cuadrado('baja');

\echo
\echo '=== 4. Un UPDATE que no cambia el grupo (una calificación) no debe mover el contador'
SELECT sum(inscritos) AS suma_antes FROM grupos \gset
UPDATE inscripciones SET calificacion_parcial3 = 9.0 WHERE id_inscripcion = (SELECT min(id_inscripcion) FROM inscripciones);
SELECT sum(inscritos) = :suma_antes AS contador_igual FROM grupos;
CALL pg_temp.exigir_cuadrado('actualizar una calificación');

\echo
\echo '=== 5. Cascada de clave: cambiar grupos.id_grupo arrastra las inscripciones'
SELECT id_grupo AS g_viejo FROM grupos WHERE inscritos > 0 ORDER BY id_grupo LIMIT 1 \gset
SELECT id_grupo, inscritos FROM grupos WHERE id_grupo = :g_viejo;
UPDATE grupos SET id_grupo = 9000 WHERE id_grupo = :g_viejo;
SELECT id_grupo, inscritos FROM grupos WHERE id_grupo = 9000;
CALL pg_temp.exigir_cuadrado('cascada de id_grupo');

\echo
\echo '=== 6. Experimento d de la 5.1: borrar un estudiante (cascada sobre inscripciones)'
\echo '--- 6a. 2022-001 tiene una tutoría con ON DELETE RESTRICT: el borrado se rechaza completo'
DO $$
DECLARE
    v_antes BIGINT := (SELECT count(*) FROM inscripciones);
BEGIN
    BEGIN
        DELETE FROM estudiantes WHERE matricula = '2022-001';
        RAISE EXCEPTION 'FALLA: el borrado debía rechazarse por la tutoría';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE 'ok  rechazado: %', SQLERRM;
    END;
    IF (SELECT count(*) FROM inscripciones) <> v_antes THEN
        RAISE EXCEPTION 'FALLA: el borrado rechazado dejó inscripciones a medias';
    END IF;
    RAISE NOTICE 'ok  las % inscripciones siguen intactas', v_antes;
END $$;

\echo '--- 6b. 2021-003 no tiene tutorías: se borra y sus inscripciones se van en cascada'
SELECT count(*) AS tutorias_de_2021_003 FROM tutorias WHERE matricula_estudiante = '2021-003';
SELECT i.id_grupo, g.inscritos AS inscritos_antes
  FROM inscripciones i JOIN grupos g USING (id_grupo)
 WHERE i.matricula_estudiante = '2021-003' ORDER BY i.id_grupo;
SELECT array_agg(id_grupo ORDER BY id_grupo) AS grupos_de_2021_003 FROM inscripciones WHERE matricula_estudiante = '2021-003' \gset
SELECT sum(inscritos) AS suma_antes FROM grupos \gset
DELETE FROM estudiantes WHERE matricula = '2021-003';
SELECT id_grupo, inscritos AS inscritos_despues FROM grupos WHERE id_grupo = ANY (:'grupos_de_2021_003') ORDER BY id_grupo;
SELECT :suma_antes - sum(inscritos) AS inscritos_que_bajaron FROM grupos;
CALL pg_temp.exigir_cuadrado('borrar un estudiante');

\echo '--- 6c. 2022-001 con su tutoría borrada antes: ahora sí se borra'
DELETE FROM tutorias WHERE matricula_estudiante = '2022-001';
DELETE FROM estudiantes WHERE matricula = '2022-001';
CALL pg_temp.exigir_cuadrado('borrar al estudiante que tenía tutoría');

ROLLBACK;

\echo
\echo '=== Después del ROLLBACK la base queda como estaba'
SELECT (SELECT count(*) FROM grupos g
         WHERE g.inscritos IS DISTINCT FROM (SELECT count(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo)) AS grupos_descuadrados,
       (SELECT count(*) FROM inscripciones) AS inscripciones,
       (SELECT count(*) FROM estudiantes) AS estudiantes;
