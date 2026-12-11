# Ejercicio 2.2. Vistas

Una vista es una consulta con nombre: no guarda renglones, guarda la forma de pedirlos. Decidimos hacer tres, cada una para algo distinto. Las tres viven en `sql/migraciones/005-vistas.sql`, porque todo cambio al esquema va en una migración numerada, y se prueban con `sql/practica9-12/pruebas/22-vistas.sql` (salida en `evidencias/practica9-12/2.2-vistas.txt`).

| Vista | Para qué sirve | Tablas | ¿Actualizable? |
|---|---|---|---|
| `v_venta_evento_mesero` | Reporte | `comanda`, `cuenta`, `evento`, `mesero`, `usuario` | No |
| `v_usuario_consulta` | Seguridad | `usuario` | Sí, pero nadie tiene permiso de escribir |
| `v_bebida` | Edición | `producto` | Sí |

## 1. Reporte: lo vendido por cada mesero en cada evento

Preguntar cuánto vendió Hugo en la boda del evento 1 obliga a juntar cinco tablas: la comanda dice quién la levantó y en qué cuenta, la cuenta dice el evento, y el nombre del mesero está en `usuario`, no en `mesero`. Es una consulta que nadie quiere reescribir cada vez, así que la escondimos en una vista que devuelve una fila por evento y mesero, con las cuentas atendidas, las comandas y el total. Las comandas canceladas no cuentan como venta.

```sql
SELECT numero_evento, mesero, comandas, total_vendido
  FROM v_venta_evento_mesero WHERE numero_evento = 1;
```

Para comprobar que la vista no inventa nada, la prueba suma todo lo que ella devuelve y lo compara con la consulta larga escrita a mano: las dos dan 2,261,185.00.

## 2. Seguridad: usuarios sin contraseña ni fecha de nacimiento

`v_usuario_consulta` solo muestra `id_usuario`, `nombre`, `usuario` y `rol`. Dejamos fuera la contraseña, que es lo evidente, y la fecha de nacimiento con sus tres componentes, porque es un dato personal que ningún reporte necesita. La creamos con `security_barrier`, para que un filtro con función que escriba quien consulta no se ejecute antes de la vista y pueda espiar lo que ella oculta.

El rol de consulta de la Práctica 4 (`comandas_consulta`) tenía permiso sobre la tabla `usuario` columna por columna, todas menos la contraseña. Ahora:

```sql
GRANT SELECT ON v_usuario_consulta TO comandas_consulta;
REVOKE SELECT ON usuario FROM comandas_consulta;
```

Un detalle que comprobamos con `\dp usuario`: quitar el permiso de la tabla también quita los permisos por columna que había dado `099-permisos.sql`. Antes de la migración la columna `Column privileges` listaba ocho columnas con `comandas_consulta=r`; después queda vacía.

¿Por qué el rol puede leer la vista si no puede leer la tabla? Porque una vista se ejecuta con los permisos de su dueño, no con los de quien la consulta. Es justo lo que queremos: el dueño abre la puerta y la vista decide qué se asoma. Lo que vimos con `SET ROLE comandas_consulta`:

| Intento | Resultado |
|---|---|
| `SELECT count(*) FROM usuario` | `permission denied for table usuario` |
| `SELECT nombre FROM usuario` | `permission denied for table usuario` |
| `SELECT contrasena_hash FROM v_usuario_consulta` | `column "contrasena_hash" does not exist` |
| `SELECT fecha_nacimiento FROM v_usuario_consulta` | `column "fecha_nacimiento" does not exist` |
| `SELECT count(*) FROM v_usuario_consulta` | 200 usuarios |

Dos avisos honestos. Primero, la migración debe correr después de la 099: si corriera antes, la 099 volvería a darle al rol sus permisos por columna. Segundo, la vista `v_usuario` del esquema original (la que calcula la edad) trae la fecha de nacimiento y `099-permisos.sql` le dio `SELECT` a `comandas_consulta`; por eso la `005` le quita ese permiso con `REVOKE SELECT ON v_usuario`, y la prueba 22 comprueba que ya no la lee.

## 3. Una vista que intenta admitir UPDATE

Aquí probamos dos casos para ver qué acepta el gestor.

**`v_bebida`** es el catálogo de bebidas: `SELECT … FROM producto WHERE categoria = 'bebidas'` con `WITH LOCAL CHECK OPTION`. PostgreSQL la acepta como actualizable sin que escribamos nada más, porque cumple lo que exige para una vista automáticamente actualizable: un solo `FROM` con una tabla, sin `DISTINCT`, `GROUP BY`, `HAVING`, `LIMIT`, operaciones de conjuntos ni funciones de agregado en la lista de columnas. Por eso cada renglón de la vista corresponde a un único renglón de `producto` y el gestor sabe cuál modificar.

`information_schema.views` lo confirma:

| Vista | `is_updatable` |
|---|---|
| `v_bebida` | YES |
| `v_usuario_consulta` | YES |
| `v_venta_evento_mesero` | NO |

La prueba, con el rol de la aplicación, sube 5 pesos una bebida por la vista (la 50 pasó de 30.00 a 35.00) y comprueba que la fila de `producto` cambió igual. La aplicación solo recibió `UPDATE (nombre, descripcion, precio)` sobre la vista, así que cambiar la categoría con ese rol da `permission denied`. Con el administrador, `WITH CHECK OPTION` cumple su trabajo: pasar una bebida a «alimentos» la sacaría de la vista, y el gestor responde `new row violates check option for view "v_bebida"`.

**`v_venta_evento_mesero`** no lo es. Un `UPDATE … SET total_vendido = 0` falla con `cannot update view "v_venta_evento_mesero"`. Cada renglón de esa vista sale de sumar muchas comandas de varias tablas: si pidiéramos cambiar el total, el gestor no sabría cuáles comandas tocar ni cómo repartir el cambio. Es la misma razón por la que `GROUP BY` y las reuniones sacan a una vista de la actualización automática.

Un detalle más: `v_usuario_consulta` también salió `YES` porque es un `SELECT` simple de una tabla. Eso no es un hueco, porque `comandas_consulta` solo tiene `SELECT` sobre ella; en la prueba, un `UPDATE` de ese rol sobre `v_bebida` da `permission denied for view v_bebida`.

## Cómo se prueba

El archivo `22-vistas.sql` corre dentro de `BEGIN … ROLLBACK`, así que no deja cambios. Cada comprobación es un bloque `DO` que lanza `RAISE EXCEPTION` si el resultado no es el esperado, y se corre con `ON_ERROR_STOP`: si algo falla, `psql` termina con error. La corrida guardada terminó con código 0.
