# Ejercicio 3.3 · Rendimiento

Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)

La pregunta de este ejercicio es muy cotidiana: ¿cuánto cambia el tiempo de una consulta cuando le damos un índice? Es como buscar un tema en un libro: sin índice hojeamos todas las páginas, con índice vamos directo a las que importan. Lo comprobamos con números reales en PostgreSQL 16.4.

Todo sale de un solo script que se puede repetir (`sql/practica9-12/rendimiento/3.3-rendimiento.sql`) y la salida completa está en `evidencias/practica9-12/3.3-rendimiento.txt`.

> `EXPLAIN` no forma parte de ANSI SQL. Cada gestor lo escribe a su manera (`EXPLAIN ANALYZE` en PostgreSQL, `EXPLAIN QUERY PLAN` en SQLite, `SET STATISTICS` o el plan gráfico en SQL Server) y el formato, los nombres de los operadores y los números cambian de uno a otro. Todo lo que sigue es de PostgreSQL.

## 1. La tabla

Con las 37,500 comandas de la base real no alcanza para ver diferencia, así que decidimos generar **300,000 comandas** en una tabla aparte, `comanda_masiva`. Tiene la misma forma que `comanda`, pero sin disparadores ni claves foráneas para poder cargarla de golpe. Los datos no son inventados de cero: cada renglón toma al azar un evento, un mesero y un producto **reales** de la base y cobra el precio del producto; el 95 % salen entregadas y el 5 % canceladas. Con `setseed` la tabla queda igual en cada corrida.

| Dato | Valor |
|---|---|
| Renglones | 300,000 |
| Productos distintos | 214 |
| Tamaño de la tabla | 24 MB |
| Llave primaria (`id_comanda`) | 6600 kB |

## 2. La consulta

> ¿Cuántas comandas tuvo un producto y cuánto se cobró por él?

```sql
SELECT count(*) AS comandas, sum(precio_cobrado) AS cobrado
  FROM comanda_masiva
 WHERE id_producto = 57;
```

Con 214 productos, cada uno tiene cerca del 0.5 % de los renglones (el 57 tiene 1,429). Es un filtro selectivo, justo el caso en que un índice debe ayudar.

## 3. Antes del índice

Corrimos `ANALYZE comanda_masiva` y luego `EXPLAIN (ANALYZE, BUFFERS)`:

```
 Finalize Aggregate  (cost=5658.62..5658.64 rows=1 width=40) (actual time=10.348..13.157 rows=1 loops=1)
   Buffers: shared hit=3093
   ->  Gather  (cost=5658.40..5658.61 rows=2 width=40) (actual time=10.240..13.146 rows=3 loops=1)
         Workers Planned: 2
         Workers Launched: 2
         Buffers: shared hit=3093
         ->  Partial Aggregate  (cost=4658.40..4658.41 rows=1 width=40) (actual time=7.546..7.546 rows=1 loops=3)
               Buffers: shared hit=3093
               ->  Parallel Seq Scan on comanda_masiva  (cost=0.00..4655.50 rows=579 width=5) (actual time=0.021..7.466 rows=476 loops=3)
                     Filter: (id_producto = 57)
                     Rows Removed by Filter: 99524
                     Buffers: shared hit=3093
 Planning:
   Buffers: shared hit=24
 Planning Time: 0.152 ms
 Execution Time: 13.201 ms
```

El operador clave es **Parallel Seq Scan**: PostgreSQL leyó las 3,093 páginas de la tabla (en tres procesos) y descartó 99,524 renglones por proceso para quedarse con unos 476. Lee todo para encontrar muy poco.

## 4. Después del índice

```sql
CREATE INDEX ix_comanda_masiva_producto ON comanda_masiva (id_producto);
ANALYZE comanda_masiva;
```

```
 Aggregate  (cost=2528.70..2528.71 rows=1 width=40) (actual time=0.994..0.994 rows=1 loops=1)
   Buffers: shared hit=1165 read=4
   ->  Bitmap Heap Scan on comanda_masiva  (cost=19.26..2521.71 rows=1398 width=5) (actual time=0.267..0.898 rows=1429 loops=1)
         Recheck Cond: (id_producto = 57)
         Heap Blocks: exact=1165
         Buffers: shared hit=1165 read=4
         ->  Bitmap Index Scan on ix_comanda_masiva_producto  (cost=0.00..18.91 rows=1398 width=0) (actual time=0.166..0.167 rows=1429 loops=1)
               Index Cond: (id_producto = 57)
               Buffers: shared read=4
 Planning:
   Buffers: shared hit=12 read=1
 Planning Time: 0.105 ms
 Execution Time: 1.024 ms
```

## 5. Qué operador cambió y cuánto mejoró

El `Parallel Seq Scan` (con su `Gather`) se volvió un **Bitmap Index Scan + Bitmap Heap Scan**. Primero el índice marca en un mapa de bits en qué páginas están los 1,429 renglones (solo 4 páginas del índice), y después se leen únicamente esas 1,165 páginas de la tabla. De 3,093 páginas pasamos a 1,169.

Una sola corrida de `EXPLAIN ANALYZE` varía mucho (caché, procesos paralelos), así que repetimos cada medición **9 veces** y nos quedamos con la **mediana** (la función `medir_plan` del script).

| Consulta | Plan | Mediana de 9 corridas |
|---|---|---|
| `id_producto = 57`, antes del índice | Parallel Seq Scan | 11.364 ms |
| `id_producto = 57`, después del índice | Bitmap Index Scan | 0.603 ms |

**Mejora: 11.364 / 0.603 = 18.8 veces más rápida.** Los planes de arriba son una corrida suelta (13.201 ms y 1.024 ms), por eso no coinciden con las medianas.

Como referencia, el enunciado reporta el mismo cambio de operador con 300,000 renglones en PostgreSQL 18 (de Seq Scan a Bitmap Index Scan); nosotros lo vimos igual en PostgreSQL 16.4.

## 6. Consultas que no aprovechan el índice

Probamos dos, cada una por una razón distinta. Las dos conservan el `Parallel Seq Scan`.

**a) Una función sobre la columna.** Si escribimos `id_producto::text = '57'`, la base ya no puede usar el árbol del índice, que está ordenado por el número y no por su texto. Hay que convertir cada renglón antes de comparar.

```sql
SELECT count(*), sum(precio_cobrado) FROM comanda_masiva WHERE id_producto::text = '57';
```

```
               ->  Parallel Seq Scan on comanda_masiva  (cost=0.00..5280.50 rows=625 width=5) (actual time=0.034..14.833 rows=476 loops=3)
                     Filter: ((id_producto)::text = '57'::text)
                     Rows Removed by Filter: 99524
 Execution Time: 20.720 ms
```

Con el filtro escrito sin función (`id_producto = '57'::int`) vuelve el Bitmap Index Scan y baja a 1.050 ms. Es la misma pregunta; solo cambia cómo la escribimos.

**b) Poca selectividad.** Con `id_producto <> 57` casi toda la tabla cumple el filtro. Leer el índice y luego saltar a casi todas las páginas costaría más que leer la tabla de corrido, y el optimizador lo sabe.

```sql
SELECT count(*), sum(precio_cobrado) FROM comanda_masiva WHERE id_producto <> 57;
```

```
               ->  Parallel Seq Scan on comanda_masiva  (cost=0.00..4655.50 rows=124418 width=5) (actual time=0.005..7.170 rows=99524 loops=3)
                     Filter: (id_producto <> 57)
                     Rows Removed by Filter: 476
 Execution Time: 17.736 ms
```

| Consulta | Operador | Mediana de 9 corridas |
|---|---|---|
| `id_producto::text = '57'` | Parallel Seq Scan | 16.604 ms |
| `id_producto <> 57` | Parallel Seq Scan | 17.440 ms |

## 7. El costo del índice

El índice no es gratis: ocupa espacio y hay que mantenerlo en cada escritura.

| Objeto | Tamaño |
|---|---|
| Tabla `comanda_masiva` | 24 MB |
| Llave primaria | 6600 kB |
| Índice `ix_comanda_masiva_producto` | 2136 kB (2,187,264 bytes) |

El índice por producto ocupa el 8.6 % de lo que ocupa la tabla.

Para medir la escritura creamos una tabla igual, `ins_prueba`, e insertamos 100,000 renglones copiados de `comanda_masiva`, vaciándola entre una corrida y otra (mediana de 5 corridas). Las dos versiones tienen llave primaria; la segunda agrega el índice por producto.

| INSERT de 100,000 renglones | Mediana de 5 corridas |
|---|---|
| Sin el índice por producto | 129.406 ms |
| Con el índice por producto | 231.798 ms |

Con el índice el INSERT masivo tardó **1.79 veces más**: cada renglón nuevo también se acomoda en el árbol del índice.

## 8. Conclusiones

- Con un filtro selectivo (0.5 % de los renglones) el índice cambió el plan de Seq Scan a Bitmap Index Scan y la consulta pasó de 11.364 a 0.603 ms: unas 18.8 veces.
- El mismo índice no sirve si escondemos la columna detrás de una función ni si el filtro deja casi toda la tabla. Ahí la lectura completa es la mejor opción y el plan lo muestra.
- Pagamos con 2136 kB de disco y con inserciones 1.79 veces más lentas. Si la tabla se consulta por producto más de lo que se carga de golpe, el trato conviene; en una tabla con muchas escrituras y pocas lecturas habría que pensarlo mejor.
- Los tiempos son de nuestra máquina y del contenedor; lo que sí se repite en cualquiera es el cambio de operador y el orden de magnitud.
