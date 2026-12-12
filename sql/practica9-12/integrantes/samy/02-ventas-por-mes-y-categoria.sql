-- Consulta propia 2. Comandas e importe vendido por mes y categoría.
SELECT c.fecha_hora_anio AS anio,
       c.fecha_hora_mes AS mes,
       p.categoria,
       count(*) AS comandas,
       round(sum(c.precio_cobrado), 2) AS importe_vendido
FROM comanda AS c
JOIN producto AS p
  ON p.id_producto = c.id_producto
WHERE c.estado <> 'cancelada'
GROUP BY c.fecha_hora_anio, c.fecha_hora_mes, p.categoria
ORDER BY anio, mes, importe_vendido DESC, p.categoria;
