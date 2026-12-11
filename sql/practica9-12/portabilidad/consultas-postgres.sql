-- =====================================================================
--  consultas-postgres.sql — Las cinco consultas, tal como corren en PostgreSQL
--  Prácticas 9, 10, 11 y 12 · Ejercicio 2.3 · Bases de Datos (3CV4)
--
--  Son las versiones originales; las de SQLite están en consultas-sqlite.sql.
--  Cada una se separa con la línea «-- Q<n>» para que correr-sqlite.sh
--  pueda ejecutarlas y compararlas una por una.
-- =====================================================================

-- Q1 ¿Cuánto se cobró en las bodas y los XV años de 2025 que superaron 10,000 pesos, y cuándo vence su liquidación a 30 días?
SELECT e.numero_evento,
       e.tipo_evento,
       CAST(e.fecha + INTERVAL '30 days' AS DATE) AS liquidar_antes_de,
       count(*)                                   AS pagos,
       sum(p.monto)                               AS cobrado
  FROM pago p
  JOIN evento e ON e.numero_evento = p.numero_evento
 WHERE (e.tipo_evento ILIKE 'boda' OR e.tipo_evento ILIKE 'xv%')
   AND EXTRACT(YEAR FROM e.fecha) = 2025
 GROUP BY e.numero_evento, e.tipo_evento, e.fecha
HAVING sum(p.monto) > 10000
 ORDER BY cobrado DESC, e.numero_evento
 LIMIT 10;

-- Q2 ¿Cuáles son los diez productos más pedidos, cuántas de sus comandas se cancelaron y cuánto dejaron las que no?
SELECT p.categoria || ': ' || p.nombre                                 AS producto,
       count(*)                                                        AS pedidas,
       count(*) FILTER (WHERE c.estado = 'cancelada')                  AS canceladas,
       sum(c.precio_cobrado) FILTER (WHERE c.estado <> 'cancelada')    AS ingreso
  FROM comanda c
  JOIN producto p ON p.id_producto = c.id_producto
 GROUP BY p.id_producto, p.categoria, p.nombre
 ORDER BY pedidas DESC, p.id_producto
 LIMIT 10;

-- Q3 ¿Cuántas propinas recibió cada turno de meseros (incluso los que no recibieron ninguna) y de cuánto fueron en promedio?
SELECT m.turno_asignado,
       count(DISTINCT m.id_usuario)         AS meseros,
       count(p.numero_pago)                 AS pagos_con_propina,
       COALESCE(sum(p.monto_propina), 0)    AS propinas,
       round(avg(p.monto_propina), 2)       AS promedio
  FROM mesero m
  LEFT JOIN pago p ON p.id_mesero_propina = m.id_usuario
 GROUP BY m.turno_asignado
 ORDER BY m.turno_asignado;

-- Q4 En el evento 150, ¿cuál fue la comanda más cara (sin contar canceladas) de cada cuenta?
SELECT DISTINCT ON (c.secuencial)
       c.secuencial, c.id_comanda, pr.nombre AS producto, c.precio_cobrado
  FROM comanda c
  JOIN producto pr ON pr.id_producto = c.id_producto
 WHERE c.numero_evento = 150
   AND c.estado <> 'cancelada'
 ORDER BY c.secuencial, c.precio_cobrado DESC, c.id_comanda
 LIMIT 10;

-- Q5 ¿Cuántas comandas y cuánto se cobró en cada mes de 2025, y a qué hora se levantó la primera de cada mes?
SELECT to_char(date_trunc('month', fecha_hora AT TIME ZONE 'America/Mexico_City'), 'YYYY-MM') AS mes,
       count(*)                 AS comandas,
       sum(precio_cobrado)      AS cobrado,
       min(fecha_hora_hora)     AS primera_hora
  FROM comanda
 WHERE fecha_hora_anio = 2025
   AND estado <> 'cancelada'
 GROUP BY 1
 ORDER BY 1;
