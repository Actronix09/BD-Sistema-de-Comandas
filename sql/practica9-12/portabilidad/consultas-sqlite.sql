-- =====================================================================
--  consultas-sqlite.sql — Las cinco consultas, reescritas para SQLite
--  Prácticas 9, 10, 11 y 12 · Ejercicio 2.3 · Bases de Datos (3CV4)
--
--  Mismas preguntas que consultas-postgres.sql. Las líneas con «--  <-»
--  marcan lo que hubo que cambiar. Se separan con «-- Q<n>».
-- =====================================================================

-- Q1 ¿Cuánto se cobró en las bodas y los XV años de 2025 que superaron 10,000 pesos, y cuándo vence su liquidación a 30 días?
SELECT e.numero_evento,
       e.tipo_evento,
       date(e.fecha, '+30 days')                  AS liquidar_antes_de,   -- <- era CAST(fecha + INTERVAL '30 days' AS DATE)
       count(*)                                   AS pagos,
       sum(p.monto)                               AS cobrado
  FROM pago p
  JOIN evento e ON e.numero_evento = p.numero_evento
 WHERE (e.tipo_evento LIKE 'boda' OR e.tipo_evento LIKE 'xv%')            -- <- era ILIKE; LIKE de SQLite ya ignora mayúsculas (solo ASCII)
   AND CAST(strftime('%Y', e.fecha) AS INTEGER) = 2025                    -- <- era EXTRACT(YEAR FROM e.fecha)
 GROUP BY e.numero_evento, e.tipo_evento, e.fecha
HAVING sum(p.monto) > 10000
 ORDER BY cobrado DESC, e.numero_evento
 LIMIT 10;

-- Q2 ¿Cuáles son los diez productos más pedidos, cuántas de sus comandas se cancelaron y cuánto dejaron las que no?
SELECT p.categoria || ': ' || p.nombre                                 AS producto,   -- <- igual: || concatena en SQLite
       count(*)                                                        AS pedidas,
       count(*) FILTER (WHERE c.estado = 'cancelada')                  AS canceladas, -- <- igual: FILTER existe desde SQLite 3.30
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
       round(avg(p.monto_propina), 2)       AS promedio              -- <- igual (en PostgreSQL el avg es NUMERIC; aquí es REAL)
  FROM mesero m
  LEFT JOIN pago p ON p.id_mesero_propina = m.id_usuario
 GROUP BY m.turno_asignado
 ORDER BY m.turno_asignado;

-- Q4 En el evento 150, ¿cuál fue la comanda más cara (sin contar canceladas) de cada cuenta?
SELECT secuencial, id_comanda, producto, precio_cobrado             -- <- DISTINCT ON no existe: se numera con una función de ventana
  FROM (SELECT c.secuencial, c.id_comanda, pr.nombre AS producto, c.precio_cobrado,
               row_number() OVER (PARTITION BY c.secuencial
                                  ORDER BY c.precio_cobrado DESC, c.id_comanda) AS n
          FROM comanda c
          JOIN producto pr ON pr.id_producto = c.id_producto
         WHERE c.numero_evento = 150
           AND c.estado <> 'cancelada')
 WHERE n = 1
 ORDER BY secuencial
 LIMIT 10;

-- Q5 ¿Cuántas comandas y cuánto se cobró en cada mes de 2025, y a qué hora se levantó la primera de cada mes?
SELECT strftime('%Y-%m', fecha_hora, '-6 hours') AS mes,          -- <- era to_char(date_trunc('month', ... AT TIME ZONE ...), 'YYYY-MM')
       count(*)                 AS comandas,
       sum(precio_cobrado)      AS cobrado,
       min(fecha_hora_hora)     AS primera_hora
  FROM comanda
 WHERE fecha_hora_anio = 2025
   AND estado <> 'cancelada'
 GROUP BY 1
 ORDER BY 1;
