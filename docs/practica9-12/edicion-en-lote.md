# Ejercicio 2.4. Edición en lote: archivar las comandas viejas

En la Práctica 5 editamos valores con `INSERT … SELECT`, `UPDATE` con subconsulta y `DELETE`, cada uno por su lado. Aquí los juntamos en una situación que sí pasa en un salón de eventos: las comandas de una boda de hace dos años no se consultan casi nunca, pero hacen lenta la tabla que se usa todos los días y tampoco se pueden tirar, porque son el registro de lo que se vendió. Decidimos archivarlas: pasarlas a una tabla histórica y sacarlas de `comanda`.

Los archivos son:

| Archivo | Qué hace |
|---|---|
| `sql/migraciones/006-historico.sql` | Crea `comanda_historica`, agrega `evento.archivado_el` y da los permisos |
| `sql/practica9-12/2.4-archivar.sql` | Archiva, dentro de una transacción, y comprueba que todo cuadre |
| `sql/practica9-12/pruebas/24-archivar.sql` | Prueba autocomprobable, dentro de `BEGIN … ROLLBACK` |

## La tabla histórica

`comanda_historica` tiene las mismas columnas que `comanda` (menos las de fecha generadas, que se recalculan de `fecha_hora`), los mismos `CHECK` y una columna más, `archivado_el`. Tomamos tres decisiones:

- **Sin claves foráneas.** Un histórico tiene que sobrevivir a que algún día se borre una cuenta o un producto viejo; con claves foráneas, ese borrado se bloquearía por comandas que nadie usa.
- **Con clave primaria `id_comanda`.** Es la misma de `comanda`, así que una comanda no puede estar dos veces en el histórico.
- **Sin disparadores.** Los `tg_comanda_*` protegen el flujo del salón (precio fijo, descuento de stock, cuenta abierta, estación correcta). Un renglón archivado ya no se mueve y no tiene nada que proteger.

A `evento` le agregamos `archivado_el`: `NULL` mientras sus comandas viven en `comanda`, y la fecha cuando ya se movieron. Ahí cabe el `UPDATE` del lote.

## Los tres pasos

El corte es «evento finalizado hace más de 12 meses» (el número se cambia con `-v meses=6`). Solo se mueven comandas ya terminadas, entregadas o canceladas.

| Paso | Sentencia | Qué hace |
|---|---|---|
| 1 | `INSERT … SELECT` | Copia a `comanda_historica` las comandas de esos eventos que aún no estén ahí |
| 2 | `UPDATE evento … WHERE EXISTS … NOT EXISTS` | Marca con la fecha de hoy los eventos cuyas comandas quedaron todas copiadas |
| 3 | `DELETE FROM comanda WHERE EXISTS (…)` | Borra de `comanda` solo lo que ya está en el histórico |

El orden importa. Si primero borráramos y después copiáramos, un error a medias perdería comandas. Y el `DELETE` no repite el criterio de fechas: pregunta si la comanda ya está en el histórico. Así es imposible borrar algo que no se copió, aunque alguien cambie la fecha de un evento a mitad del lote.

Todo va entre `BEGIN` y `COMMIT`, con el rol `comandas_admin`: la aplicación no borra comandas, y no queremos que empiece a hacerlo por esto. Antes de `COMMIT` hay un bloque `DO` que lanza una excepción si algo no cuadra; con `ON_ERROR_STOP`, el script se detiene y la transacción no se confirma.

## Cuidados con lo que ya existía

- **Disparadores de `comanda`.** Son seis (`tg_comanda_precio`, `stock`, `estado`, `cuenta_abierta`, `evento`, `estacion`) y todos son de `INSERT` o de `UPDATE`. Ninguno es de `DELETE`, así que borrar no descuenta stock ni dispara nada. Copiar al histórico tampoco, porque esa tabla no tiene disparadores.
- **Claves foráneas.** `comanda` apunta a `cuenta`, `mesero`, `producto`, `bar_cocina` y `cajero_admin`, pero ninguna tabla apunta a `comanda`. Borrarla es seguro; las cuentas, los pagos y los eventos se quedan donde están.
- **Comandas sin terminar.** Una comanda pendiente o en preparación nunca se archiva, aunque su evento ya esté viejo. En los datos no hay ninguna, pero la condición está.

## Resultado

Con corte de 12 meses, sobre `comandas_p912_c3`:

| | En `comanda` | En `comanda_historica` | Total |
|---|---|---|---|
| Antes | 37,528 | 0 | 37,528 |
| Después | 9,030 | 28,498 | 37,528 |

Salieron 28,498 comandas de 172 eventos (`INSERT 0 28498`, `UPDATE 172`, `DELETE 28498`). Seis consultas comprueban que no se perdió ni se duplicó nada, y las seis dieron `t`:

| Comprobación | Resultado |
|---|---|
| Vivas + históricas = original | t |
| El importe total tampoco cambió | t |
| Se movieron exactamente las que tocaban | t |
| Ninguna comanda quedó en las dos tablas | t |
| Ninguna clave repetida entre las dos | t |
| Los eventos archivados ya no tienen comandas vivas | t |

Repetir el script no mueve nada: la segunda corrida da `INSERT 0 0`, `UPDATE 0`, `DELETE 0`, porque el `NOT EXISTS` del primer paso ya no encuentra comandas por copiar. Todo está en `evidencias/practica9-12/2.4-archivar.txt`.

## La prueba

`24-archivar.sql` hace el mismo lote con corte de 6 meses (para que haya qué mover aunque el de 12 ya se haya confirmado) y lo revierte con `ROLLBACK`. Comprueba lo mismo que el script y además tres cosas: que repetir el `INSERT` mueve 0, que meter a mano una comanda ya archivada falla con `duplicate key value violates unique constraint "pk_comanda_historica"`, y que `comandas_app` no puede borrar ni de `comanda` ni de `comanda_historica`, mientras que `comandas_consulta` sí la lee. Su salida está en `evidencias/practica9-12/2.4-pruebas.txt`.

## Los saldos al archivar

Archivar sacaba las comandas de `comanda`, y `v_cuenta` calculaba el total sumando solo esa tabla: una cuenta archivada quedaba con total 0 y saldo negativo. Lo resolvimos en `006-historico.sql`, que redefine `v_cuenta` con las mismas columnas pero sumando `comanda` y `comanda_historica`. Los disparadores y los procedimientos solo leen `total_acumulado`, `total_pagado` y `saldo`, así que no cambian. La prueba `24-archivar.sql` guarda el saldo de todas las cuentas antes de archivar y comprueba que es el mismo después.
