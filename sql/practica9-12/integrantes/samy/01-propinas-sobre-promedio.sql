-- Consulta propia 1. Propinas mayores al promedio de su evento.
-- El subquery de WHERE se correlaciona con el numero_evento de cada pago.
SELECT e.numero_evento,
       e.tipo_evento,
       count(*) AS pagos_sobre_promedio,
       round(avg(p.monto_propina), 2) AS promedio_de_los_pagos_filtrados
FROM pago AS p
JOIN evento AS e
  ON e.numero_evento = p.numero_evento
WHERE p.monto_propina IS NOT NULL
  AND p.monto_propina > (
        SELECT avg(p2.monto_propina)
        FROM pago AS p2
        WHERE p2.numero_evento = p.numero_evento
          AND p2.monto_propina IS NOT NULL
  )
GROUP BY e.numero_evento, e.tipo_evento
ORDER BY pagos_sobre_promedio DESC, e.numero_evento;
