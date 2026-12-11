# Ejercicios 4.3 y 4.4 · Procedimientos almacenados y permisos

Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)

Los procedimientos son `CREATE PROCEDURE` en PL/pgSQL, en `sql/migraciones/008-procedimientos.sql`. Las pruebas están en `sql/practica9-12/pruebas/43-procedimientos.sql` y `44-permisos.sql`, y las salidas completas en `evidencias/practica9-12/4.3-procedimientos.txt` y `4.4-permisos.txt`. Todas se revierten con `ROLLBACK`.

## 4.3 · Dos operaciones reales de la caja

| Procedimiento | Qué hace | Tablas que toca |
|---|---|---|
| `registrar_pago(evento, secuencial, monto, forma, cajero, [mesero, propina])` | Valida y registra un pago; si la cuenta queda sin saldo y sin comandas pendientes, la cierra | `pago`, `cuenta` |
| `cerrar_evento(evento)` | Cierra las cuentas ya liquidadas y finaliza el evento | `cuenta`, `evento` |

### Por qué un procedimiento y no solo los disparadores

Los disparadores ya impiden un pago mayor que el saldo y el cierre de una cuenta con deuda. Pero cuando saltan, el mensaje dice qué está mal y no qué hacer, y el cajero tiene que acordarse de cerrar la cuenta después. El procedimiento hace las dos cosas juntas y revisa antes, con mensajes más claros. Los disparadores siguen ahí como última defensa.

### `registrar_pago`

Antes de escribir, revisa en este orden: monto mayor que cero, forma de pago válida, propina completa (mesero y monto juntos, o ninguno) y no mayor que el pago, que el cajero sea cajero y el mesero sea mesero, y que la cuenta exista y esté abierta. Bloquea la cuenta con `FOR UPDATE` para que dos cajeros no cobren el mismo saldo. Después compara el consumo (monto menos propina) contra el saldo de `v_cuenta`, inserta el pago y cierra la cuenta si el saldo quedó en 0.

Si la cuenta queda en 0 pero todavía tiene comandas sin terminar, **no la cierra** y avisa: cerrarla haría fallar a `tg_cuenta_cierre`, y con eso se perdería el pago.

**Atomicidad.** Un `CALL` es una sola sentencia: si algo falla a la mitad, PostgreSQL deshace todo lo que el procedimiento alcanzó a hacer. No ponemos `COMMIT` dentro.

Elegimos la cuenta 12 del evento 231 (saldo 160.00, con dos comandas pendientes). Los conteos son los que devolvió la base:

| Paso | Pagos | Cuentas abiertas | Cuentas cerradas | Resultado |
|---|---|---|---|---|
| Antes de todo | 9,640 | 29 | 7,486 | |
| 1. Pago de 161.00 (saldo + 1) | 9,640 | 29 | 7,486 | **Rechazado**: `el pago de consumo (161.00) excede el saldo de la cuenta (160.00)` |
| 2. Forma de pago `cheque` | 9,640 | 29 | 7,486 | **Rechazado**: `la forma de pago "cheque" no existe; use efectivo, tarjeta o transferencia` |
| 3. Cuenta 9999 | 9,640 | 29 | 7,486 | **Rechazado**: `la cuenta 9999 del evento 231 no existe` |
| 4. Mesero sin monto de propina | 9,640 | 29 | 7,486 | **Rechazado**: `la propina va completa: indique el mesero y el monto, o ninguno de los dos` |
| 5. Pago parcial de 80.00 | 9,641 | 29 | 7,486 | Aceptado: `saldo pendiente de la cuenta: 80.00` |
| 6. Se paga el resto, con 5.00 de propina | 9,642 | 29 | 7,486 | Aceptado; saldo 0, pero sigue abierta por las 2 comandas sin terminar |
| 7. Otra cuenta (la 1), sin comandas pendientes, se paga completa | 9,643 | 28 | 7,487 | Aceptado y **cerrada** |
| 8. Pagar la cuenta 1 ya cerrada | 9,643 | 28 | 7,487 | **Rechazado**: `la cuenta 1 del evento 231 está cerrada y no recibe pagos` |

En el paso 7 sacamos antes la cuenta de sus comandas pendientes cancelándolas dentro de la transacción de prueba, porque en los datos todas las cuentas abiertas las tienen.

### `cerrar_evento`

Solo cierra un evento `en_curso`. Recorre las cuentas abiertas, dejando la del anfitrión al final porque su saldo incluye lo que cubre del resto. Cierra las que ya están en 0 y sin comandas pendientes. Si alguna debe dinero o tiene comandas pendientes, no cambia nada y dice cuántas son y las primeras cinco. Al terminar finaliza el evento.

| Paso | Cuentas abiertas | Cuentas cerradas | Eventos en curso | Resultado |
|---|---|---|---|---|
| Antes (estado del paso 9 de arriba) | 28 | 7,487 | 1 | |
| `CALL cerrar_evento(231)` con deudas | 28 | 7,487 | 1 | **Rechazado**: `no se puede cerrar el evento 231: 28 cuentas con problemas (231-1-2 debe 300.00; ...)` |
| `CALL cerrar_evento(1)` (ya finalizado) | | | | **Rechazado**: `el evento 1 está "finalizado": solo se puede cerrar un evento en curso` |
| Desde el estado original (29 abiertas): se cancelan las pendientes, se cobra todo y `CALL cerrar_evento(231)` | 0 | 7,515 | 0 | Aceptado: `evento 231 finalizado; se cerraron 10 cuentas` |

Las otras 19 cuentas ya las había cerrado `registrar_pago` al cobrarlas. Después del `ROLLBACK`, la base vuelve a 9,640 pagos, 29 cuentas abiertas y 1 evento en curso.

## 4.4 · Permisos: la aplicación paga por el procedimiento

Hasta ahora `comandas_app` podía hacer `INSERT` directo en `pago`, y con eso brincarse todas las validaciones del procedimiento. La migración `sql/migraciones/100-permisos-procedimientos.sql` hace tres cosas:

1. Declara `registrar_pago` como `SECURITY DEFINER` con `SET search_path = public, pg_temp`.
2. Le da `EXECUTE` a `comandas_app` y a `comandas_admin` (y se lo quita a `PUBLIC`, que lo recibe por omisión).
3. Le quita a `comandas_app` el `INSERT` sobre `pago`.

**Por qué `SECURITY DEFINER`.** Un procedimiento normal corre con los permisos de quien lo llama, y `comandas_app` ya no puede escribir en `pago`. Con `SECURITY DEFINER` corre con los permisos de su dueño, el que hizo la migración.

**Por qué fijar el `search_path`.** Como corre con los permisos del dueño, un usuario podría crear en su propio esquema una tabla con el nombre de otra y ponerlo primero en la ruta, para que el procedimiento la use. Con la ruta fija, eso no pasa. `pg_temp` va al final, porque si no el gestor lo busca primero.

**Quién es el dueño.** Con `SECURITY DEFINER`, el dueño es quien pesa: si lo dejáramos a nombre del superusuario que corre las migraciones, el procedimiento tendría permiso de todo. La migración le cambia el dueño a `comandas_admin` (`ALTER PROCEDURE ... OWNER TO`), que ya tiene todo sobre las tablas y las secuencias por la 099 y alcanza para lo que hace: insertar en `pago`, actualizar `cuenta` y leer lo demás.

`cerrar_evento` queda con los permisos de quien lo llama: solo toca `cuenta` y `evento`, donde `comandas_app` ya puede escribir.

### Antes y después

Antes de aplicar la migración, como `comandas_app` el `INSERT` directo pasaba (9,640 → 9,641 pagos, revertido). Ahora, con `SET ROLE comandas_app`:

| Operación | Resultado |
|---|---|
| `INSERT INTO pago ...` | `permission denied for table pago` |
| `UPDATE pago ...` | `permission denied for table pago` |
| `DELETE FROM pago` | `permission denied for table pago` |
| `CALL registrar_pago(...)` con la mitad del saldo | Funciona: pagos 9,640 → 9,641 |
| `CALL registrar_pago(...)` con saldo + 100 | Rechazado por el procedimiento: `el pago de consumo (590.00) excede el saldo de la cuenta (245.00)`; no deja pagos |
| `comandas_consulta` llama al procedimiento | Sin `EXECUTE` |

El catálogo confirma el cambio: `has_table_privilege('comandas_app', 'pago', 'INSERT')` es falso, `has_function_privilege(..., 'EXECUTE')` es verdadero y `prosecdef` es verdadero con `search_path=public, pg_temp`.

La matriz de permisos de la Práctica 4 (`docs/practica4/permisos.md`) ya refleja el cambio: `pago` pasó de `SI` a `S` para `comandas_app`.

**Lo que esto obliga a cambiar fuera de la base.** Cualquier programa que entre como `comandas_app` y haga `INSERT INTO pago` deja de funcionar. Hay que cambiarlo por `CALL registrar_pago(...)`. Como la migración 100 corre al final, el script de carga de datos (que entra como `app_comandas`) debe cargar los pagos antes de ella; el orden por nombre ya lo cumple. Habría que revisar también el servidor en C y `sql/carga/probar_permisos.sh`, por si escriben en `pago`; no lo hicimos.

**Aviso.** La migración 100 vive en este repositorio de la práctica. Si algún día la lleváramos a la base de la aplicación (repositorio Sistema-de-Comandas), el servidor tendría que llamar a `registrar_pago` en lugar de insertar en `pago`.

## Si lo pasáramos a otro gestor

En el ejercicio 2.3 llevamos el esquema a SQLite (`portabilidad.md`). Los procedimientos son lo menos portable de todo el trabajo:

| Gestor | Qué pasaría con `registrar_pago` y `cerrar_evento` |
|---|---|
| SQLite | No tiene procedimientos almacenados. Su lógica pasaría a la aplicación: cada paso (validar, insertar, cerrar la cuenta) en código, dentro de una transacción explícita (`BEGIN` ... `COMMIT`), con el riesgo de que otro programa se la salte. Los disparadores sí existen, pero sin `RAISE EXCEPTION`: usarían `SELECT RAISE(ABORT, 'mensaje')` |
| MySQL / MariaDB | Sí hay procedimientos, pero en otro lenguaje: `DECLARE` al principio del bloque, `SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = ...` en vez de `RAISE EXCEPTION`, `DELIMITER` para definirlos, sin `RAISE NOTICE`, y un manejo distinto de las transacciones |
| Permisos (4.4) | `SECURITY DEFINER` y `SET search_path` son de PostgreSQL. En MySQL se escribe `SQL SECURITY DEFINER` y no existe `search_path`; en SQLite no hay roles ni `GRANT` |

Lo que se conserva de un gestor a otro es la idea: validar, escribir y cerrar de forma atómica. Lo que cambia es el código.
