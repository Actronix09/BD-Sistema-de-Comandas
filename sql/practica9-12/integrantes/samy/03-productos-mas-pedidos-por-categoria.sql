-- Consulta propia 3. Tres productos más pedidos de cada categoría, con empates.
WITH ventas_producto AS (
    SELECT p.categoria,
           p.id_producto,
           p.nombre,
           count(*) AS veces_pedido,
           sum(c.precio_cobrado) AS importe_vendido
    FROM producto AS p
    JOIN comanda AS c
      ON c.id_producto = p.id_producto
    WHERE c.estado <> 'cancelada'
    GROUP BY p.categoria, p.id_producto, p.nombre
),
clasificacion AS (
    SELECT categoria,
           id_producto,
           nombre,
           veces_pedido,
           importe_vendido,
           rank() OVER (
               PARTITION BY categoria
               ORDER BY veces_pedido DESC
           ) AS puesto
    FROM ventas_producto
)
SELECT categoria,
       nombre,
       veces_pedido,
       round(importe_vendido, 2) AS importe_vendido,
       puesto
FROM clasificacion
WHERE puesto <= 3
ORDER BY categoria, puesto, nombre;
