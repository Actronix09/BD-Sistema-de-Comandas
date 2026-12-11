-- =====================================================================
--  4.1-recalcular-inscritos.sql — Punto de partida coherente
--  Prácticas 9, 10, 11 y 12 · Ejercicio 4.1 · Bases de Datos (3CV4)
--
--  En universidad_avanzada, grupos.inscritos se cargó a mano y no coincide con
--  las inscripciones que existen (los 24 grupos están descuadrados). Antes de
--  mantener la columna con disparadores se pone en el conteo real. Es
--  idempotente: se puede repetir y siempre deja lo mismo.
-- =====================================================================

UPDATE grupos g
   SET inscritos = (SELECT count(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo)
 WHERE g.inscritos IS DISTINCT FROM (SELECT count(*) FROM inscripciones i WHERE i.id_grupo = g.id_grupo);
