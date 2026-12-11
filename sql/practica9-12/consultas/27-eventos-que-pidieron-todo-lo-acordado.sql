-- =====================================================================
--  27-eventos-que-pidieron-todo-lo-acordado.sql — Correlacionada: la pregunta con «todos»
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 27. ¿Qué eventos de 2026 pidieron todos los productos que habían acordado?'
\echo

SELECT e.numero_evento, e.fecha, e.tipo_evento
  FROM evento e
 WHERE e.fecha_anio = 2026
   AND EXISTS (SELECT 1 FROM acuerdo a
                WHERE a.numero_evento = e.numero_evento)
   AND NOT EXISTS (SELECT 1
                     FROM acuerdo a
                    WHERE a.numero_evento = e.numero_evento
                      AND NOT EXISTS (SELECT 1
                                        FROM comanda c
                                       WHERE c.numero_evento = a.numero_evento
                                         AND c.id_producto   = a.id_producto))
 ORDER BY e.numero_evento;
