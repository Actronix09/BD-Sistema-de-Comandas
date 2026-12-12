# Trabajo individual · Prácticas 9 a 12

**Integrante:** Hernandez Barrios Samuel Rodrigo  
**Boleta:** 2026630008  
**Proyecto:** Sistema de Comandas Profesional

## Tres consultas propias

Las escribí sobre las comandas y los pagos del sistema. El SQL ejecutable está en [`sql/practica9-12/integrantes/samy/`](../../../sql/practica9-12/integrantes/samy/), y la salida completa está en [`samy-consultas.txt`](../../../evidencias/practica9-12/integrantes/samy-consultas.txt).

### Consulta 1. Eventos con pagos cuya propina supera la media del evento

**Pregunta.** ¿En qué eventos hubo pagos con una propina mayor que el promedio de propinas de ese mismo evento?

La subconsulta calcula la media para el evento del pago exterior. Está correlacionada porque compara `p2.numero_evento` con `p.numero_evento`; así cada pago se compara con sus compañeros del mismo evento y no con la media de toda la base. Después agrupo los pagos que superan ese valor para mostrar cuántos hay por evento.

```sql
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
```

La consulta devuelve **224 eventos**. En el evento 1, por ejemplo, 19 pagos superan la media de propina de ese evento.

### Consulta 2. Ventas por mes y categoría

**Pregunta.** ¿Cuántas comandas no canceladas y cuánto importe se registraron por mes y categoría de producto?

Agrupo con las columnas de fecha que el esquema deriva en la zona `America/Mexico_City`. Excluyo las comandas canceladas porque no representan consumo cobrado.

```sql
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
```

La salida tiene **141 grupos mes-categoría**. En enero de 2023, bebidas suma 597 comandas y $38,435.00; alimentos, 380 y $26,070.00.

### Consulta 3. Los productos más pedidos de cada categoría

**Pregunta.** ¿Cuáles son los tres productos más pedidos de cada categoría y qué importe generaron?

Primero cuento las comandas no canceladas por producto. Luego `RANK()` ordena los productos dentro de su categoría; conservo los empates que queden en el tercer puesto.

```sql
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
```

La salida conserva **9 filas**, tres por categoría. En alimentos, Choripán y Torta de bistec empatan en el primer puesto con 224 comandas cada uno.

## Explicación de un disparador del equipo: `tg_producto_auditoria`

Este disparador conserva el historial de los cambios al catálogo de productos. Se ejecuta **después de cada inserción, actualización o borrado** en `producto` y llama a la función `auditar()`. La función toma la clave del producto y registra en `bitacora` la operación, el usuario de la conexión, el usuario de la aplicación si la sesión lo declaró, y los valores afectados.

En una inserción guarda la fila nueva; en un borrado, la fila anterior. En una actualización compara `OLD` con `NEW` y solo guarda las columnas que cambiaron. Si el `UPDATE` no modifica nada, no agrega una entrada. Es por fila porque el historial debe identificar cada producto afectado. Una restricción `CHECK` no puede insertar datos en otra tabla, y hacerlo desde la aplicación dejaría fuera los cambios ejecutados directamente en PostgreSQL.

La definición y sus pruebas están en [`disparadores.md`](../disparadores.md) y [`42-disparadores.sql`](../../../sql/practica9-12/pruebas/42-disparadores.sql). El experimento confirma que el `UPDATE` registra el precio anterior y nuevo, mientras que un cambio sin diferencias deja intacta la bitácora.

**Firma:** Hernandez Barrios Samuel Rodrigo · 11-Diciembre-2026
