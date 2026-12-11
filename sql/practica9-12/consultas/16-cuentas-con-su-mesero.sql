-- =====================================================================
--  16-cuentas-con-su-mesero.sql — Reunión de cuatro tablas
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 16. En el evento 92, ¿qué mesero atendió cada cuenta y de qué tipo de evento se trata?'
\echo

SELECT e.numero_evento, e.tipo_evento, c.secuencial, c.nombre AS cuenta,
       m.numero_mesa, u.nombre AS mesero
  FROM evento e
  JOIN mesa    m ON m.numero_evento = e.numero_evento
  JOIN cuenta  c ON c.numero_evento = m.numero_evento
                AND c.numero_mesa   = m.numero_mesa
  JOIN usuario u ON u.id_usuario    = m.id_mesero
 WHERE e.numero_evento = 92
 ORDER BY c.secuencial;
