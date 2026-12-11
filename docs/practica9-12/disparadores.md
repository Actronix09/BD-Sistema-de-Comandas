# Ejercicios 4.1 y 4.2 · Disparadores

Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)

Un disparador hace cumplir una regla sin importar qué programa escriba en la base, pero esconde la regla: quien lea la aplicación no la verá. Por eso solo usamos uno cuando una restricción declarativa no alcanza, y en cada caso decimos por qué.

Las salidas completas están en `evidencias/practica9-12/4.1-inscritos.txt` y `4.2-disparadores.txt`. Todas las pruebas corren con `sql/practica9-12/pruebas/correr.sh` y se revierten con `ROLLBACK`, así que se pueden repetir.

## 4.1 · El dato derivado de la Práctica 5.1

En `universidad_avanzada`, `grupos.inscritos` se cargó a mano y no se actualiza cuando alguien se inscribe. Trabajamos en una copia, como pide el enunciado.

| Archivo | Qué hace |
|---|---|
| `universidad/4.1-recalcular-inscritos.sql` | Pone `inscritos` en el conteo real de `inscripciones` |
| `universidad/4.1-disparadores-inscritos.sql` | Mantiene la columna al día |
| `pruebas/41-inscritos.sql` | Comprueba que ningún grupo queda descuadrado |

**Punto de partida.** Los 24 grupos estaban descuadrados (el grupo 2 decía 40 inscritos y tenía 0). Después de recalcular, ninguno:

| Antes de recalcular | Después |
|---|---|
| 24 grupos descuadrados | 0 grupos descuadrados |

**El disparador.** Es uno solo, `AFTER INSERT OR DELETE OR UPDATE OF id_grupo ON inscripciones FOR EACH ROW`. En vez de sumar o restar uno, recalcula con un `count(*)` el grupo viejo y el nuevo. Lo decidimos así porque hay un caso en que sumar y restar falla: `fk_insc_grupo` tiene `ON UPDATE CASCADE`, y si alguien cambia `grupos.id_grupo` la cascada actualiza las inscripciones. En ese momento la fila de `grupos` ya tiene su clave nueva y un «+1» se sumaría encima del valor que ya traía. Contar siempre da lo correcto.

**Las tres operaciones.** Cada una se comprueba con la misma consulta (cuántos grupos tienen `inscritos` distinto del conteo real) y debe dar 0. Lo que devolvió la base:

| Operación | Grupo(s) | `inscritos` antes → después | Descuadrados |
|---|---|---|---|
| Alta de una inscripción | 1 | 2 → 3 | 0 |
| Cambio de grupo (1 → 24) | 1 y 24 | 3 → 2 y 1 → 2 | 0 |
| Baja | 24 | 2 → 1 | 0 |
| Cambiar una calificación | todos | sin cambio | 0 |
| Cambiar `grupos.id_grupo` (cascada) | 1 → 9000 | 2 → 2 | 0 |

**El experimento d: borrar un estudiante.** Al borrar un estudiante, `ON DELETE CASCADE` borra sus inscripciones. En PostgreSQL los borrados en cascada **sí** activan los disparadores, y lo comprobamos:

- `2021-003` no tiene tutorías y estaba en los grupos 8 (2 inscritos) y 22 (1 inscrito). Al borrarlo quedaron en 1 y 0, la suma bajó 2 y no hubo grupos descuadrados.
- `2022-001`, con su tutoría, no se deja borrar: `fk_tut_est` es `ON DELETE RESTRICT` y el gestor rechaza todo el borrado (`update or delete on table "estudiantes" violates foreign key constraint "fk_tut_est" on table "tutorias"`). Las 31 inscripciones siguieron intactas. Por eso elegimos a `2021-003` para el experimento; con `2022-001` borramos antes su tutoría y el resultado también cuadró.

El aviso del enunciado sobre MySQL no nos toca, porque trabajamos en PostgreSQL. Si hubiéramos usado MySQL, habría que mantener la columna desde la aplicación o con un procedimiento que borre las inscripciones antes que al estudiante.

## 4.2 · Disparadores del Sistema de Comandas

El sistema ya tenía varios disparadores. Para este ejercicio documentamos tres, uno por cada tipo que pide el enunciado; el de auditoría es nuevo (`sql/migraciones/007-auditoria.sql`). Las pruebas están en `sql/practica9-12/pruebas/42-disparadores.sql`.

| | Tipo | Tabla | Por fila o sentencia |
|---|---|---|---|
| A. `tg_pago_saldo` | BEFORE INSERT, rechaza | `pago` | Por fila |
| B. `tg_producto_auditoria` | AFTER INSERT/UPDATE/DELETE, audita | `producto` | Por fila |
| C. `tg_comanda_stock` | AFTER INSERT/UPDATE OF estado, dato derivado | `comanda` → `ingrediente` | Por fila |

### A. `tg_pago_saldo`: un pago no puede pasar del saldo

**Regla del dominio.** Lo que se paga de consumo (el monto menos la propina) no puede exceder lo que la cuenta todavía debe.

**Por qué no bastaba una restricción declarativa.** Un `CHECK` solo ve la fila que se inserta. Para saber si el pago cabe en el saldo hay que sumar las comandas de la cuenta y los pagos anteriores, es decir, mirar otras filas de otras tablas. Un `UNIQUE` o una clave foránea tampoco: no comparan cantidades. Los `CHECK` que sí caben (`monto > 0`, propina ≤ monto) siguen en la tabla.

**Pruebas.** Cuenta 28 del evento 231, con saldo de 560.00:

| Caso | Resultado |
|---|---|
| Debe actuar: pago de 561.00 | Rechazado: `el pago excede el saldo de la cuenta (560.00)`; no deja fila |
| No debe actuar: pago de 280.00 | Aceptado; el saldo baja a 280.00 |

**Por fila.** Lo mira cada pago, porque cada uno depende del saldo que dejó el anterior. Además bloquea la cuenta con `FOR UPDATE`, para que dos cajeros a la vez no gasten el mismo saldo.

**Cien mil activaciones.** Cada fila consulta `v_cuenta`. Insertamos 100,000 pagos de un centavo contra la misma cuenta en una tabla temporal con el mismo disparador:

| | Tiempo |
|---|---|
| Sin disparador | 90 ms |
| Con `tg_pago_saldo` | 7,033 ms (unos 70 µs por pago) |

Para una carga masiva de pagos históricos conviene desactivarlo (`ALTER TABLE ... DISABLE TRIGGER`) y validar al final con una consulta, y no de fila en fila. La carga de datos de la Práctica 4 ya mete los pagos después de las comandas por esta razón.

### B. `tg_producto_auditoria`: quién cambió qué y cuándo

**Regla del dominio.** Un cambio en el menú (sobre todo de precio) afecta lo que se cobra, y el administrador lo hace desde la aplicación. Si alguien lo cambia por error o con mala intención, hoy no queda rastro.

**Qué guarda.** La tabla `bitacora` tiene `usuario_bd` (con qué usuario entró a la base), `usuario_app` (el usuario de la aplicación, que la sesión declara con `SET app.usuario = '...'`), `tabla`, `operacion`, `clave`, `antes`, `despues` en `jsonb` y `fecha_hora`. En un `UPDATE` solo guarda las columnas que cambiaron.

**Por qué un disparador.** Un `CHECK` o una clave foránea no pueden escribir en otra tabla. Hacerlo desde la aplicación dejaría fuera a cualquiera que entre con `psql`. El disparador se activa venga de donde venga el cambio.

Dos decisiones:

- **Usuario de la aplicación.** El servidor entra con un solo usuario (`app_comandas`), así que sin `app.usuario` todos los cambios dirían lo mismo.
- **`SECURITY DEFINER` y `session_user`.** Para que nadie escriba en la bitácora salvo el disparador, la función corre con los permisos de su dueño y nadie más recibe `INSERT` sobre la tabla. El precio es que dentro de una función así `current_user` es el dueño, y por eso registramos `session_user`, que sigue siendo quien abrió la conexión.

**Pruebas.**

| Caso | Resultado |
|---|---|
| Debe actuar: `UPDATE` del precio del producto 1 (30.00 → 40.00) con `app.usuario = 'adminDemo'` | Un renglón: `UPDATE`, clave `{"id_producto": 1}`, antes `{"precio": 30.00}`, después `{"precio": 40.00}`, `usuario_app = adminDemo` |
| Debe actuar: alta y baja de un producto | Dos renglones, con la fila completa en `despues` y en `antes` |
| No debe actuar: `UPDATE producto SET precio = precio` | La bitácora no cambia (no hubo cambio real) |
| No debe actuar: `UPDATE` sobre `ingrediente` | La bitácora no cambia (otra tabla) |
| Sin `SET app.usuario` | `usuario_app` queda nulo |

**Por fila.** Necesita el `OLD` y el `NEW` de cada fila, y eso solo lo da el disparador por fila.

**Cien mil activaciones.** Con 100,000 altas en una tabla temporal:

| | Tiempo | Renglones nuevos en la bitácora |
|---|---|---|
| Sin disparador | 83 ms | 0 |
| Por fila (`auditar()`) | 2,236 ms | 100,000 |
| Por sentencia, con tabla de transición (`REFERENCING NEW TABLE`) | 808 ms | 100,000 |

Cualquiera de los dos deja 100,000 renglones en la bitácora, lo que duplica el crecimiento de la base. El disparador por sentencia hace un solo `INSERT ... SELECT` y es casi tres veces más rápido. Lo dejamos por fila porque el menú se edita de uno en uno; si hubiera cargas masivas de productos, conviene el de sentencia o desactivar la auditoría durante la carga y registrar una sola entrada.

### C. `tg_comanda_stock`: el inventario se mantiene solo

**Regla del dominio.** Al preparar una comanda se descuenta del stock de cada ingrediente la cantidad de la receta, y el stock nunca queda negativo. El descuento ocurre una sola vez: cuando la comanda entra a preparación.

**Por qué lo guardamos en vez de calcularlo.** El stock no sale solo de las comandas: también sube cuando se resurten ingredientes y se corrige a mano en un inventario. No tenemos una tabla de movimientos que podamos sumar, así que `ingrediente.stock_actual` es el dato primario del inventario, no una copia que se pueda recalcular. Mantenerlo con el disparador es lo que lo deja correcto aunque la comanda se mueva desde la aplicación o desde `psql`. Además, el cocinero necesita saber el stock en el momento, y no vale la pena sumar miles de comandas cada vez.

**Por qué no bastaba una restricción.** `ck_ingrediente_stock` evita que el stock sea negativo, pero no sabe cuánto restar ni cuándo: depende del cambio de estado de otra tabla y de la receta.

**Pruebas.** Comanda 37369, cuyo producto usa 1 pieza de un ingrediente con stock 1,126.420 (la prueba le suma 1,000 dentro de la transacción para que alcance):

| Caso | Resultado |
|---|---|
| Debe actuar: pendiente → en preparación | Stock 1,126.420 → 1,125.420 |
| Debe actuar: stock en 0 y se intenta preparar otra | Rechazado: `no hay stock suficiente de "Sidral de 3 L" ...` |
| No debe actuar: en preparación → lista | No se descuenta otra vez |
| No debe actuar: cancelar una comanda pendiente | Ningún ingrediente cambia (comparamos un `md5` de toda la tabla) |

**Por fila.** Cada comanda tiene su propia receta y su propio cambio de estado.

**Cien mil activaciones.** Aquí está el punto débil. Todas las comandas del experimento descuentan del mismo ingrediente, así que se actualiza la misma fila una y otra vez dentro de una transacción:

| Comandas | Sin disparador | Con `tg_comanda_stock` |
|---|---|---|
| 10,000 | 8 ms | 3,758 ms |
| 100,000 (una medición a mano) | 89 ms | 197 s (3 min 17 s) |

Diez veces más filas costaron mucho más de diez veces el tiempo: cada actualización deja una versión nueva de la fila y el gestor tiene que recorrerlas. Por eso la prueba automática usa 10,000 y no 100,000. En el salón real las comandas llegan una a una y de ingredientes distintos, así que no se nota; en una carga masiva habría que desactivar el disparador y calcular el stock final con una sola consulta.

## Lo que cambiamos en la base

| Archivo | Contenido |
|---|---|
| `sql/migraciones/007-auditoria.sql` | Tabla `bitacora`, función `auditar()`, disparador `tg_producto_auditoria` y los permisos de lectura de la bitácora |
