# Ejercicio 3.1. Consultas sobre el proyecto propio

Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)

Escribimos 30 consultas sobre el Sistema de Comandas, todas contra el esquema `public` y sin depender de nada de las otras partes. Cada una está en `sql/practica9-12/consultas/` y `correr.sh` las ejecuta en orden; la salida completa quedó en `evidencias/practica9-12/3.1-consultas.txt`. Para que el resultado se pueda comprobar a mano, casi siempre acotamos a un evento chico: el 92 (5 cuentas, 4 mesas) y el 173 (6 cuentas, 4 mesas). Los resultados de abajo son tal cual los devolvió la base.

## Resumen

| Tema | Consultas | Filas |
|---|---|---|
| Proyección, duplicados y orden | 01, 02 | 15, 6 |
| Condiciones (LIKE, BETWEEN, IN, NULL) | 03, 04, 05 | 5, 7, 1 |
| Funciones agregadas | 06, 07, 08 | 1, 1, 1 |
| Agrupación | 09, 10, 11 | 3, 2, 2 |
| Reunión | 12, 13, 14, 15, 16 | 8, 10, 22, 2, 5 |
| Operaciones de conjuntos | 17, 18, 19 | 4, 1, 5 |
| Subconsultas en WHERE | 20, 21, 22 | 11, 4, 1 |
| Subconsultas en FROM | 23, 24 | 8, 5 |
| Subconsultas correlacionadas | 25, 26, 27 | 4, 4, 1 |
| Consultas analíticas | 28, 29, 30 | 3, 17, 7 |

Las dos consultas donde una reunión interna perdería filas son la **13** (9 eventos programados sin cuentas: la interna daría 1 fila y la externa da 10) y la **14** (2 productos de dulcería sin pedidos: la interna daría 20 filas y la externa da 22).

## Proyección, duplicados y orden

### 01. ¿Qué combinaciones de tipo y estado de evento hay en 2026?

`01-tipos-y-estados-2026.sql`

```sql
SELECT DISTINCT tipo_evento, estado
  FROM evento
 WHERE fecha_anio = 2026
 ORDER BY tipo_evento, estado DESC;
```

| tipo_evento | estado |
|---|---|
| Baile | programado |
| Baile | finalizado |
| Bautizo | finalizado |
| Boda | programado |
| Boda | finalizado |
| Cumpleaños | programado |
| Cumpleaños | finalizado |
| Empresarial | finalizado |
| Graduación | finalizado |
| Posada | programado |
| Posada | finalizado |
| Posada | en_curso |
| Posada | cancelado |
| XV años | programado |
| XV años | finalizado |

**15 filas.** Los 60 eventos de 2026 caen en 15 combinaciones; `count(DISTINCT (tipo_evento, estado))` sobre el mismo filtro da 15. A mano: los ocho tipos aparecen como finalizados, los programados son Baile, Boda, Cumpleaños, Posada y XV años, y los dos cancelados y el que sigue en curso son Posadas. El orden sale como pedimos: tipo ascendente y, dentro del tipo, estado descendente (programado, finalizado, en_curso, cancelado).

### 02. ¿Qué nombres de cuenta se usaron en los eventos 92 y 173?

`02-nombres-de-cuenta.sql`

```sql
SELECT DISTINCT nombre
  FROM cuenta
 WHERE numero_evento IN (92, 173)
 ORDER BY nombre;
```

| nombre |
|---|
| Compañeros |
| Familia |
| Invitados |
| Primos |
| Tíos |
| Vecinos |

**6 filas.** Los eventos 92 y 173 suman 11 cuentas (5 y 6) y sin `DISTINCT` salen 11 renglones; con él quedan 6 nombres, los que vimos al listar las cuentas de ambos.

## Condiciones (LIKE, BETWEEN, IN, NULL)

### 03. ¿Qué ingredientes con queso están por debajo de su stock mínimo?

`03-queso-bajo-minimo.sql`

```sql
SELECT nombre, unidad_medida, stock_actual, stock_minimo
  FROM ingrediente
 WHERE nombre LIKE 'Queso%'
   AND stock_actual < stock_minimo
 ORDER BY nombre;
```

| nombre | unidad_medida | stock_actual | stock_minimo |
|---|---|---|---|
| Queso | g | 4252.780 | 8505.560 |
| Queso Oaxaca | g | 48.150 | 96.300 |
| Queso amarillo líquido | g | 766.000 | 1532.000 |
| Queso cotija | g | 173.750 | 347.500 |
| Queso panela | g | 190.375 | 380.750 |

**5 filas.** Hay 6 ingredientes que empiezan con «Queso» y 5 están bajo mínimo; el sexto es Queso manchego (509.400 contra 169.800), que el filtro deja fuera con razón. En total hay 67 ingredientes bajo mínimo, así que `LIKE` sí está recortando.

### 04. ¿Qué bodas, XV años y bailes caen entre el 1 de noviembre y el 31 de diciembre de 2026?

`04-eventos-fin-de-2026.sql`

```sql
SELECT numero_evento, fecha, tipo_evento, estado, numero_asistentes
  FROM evento
 WHERE fecha BETWEEN '2026-11-01' AND '2026-12-31'
   AND tipo_evento IN ('Boda', 'XV años', 'Baile')
 ORDER BY fecha;
```

| numero_evento | fecha | tipo_evento | estado | numero_asistentes |
|---|---|---|---|---|
| 232 | 2026-11-08 | Boda | programado | 271 |
| 234 | 2026-11-18 | Baile | programado | 84 |
| 236 | 2026-12-01 | Boda | programado | 259 |
| 237 | 2026-12-09 | XV años | programado | 175 |
| 238 | 2026-12-14 | Baile | programado | 57 |
| 239 | 2026-12-20 | Baile | programado | 119 |
| 240 | 2026-12-26 | XV años | programado | 156 |

**7 filas.** Del 231 al 240 hay 10 eventos; quitamos el 231 (Posada, aunque cae en rango), el 233 (Posada) y el 235 (Cumpleaños) por el `IN`, y quedan 7. `BETWEEN` incluye los dos extremos: el 236 es del 1 de diciembre.

### 05. ¿Cuántos pagos del evento 92 no llevan propina?

`05-pagos-sin-propina.sql`

```sql
SELECT count(*)                                      AS pagos,
       count(*) FILTER (WHERE monto_propina IS NULL) AS con_is_null,
       count(*) FILTER (WHERE monto_propina = NULL)  AS con_igual_null,
       count(*) FILTER (WHERE monto_propina <> 0)    AS con_distinto_de_cero,
       count(*) FILTER (WHERE monto_propina IS NOT NULL) AS con_propina
  FROM pago
 WHERE numero_evento = 92;
```

| pagos | con_is_null | con_igual_null | con_distinto_de_cero | con_propina |
|---|---|---|---|---|
| 7 | 3 | 0 | 4 | 4 |

**1 fila.** Al listar los pagos del evento 92 vimos 7, de los cuales 3939, 3941 y 3942 no traen propina. `= NULL` devuelve 0 porque compara con «desconocido»; `<> 0` devuelve 4, o sea que los nulos desaparecen sin avisar; `IS NULL` es el único que cuenta bien.

## Funciones agregadas

### 06. ¿Cuánto se cobró en el evento 92 y cuánto de eso fue propina?

`06-pagos-del-evento-92.sql`

```sql
SELECT count(*)                                     AS pagos,
       count(monto_propina)                         AS pagos_con_propina,
       sum(monto)                                   AS cobrado,
       sum(monto_propina)                           AS propinas,
       avg(monto_propina)                           AS promedio_ignorando_nulos,
       avg(COALESCE(monto_propina, 0))              AS promedio_nulo_como_cero,
       min(monto_propina)                           AS propina_minima,
       max(monto_propina)                           AS propina_maxima
  FROM pago
 WHERE numero_evento = 92;
```

| pagos | pagos_con_propina | cobrado | propinas | promedio_ignorando_nulos | promedio_nulo_como_cero | propina_minima | propina_maxima |
|---|---|---|---|---|---|---|---|
| 7 | 4 | 1818.85 | 73.85 | 18.4625000000000000 | 10.5500000000000000 | 12.40 | 29.10 |

**1 fila.** Hicimos las cuentas a mano: los 7 montos suman 120 + 167.40 + 330 + 168 + 301.35 + 514.10 + 218 = 1,818.85; las cuatro propinas (12.40, 14.35, 29.10, 18.00) suman 73.85 y 73.85 / 4 = 18.4625. `COUNT(*)` cuenta 7 renglones pero `COUNT(monto_propina)` solo 4: los nulos no cuentan. `AVG` también los ignora (divide entre 4); si los tratamos como cero con `COALESCE` el promedio baja a 73.85 / 7 = 10.55.

### 07. ¿Cuántos productos hay, cuántos son variante de otro y qué rango de precios manejan?

`07-catalogo-de-productos.sql`

```sql
SELECT count(*)                       AS productos,
       count(id_producto_principal)   AS variantes,
       count(DISTINCT categoria)      AS categorias,
       min(precio)                    AS mas_barato,
       max(precio)                    AS mas_caro,
       round(avg(precio::numeric), 2) AS precio_promedio
  FROM producto;
```

| productos | variantes | categorias | mas_barato | mas_caro | precio_promedio |
|---|---|---|---|---|---|
| 214 | 83 | 3 | 5.00 | 200.00 | 62.31 |

**1 fila.** 214 productos son 131 sin producto principal y 83 variantes (lo confirmamos con `count(*) FILTER (WHERE id_producto_principal IS NULL)`). `COUNT(*)` da 214 y `COUNT(id_producto_principal)` da 83, la misma diferencia que en la consulta 06: la columna con nulos cuenta menos. El máximo (200) es el Alambre y el mínimo (5) es el Vaso escarchado, que vimos ordenando el catálogo por precio.

### 08. ¿Cuánto se ha vendido en el evento 232, que todavía no se celebra?

`08-evento-sin-comandas.sql`

```sql
SELECT count(*)              AS comandas,
       sum(precio_cobrado)   AS vendido,
       avg(precio_cobrado)   AS promedio,
       max(precio_cobrado)   AS la_mas_cara
  FROM comanda
 WHERE numero_evento = 232;
```

| comandas | vendido | promedio | la_mas_cara |
|---|---|---|---|
| 0 | (nulo) | (nulo) | (nulo) |

**1 fila.** El evento 232 está programado y no tiene comandas (`SELECT count(*) ...` da 0). `COUNT` sobre el conjunto vacío es 0, pero `SUM`, `AVG` y `MAX` son NULL, no 0: por eso en pantallas y reportes conviene un `COALESCE(sum(...), 0)`.

## Agrupación

### 09. ¿Qué meseros han recibido más de 1,400 pesos en propinas?

`09-meseros-con-mas-propinas.sql`

```sql
SELECT id_mesero_propina AS id_mesero,
       count(*)          AS pagos_con_propina,
       sum(monto_propina) AS propinas
  FROM pago
 WHERE monto_propina IS NOT NULL
 GROUP BY id_mesero_propina
HAVING sum(monto_propina) > 1400
 ORDER BY propinas DESC;
```

| id_mesero | pagos_con_propina | propinas |
|---|---|---|
| 2 | 66 | 1526.48 |
| 127 | 58 | 1441.50 |
| 85 | 60 | 1413.78 |

**3 filas.** Coincide con `v_mesero.propinas_acumuladas`: el 2 tiene 1,526.48, el 127 tiene 1,441.50 y el 85 tiene 1,413.78; el siguiente es el 77 con 1,383.46, que no pasa de 1,400. `HAVING` se usa porque la condición es sobre la suma de cada mesero, algo que `WHERE` no puede ver.

### 10. ¿Qué cuentas del evento 92 tienen al menos 8 comandas sin contar las canceladas?

`10-where-contra-having.sql`

```sql
SELECT secuencial, count(*) AS comandas_vigentes
  FROM comanda
 WHERE numero_evento = 92
   AND estado <> 'cancelada'      -- WHERE filtra comandas antes de agrupar
 GROUP BY secuencial
HAVING count(*) >= 8             -- HAVING filtra cuentas ya agrupadas
 ORDER BY secuencial;
```

| secuencial | comandas_vigentes |
|---|---|
| 3 | 8 |
| 4 | 8 |

**2 filas.** Aquí la diferencia se ve con un caso: la cuenta 92-2 tiene 8 comandas, pero una (la Caguama León, 15170) está cancelada. Sin el `WHERE` contaría 8 y pasaría el `HAVING`; con él cuenta 7 y queda fuera. El `WHERE` quita renglones antes de agrupar y el `HAVING` quita grupos después de contar. Las cuentas 3 y 4 tienen 8 comandas vigentes (lo vimos al listar el evento).

### 11. En el evento 231, que sigue en curso, ¿en qué estados hay 40 comandas o más?

`11-comandas-por-estado.sql`

```sql
SELECT estado, count(*) AS comandas
  FROM comanda
 WHERE numero_evento = 231
 GROUP BY estado
HAVING count(*) >= 40
 ORDER BY comandas DESC;
```

| estado | comandas |
|---|---|
| pendiente | 55 |
| en_preparacion | 43 |

**2 filas.** Sin el `HAVING`, el mismo `GROUP BY` devuelve cuatro estados: pendiente 55, en_preparacion 43, lista 37 y entregada 35. Con `>= 40` quedan los dos primeros. Los cuatro conteos más las 2 canceladas suman 172, que son todas las comandas del evento.

## Reunión

### 12. ¿Qué productos pidió la cuenta 92-2 y a qué precio de catálogo?

`12-productos-de-una-cuenta.sql`

```sql
SELECT c.id_comanda, p.nombre, p.precio AS precio_catalogo, c.precio_cobrado, c.estado
  FROM comanda c
  JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92
   AND c.secuencial = 2
 ORDER BY c.id_comanda;
```

| id_comanda | nombre | precio_catalogo | precio_cobrado | estado |
|---|---|---|---|---|
| 15166 | Licuado de papaya | 60.00 | 60.00 | entregada |
| 15167 | Caguama Victoria | 90.00 | 90.00 | entregada |
| 15168 | Maruchan de piquín | 35.00 | 35.00 | entregada |
| 15169 | Sidral de 3 L fría | 100.00 | 100.00 | entregada |
| 15170 | Caguama León | 90.00 | 90.00 | cancelada |
| 15171 | Licuado de plátano | 30.00 | 30.00 | entregada |
| 15172 | Sidral de 3 L fría | 100.00 | 100.00 | entregada |
| 15173 | Copa de Torres 10 | 70.00 | 70.00 | entregada |

**8 filas.** Son las 8 comandas de la cuenta 92-2 que vimos directo en `comanda`; el precio cobrado coincide con el de catálogo en todas y suman 575.00, igual que `sum(precio_cobrado)` de esa cuenta. Aquí la reunión interna no pierde nada porque toda comanda tiene un producto (llave foránea).

### 13. ¿Cuántas cuentas tiene cada evento desde el 231, incluidos los que aún no se celebran?

`13-cuentas-por-evento-fin-de-2026.sql`

```sql
SELECT e.numero_evento, e.fecha, e.estado, count(c.secuencial) AS cuentas
  FROM evento e
  LEFT JOIN cuenta c ON c.numero_evento = e.numero_evento
 WHERE e.numero_evento >= 231
 GROUP BY e.numero_evento, e.fecha, e.estado
 ORDER BY e.numero_evento;
```

| numero_evento | fecha | estado | cuentas |
|---|---|---|---|
| 231 | 2026-11-03 | en_curso | 29 |
| 232 | 2026-11-08 | programado | 0 |
| 233 | 2026-11-15 | programado | 0 |
| 234 | 2026-11-18 | programado | 0 |
| 235 | 2026-11-25 | programado | 0 |
| 236 | 2026-12-01 | programado | 0 |
| 237 | 2026-12-09 | programado | 0 |
| 238 | 2026-12-14 | programado | 0 |
| 239 | 2026-12-20 | programado | 0 |
| 240 | 2026-12-26 | programado | 0 |

**10 filas.** **Aquí la interna pierde filas.** Con `JOIN` solo saldría el evento 231 (29 cuentas, las 29 cuentas abiertas que hay en total); los 9 eventos programados, que ya tienen mesas pero todavía no cuentas, desaparecerían. Con `LEFT JOIN` los conservamos con 0. Usamos `count(c.secuencial)` y no `count(*)`, porque `count(*)` daría 1 en los renglones sin cuenta.

### 14. ¿Cuántas veces se ha pedido cada producto de dulcería?

`14-dulceria-y-sus-pedidos.sql`

```sql
SELECT p.id_producto, p.nombre, count(c.id_comanda) AS veces_pedido
  FROM producto p
  LEFT JOIN comanda c ON c.id_producto = p.id_producto
 WHERE p.categoria = 'dulceria'
 GROUP BY p.id_producto, p.nombre
 ORDER BY veces_pedido, p.id_producto;
```

| id_producto | nombre | veces_pedido |
|---|---|---|
| 39 | Papas | 0 |
| 44 | Churritos | 0 |
| 207 | Cacahuates japoneses | 96 |
| 210 | Alegrías | 99 |
| 204 | Paleta de caramelo | 103 |
| 203 | Bolsa de gomitas | 104 |
| 214 | Malvaviscos con chocolate | 106 |
| 209 | Obleas con cajeta | 108 |
| 208 | Pepitas saladas | 109 |
| 205 | Barra de chocolate | 110 |
| 213 | Palanquetas | 110 |
| 206 | Cacahuates salados | 111 |
| 212 | Tamarindos enchilados | 114 |
| 211 | Mazapán de cacahuate | 115 |
| 41 | Papas adobadas | 175 |
| 37 | Plato botana de fritura | 194 |
| 46 | Churritos con chile | 194 |
| 47 | Palomitas de microondas | 207 |
| 40 | Papas naturales | 209 |
| 42 | Papas con queso | 210 |
| 45 | Churritos naturales | 219 |
| 43 | Papas con limón | 226 |

**22 filas.** **Aquí la interna pierde filas.** Con `JOIN` saldrían 20 productos y faltarían Papas (39) y Churritos (44): son productos base cuyas variantes sí se piden pero ellos nunca. La externa los trae con 0, que es justo lo que queríamos ver. Los 22 coinciden con los de dulcería en el catálogo.

### 15. En el evento 173, ¿qué pares de cuentas comparten mesa?

`15-cuentas-en-la-misma-mesa.sql`

```sql
SELECT a.numero_mesa,
       a.secuencial AS cuenta_a, a.nombre AS nombre_a,
       b.secuencial AS cuenta_b, b.nombre AS nombre_b
  FROM cuenta a
  JOIN cuenta b ON b.numero_evento = a.numero_evento
               AND b.numero_mesa   = a.numero_mesa
               AND b.secuencial    > a.secuencial
 WHERE a.numero_evento = 173
 ORDER BY a.numero_mesa, a.secuencial;
```

| numero_mesa | cuenta_a | nombre_a | cuenta_b | nombre_b |
|---|---|---|---|---|
| 3 | 3 | Familia | 4 | Compañeros |
| 4 | 5 | Tíos | 6 | Familia |

**2 filas.** En el listado del evento 173 la mesa 3 tiene las cuentas 3 (Familia) y 4 (Compañeros), y la mesa 4 las cuentas 5 (Tíos) y 6 (Familia); las mesas 1 y 2 tienen una sola. Con `b.secuencial > a.secuencial` cada pareja sale una vez y ninguna cuenta se junta consigo misma.

### 16. En el evento 92, ¿qué mesero atendió cada cuenta y de qué tipo de evento se trata?

`16-cuentas-con-su-mesero.sql`

```sql
SELECT e.numero_evento, e.tipo_evento, c.secuencial, c.nombre AS cuenta,
       m.numero_mesa, u.nombre AS mesero
  FROM evento e
  JOIN mesa    m ON m.numero_evento = e.numero_evento
  JOIN cuenta  c ON c.numero_evento = m.numero_evento
                AND c.numero_mesa   = m.numero_mesa
  JOIN usuario u ON u.id_usuario    = m.id_mesero
 WHERE e.numero_evento = 92
 ORDER BY c.secuencial;
```

| numero_evento | tipo_evento | secuencial | cuenta | numero_mesa | mesero |
|---|---|---|---|---|---|
| 92 | Cumpleaños | 1 | Primos | 1 | Rosa Sánchez Cruz |
| 92 | Cumpleaños | 2 | Familia | 2 | Julia Reyes Díaz |
| 92 | Cumpleaños | 3 | Invitados | 2 | Julia Reyes Díaz |
| 92 | Cumpleaños | 4 | Invitados | 3 | Ana Díaz Mendoza |
| 92 | Cumpleaños | 5 | Vecinos | 4 | Saúl García García |

**5 filas.** Son las 5 cuentas del evento 92. La mesa 2 tiene dos cuentas y las dos salen con Julia Reyes Díaz (id 103, quien también aparece como `id_mesero_propina` en los pagos de esa mesa). Los cuatro nombres son los mismos que devuelve la consulta 21.

## Operaciones de conjuntos

### 17. ¿Qué productos pidieron las cuentas 92-1 y 92-5, sin repetir?

`17-productos-de-dos-cuentas.sql`

```sql
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 1
UNION
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 5
 ORDER BY id_producto;
```

| id_producto | nombre |
|---|---|
| 7 | Tacos campechanos con queso |
| 16 | Choripán |
| 119 | Copa de Torres 10 |
| 129 | Tostadas de pollo |

**4 filas.** La cuenta 92-1 pidió los productos 16 y 119 y la 92-5 pidió 7, 119 y 129: son 5 renglones, pero el 119 (Copa de Torres 10) se repite, así que `UNION` deja 4. Con `UNION ALL` serían 5.

### 18. ¿Qué productos pidieron a la vez las cuentas 92-3 y 92-4?

`18-productos-en-ambas-cuentas.sql`

```sql
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 3
INTERSECT
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 4
 ORDER BY id_producto;
```

| id_producto | nombre |
|---|---|
| 85 | Té |

**1 fila.** Las comandas de la cuenta 92-3 incluyen el 85 (Té) y las de la 92-4 también; no comparten ningún otro producto.

### 19. ¿Qué productos entregó la cuenta 92-2 que la 92-1 no pidió?

`19-productos-solo-en-una-cuenta.sql`

```sql
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 2
   AND c.estado <> 'cancelada'
EXCEPT
SELECT p.id_producto, p.nombre
  FROM comanda c JOIN producto p ON p.id_producto = c.id_producto
 WHERE c.numero_evento = 92 AND c.secuencial = 1
   AND c.estado <> 'cancelada'
 ORDER BY id_producto;
```

| id_producto | nombre |
|---|---|
| 13 | Maruchan de piquín |
| 71 | Sidral de 3 L fría |
| 104 | Caguama Victoria |
| 192 | Licuado de plátano |
| 194 | Licuado de papaya |

**5 filas.** La cuenta 92-2 pidió 13, 71 (dos veces), 104, 119, 192 y 194, y la 92-1 pidió 16 y 119. Al restar queda 13, 71, 104, 192 y 194; el 71 sale una sola vez porque `EXCEPT` también elimina repetidos. Filtramos las canceladas para que no entre la Caguama León (106).

## Subconsultas en WHERE

### 20. ¿Qué productos de dulcería cuestan más que el precio promedio de la dulcería?

`20-dulces-sobre-el-promedio.sql`

```sql
SELECT id_producto, nombre, precio
  FROM producto
 WHERE categoria = 'dulceria'
   AND precio > (SELECT avg(precio::numeric)
                   FROM producto
                  WHERE categoria = 'dulceria')
 ORDER BY precio DESC, nombre;
```

| id_producto | nombre | precio |
|---|---|---|
| 47 | Palomitas de microondas | 50.00 |
| 207 | Cacahuates japoneses | 40.00 |
| 209 | Obleas con cajeta | 40.00 |
| 205 | Barra de chocolate | 35.00 |
| 206 | Cacahuates salados | 35.00 |
| 39 | Papas | 30.00 |
| 41 | Papas adobadas | 30.00 |
| 43 | Papas con limón | 30.00 |
| 42 | Papas con queso | 30.00 |
| 40 | Papas naturales | 30.00 |
| 208 | Pepitas saladas | 30.00 |

**11 filas.** El promedio de los 22 productos de dulcería es 25.23 (`SELECT avg(precio)` aparte) y 11 de ellos cuestan 30 o más; los otros 11 cuestan 25 o menos. La subconsulta devuelve una sola fila y una sola columna, por eso se puede usar con `>`.

### 21. ¿Cómo se llaman los meseros que tuvieron mesa en el evento 92?

`21-meseros-del-evento-92.sql`

```sql
SELECT id_usuario, nombre
  FROM usuario
 WHERE id_usuario IN (SELECT id_mesero
                        FROM mesa
                       WHERE numero_evento = 92)
 ORDER BY id_usuario;
```

| id_usuario | nombre |
|---|---|
| 2 | Saúl García García |
| 29 | Rosa Sánchez Cruz |
| 98 | Ana Díaz Mendoza |
| 103 | Julia Reyes Díaz |

**4 filas.** Los cuatro ids son los de las mesas 1 a 4 del evento 92 (29, 103, 98 y 2); la subconsulta devuelve varias filas, por eso usamos `IN` y no `=`.

### 22. ¿Qué alimentos cuestan más que cualquier bebida?

`22-alimentos-mas-caros-que-toda-bebida.sql`

```sql
SELECT id_producto, nombre, precio
  FROM producto
 WHERE categoria = 'alimentos'
   AND precio > ALL (SELECT precio
                       FROM producto
                      WHERE categoria = 'bebidas')
 ORDER BY precio DESC, nombre;
```

| id_producto | nombre | precio |
|---|---|---|
| 35 | Alambre | 200.00 |

**1 fila.** La bebida más cara es el Cubetazo de 6 cervezas con 180.00 (`max(precio)` aparte) y el único alimento arriba de eso es el Alambre con 200.00; los de 120 pesos no pasan. `> ALL` pide ser mayor que cada precio de la subconsulta, no solo que alguno.

## Subconsultas en FROM

### 23. En 2026, ¿cuánto gasta en promedio una cuenta según el tipo de evento?

`23-gasto-promedio-por-tipo.sql`

```sql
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
```

| tipo_evento | cuentas | gasto_promedio_por_cuenta |
|---|---|---|
| Baile | 182 | 319.01 |
| Graduación | 239 | 312.53 |
| XV años | 289 | 309.12 |
| Posada | 248 | 300.26 |
| Cumpleaños | 162 | 299.69 |
| Empresarial | 330 | 299.17 |
| Bautizo | 130 | 295.77 |
| Boda | 103 | 293.69 |

**8 filas.** Con `AVG(SUM(...))` directo PostgreSQL protesta («aggregate function calls cannot be nested»), así que primero sumamos por cuenta en la tabla derivada y luego promediamos por tipo. Comparamos contra `v_cuenta.total_acumulado` agrupado por tipo de evento en 2026 y salen las mismas 8 filas, con los mismos conteos y promedios.

### 24. En el evento 173, ¿cuántas cuentas pidieron 3, 4, 5... comandas?

`24-cuentas-por-numero-de-comandas.sql`

```sql
SELECT n.comandas, count(*) AS cuentas
  FROM (SELECT secuencial, count(*) AS comandas
          FROM comanda
         WHERE numero_evento = 173
         GROUP BY secuencial) n
 GROUP BY n.comandas
 ORDER BY n.comandas;
```

| comandas | cuentas |
|---|---|
| 3 | 2 |
| 4 | 1 |
| 5 | 1 |
| 7 | 1 |
| 8 | 1 |

**5 filas.** En el evento 173 las comandas por cuenta son 4, 5, 8, 3, 3 y 7 (canceladas incluidas): dos cuentas con 3 y una de cada otro número, como muestra el resultado. Es una pregunta sobre conteos de conteos, que necesita la tabla derivada.

## Subconsultas correlacionadas

### 25. En el evento 92, ¿qué cuentas tienen al menos un pago con propina?

`25-cuentas-con-propina.sql`

```sql
SELECT c.secuencial, c.nombre, c.numero_mesa
  FROM cuenta c
 WHERE c.numero_evento = 92
   AND EXISTS (SELECT 1
                 FROM pago p
                WHERE p.numero_evento = c.numero_evento
                  AND p.secuencial    = c.secuencial
                  AND p.monto_propina IS NOT NULL)
 ORDER BY c.secuencial;
```

| secuencial | nombre | numero_mesa |
|---|---|---|
| 2 | Familia | 2 |
| 3 | Invitados | 2 |
| 4 | Invitados | 3 |
| 5 | Vecinos | 4 |

**4 filas.** La cuenta 92-1 solo tiene el pago 3939 sin propina; las demás tienen al menos un pago con ella (3940, 3943, 3944 y 3945), así que quedan 2, 3, 4 y 5.

### 26. ¿Qué alimentos del menú no se han pedido nunca?

`26-alimentos-sin-pedir.sql`

```sql
SELECT p.id_producto, p.nombre, p.precio
  FROM producto p
 WHERE p.categoria = 'alimentos'
   AND NOT EXISTS (SELECT 1
                     FROM comanda c
                    WHERE c.id_producto = p.id_producto)
 ORDER BY p.id_producto;
```

| id_producto | nombre | precio |
|---|---|---|
| 1 | Tacos | 30.00 |
| 10 | Maruchan | 35.00 |
| 17 | Tortas | 50.00 |
| 32 | Ensalada | 80.00 |

**4 filas.** Son los cuatro productos base del menú (Tacos, Maruchan, Tortas y Ensalada): tienen 6, 3, 7 y 2 variantes respectivamente y 0 comandas propias, porque lo que se pide siempre es una variante. Es la misma idea de la consulta 14 pero con `NOT EXISTS`.

### 27. ¿Qué eventos de 2026 pidieron todos los productos que habían acordado?

`27-eventos-que-pidieron-todo-lo-acordado.sql`

```sql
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
```

| numero_evento | fecha | tipo_evento |
|---|---|---|
| 198 | 2026-04-15 | XV años |

**1 fila.** Es una división: «no existe un producto acordado que no se haya pedido». De los 37 eventos de 2026 con acuerdo, solo el 198 cubrió los 4 productos acordados (36, 70, 96 y 105), lo comprobamos contando los distintos pedidos de esos ids en `comanda`. El primer `EXISTS` evita que entren los 23 eventos sin acuerdo, para los que la condición se cumpliría «por vacío».

## Consultas analíticas

### 28. En el evento 173, ¿qué cuentas gastaron más que el promedio del evento?

`28-cuentas-sobre-el-promedio-del-evento.sql`

```sql
WITH total_cuenta AS (
    SELECT secuencial, sum(precio_cobrado) AS total
      FROM comanda
     WHERE numero_evento = 173
       AND estado <> 'cancelada'
     GROUP BY secuencial
), promedio AS (
    SELECT avg(total) AS prom FROM total_cuenta
)
SELECT t.secuencial, t.total, round(p.prom, 2) AS promedio_evento
  FROM total_cuenta t
  CROSS JOIN promedio p
 WHERE t.total > p.prom
 ORDER BY t.total DESC;
```

| secuencial | total | promedio_evento |
|---|---|---|
| 3 | 530.00 | 308.33 |
| 6 | 455.00 | 308.33 |
| 2 | 350.00 | 308.33 |

**3 filas.** El 173 tiene 6 cuentas; sin las 3 comandas canceladas suman 295 + 350 + 530 + 155 + 65 + 455 = 1,850, que entre 6 da 308.33. Las que lo superan son 3, 6 y 2. Los totales por cuenta coinciden con `v_cuenta.total_acumulado`.

### 29. ¿Cuáles son los dos productos más caros de cada categoría, con empates?

`29-los-dos-mas-caros-por-categoria.sql`

```sql
SELECT categoria, nombre, precio, lugar
  FROM (SELECT categoria, nombre, precio,
               RANK() OVER (PARTITION BY categoria
                            ORDER BY precio DESC) AS lugar
          FROM producto) r
 WHERE lugar <= 2
 ORDER BY categoria, lugar, nombre;
```

| categoria | nombre | precio | lugar |
|---|---|---|---|
| alimentos | Alambre | 200.00 | 1 |
| alimentos | Alambre, media orden | 120.00 | 2 |
| alimentos | Burritos de res | 120.00 | 2 |
| alimentos | Enchiladas de nopales | 120.00 | 2 |
| alimentos | Gorditas de champiñones | 120.00 | 2 |
| alimentos | Molletes de res | 120.00 | 2 |
| alimentos | Quesadillas de champiñones | 120.00 | 2 |
| alimentos | Sopes de frijol | 120.00 | 2 |
| alimentos | Sopes de nopales | 120.00 | 2 |
| alimentos | Tostadas de res | 120.00 | 2 |
| bebidas | Cubetazo de 6 cervezas | 180.00 | 1 |
| bebidas | Caguama Modelo Especial preparada | 110.00 | 2 |
| bebidas | Caguama Modelo preparada | 110.00 | 2 |
| bebidas | Licuado de mango | 110.00 | 2 |
| dulceria | Palomitas de microondas | 50.00 | 1 |
| dulceria | Cacahuates japoneses | 40.00 | 2 |
| dulceria | Obleas con cajeta | 40.00 | 2 |

**17 filas.** Con `RANK` los empates comparten lugar: en alimentos nueve productos cuestan 120 y todos son lugar 2; en bebidas hay tres a 110 y en dulcería dos a 40. Con `ROW_NUMBER` solo veríamos uno por categoría y perderíamos los empates. Comprobamos con `max(precio)` por categoría (200, 180 y 50).

### 30. En el evento 173, ¿cuánto llevaba cobrado el salón después de cada pago?

`30-pagos-acumulados-del-evento.sql`

```sql
SELECT numero_pago, secuencial, monto,
       sum(monto) OVER (ORDER BY numero_pago) AS acumulado
  FROM pago
 WHERE numero_evento = 173
 ORDER BY numero_pago;
```

| numero_pago | secuencial | monto | acumulado |
|---|---|---|---|
| 7222 | 1 | 87.00 | 87.00 |
| 7223 | 1 | 208.00 | 295.00 |
| 7224 | 2 | 350.00 | 645.00 |
| 7225 | 3 | 593.60 | 1238.60 |
| 7226 | 4 | 155.00 | 1393.60 |
| 7227 | 5 | 72.80 | 1466.40 |
| 7228 | 6 | 505.05 | 1971.45 |

**7 filas.** Los 7 pagos del evento 173 los vimos arriba y el acumulado final, 1,971.45, es igual a `sum(monto)` del evento. Cada renglón es el anterior más su monto (87 + 208 = 295; 295 + 350 = 645...).
