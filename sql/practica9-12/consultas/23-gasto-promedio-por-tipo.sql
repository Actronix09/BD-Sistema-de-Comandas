-- =====================================================================
--  23-gasto-promedio-por-tipo.sql — Subconsulta en FROM: agregar sobre un agregado
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 23. En 2026, ¿cuánto gasta en promedio una cuenta según el tipo de evento?'
\echo

SELECT e.tipo_evento,
       count(*)                       AS cuentas,
       round(avg(t.total), 2)         AS gasto_promedio_por_cuenta
  FROM (SELECT numero_evento, secuencial, sum(precio_cobrado) AS total
          FROM comanda
         WHERE estado <> 'cancelada'
         GROUP BY numero_evento, secuencial) t
  JOIN evento e ON e.numero_evento = t.numero_evento
 WHERE e.fecha_anio = 2026
   AND e.estado = 'finalizado'
 GROUP BY e.tipo_evento
 ORDER BY gasto_promedio_por_cuenta DESC;
