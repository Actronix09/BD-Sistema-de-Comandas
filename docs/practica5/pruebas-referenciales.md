# Pruebas de integridad referencial

Práctica 5, ejercicio 2.3 · Sistema de Comandas

Comprobamos las claves foráneas y sus acciones referenciales con los datos de ejemplo del sistema. Las sentencias están en [`sql/practica5/pruebas-referenciales.sql`](../../sql/practica5/pruebas-referenciales.sql) y `make pruebas` las corre después de los rechazos y los casos válidos.

## Base de prueba y seguridad

Usamos `comandas_pruebas`, que `make -C sql pruebas` reconstruye con `sql/esquema.sql`, las migraciones y `sql/datos-ejemplo.sql`. El script abre una transacción, usa `SAVEPOINT` para lo que debe revertirse por separado y termina con `ROLLBACK`. Antes comprueba que el evento 17 y sus filas sigan presentes, así que no deja cambios en la base.

**Resultado (4 de noviembre de 2026):** `make -C sql pruebas` terminó con 36 de 36 rechazos, 15 de 15 casos válidos y todas las pruebas referenciales aprobadas. Las auditorías de claves foráneas, índices únicos y columnas `NOT NULL` devolvieron cero filas. Salida: [`evidencias/practica5/pruebas-referenciales.txt`](../../evidencias/practica5/pruebas-referenciales.txt).

El evento 17 tiene dos organizadores, tres mesas, tres cuentas, cuatro acuerdos, cinco comandas, un pago y un anticipo, además de ocho ingredientes y nueve filas de receta. Los conteos salen de `sql/datos-ejemplo.sql` y el script los muestra con `SELECT`:

| Tabla / fila | Antes de las pruebas |
| :-- | --: |
| `evento` 17 | 1 |
| `evento_organizador` del evento 17 | 2 |
| `mesa` del evento 17 | 3 |
| `cuenta` del evento 17 | 3 |
| `acuerdo` del evento 17 | 4 |
| `comanda` del evento 17 | 5 |
| `pago` del evento 17 | 1 |
| `anticipo` del evento 17 | 1 |
| Ingredientes | 8 |
| Recetas | 9 |

## Pruebas de las acciones referenciales

La consigna pide un caso por cada acción que usa el esquema: `ON DELETE CASCADE`, `ON DELETE RESTRICT`, `ON UPDATE CASCADE` y `ON UPDATE RESTRICT`.

| Acción | Operación | Antes | Después esperado | Qué demuestra |
| :-- | :-- | :-- | :-- | :-- |
| `ON DELETE RESTRICT` | Borrar el ingrediente 1, que aparece en una receta. | Ingrediente 1: 1; recetas que lo usan: 1. | Igual que antes. | El gestor rechaza el borrado por `fk_receta_ingrediente` y no queda una receta incompleta. El mismo error aparece en el rechazo 18 de `sql/inserts-rechazados.sql`. |
| `ON UPDATE CASCADE` | Cambiar en una transacción el número del evento 17 a 117. | Evento: 1; organizadores: 2; mesas: 3; cuentas: 3; acuerdos: 4; anticipos: 1; comandas: 5; pagos: 1. | Bajo el 117 quedan exactamente 1, 2, 3, 3, 4, 1, 5 y 1 filas; bajo el 17 quedan 0. | Corregir la clave del evento se propaga a sus dependientes. Se revierte al `SAVEPOINT`. |
| `ON UPDATE RESTRICT` | Cambiar el `id_usuario` 1 mientras existe su subtipo de mesero. | Usuario 1: 1; fila de mesero 1: 1; usuarios totales: 5. | Usuario 1: 1; usuario 101: 0; fila de mesero 1: 1; usuarios totales: 5. | El gestor devuelve `update or delete on table "usuario" violates foreign key constraint "fk_mesero_usuario" on table "mesero"`, y la jerarquía y la atribución del personal siguen intactas. |
| `ON DELETE CASCADE` | Quitar temporalmente las filas de historial con `RESTRICT` (pago, comanda y anticipo) y borrar el evento 17. | Evento 1; organizadores 2; mesas 3; cuentas 3; acuerdos 4. | 0 en esas cinco tablas. | Al borrar el evento desaparecen sus organizadores, mesas, cuentas y acuerdos. Se revierte al `SAVEPOINT` y los datos iniciales vuelven. |

La prueba de `CASCADE` muestra las dos reglas juntas: lo que es parte del evento se borra con él, pero el gestor no deja borrar un evento que aún tiene pagos, anticipos o comandas. Por eso la prueba elimina esas filas dentro del `SAVEPOINT` antes de probar la cascada.

## Clave foránea inexistente y orden de carga

Una mesa no puede apuntar a un evento que no existe. La inserción con el evento 99 se rechaza por `fk_mesa_evento` y las mesas siguen en 3 antes y después. El mensaje del rechazo 1 es:

```text
insert or update on table "mesa" violates foreign key constraint "fk_mesa_evento"
```

El mismo caso muestra por qué hay que insertar primero la tabla padre. El script intenta insertar la mesa antes del evento 900001 y captura el rechazo; luego inserta el evento y después la mesa. Durante la transacción, el conteo de filas de prueba pasa de evento 0 / mesa 0 a evento 1 / mesa 1, y el `SAVEPOINT` revierte ambas filas.

```sql
-- Orden incorrecto: la mesa falla porque el evento aún no existe.
INSERT INTO mesa (numero_evento, numero_mesa, id_mesero)
VALUES (900001, 1, 1);

-- Orden correcto: primero el padre; después la hija.
INSERT INTO evento (numero_evento, fecha, tipo_evento, numero_asistentes)
VALUES (900001, DATE '2026-11-05', 'prueba referencial', 1);
INSERT INTO mesa (numero_evento, numero_mesa, id_mesero)
VALUES (900001, 1, 1);
```

## Auditorías que deben devolver cero filas

Al final, el SQL recorre el catálogo de PostgreSQL y ejecuta tres auditorías sobre las tablas del esquema `public`:

1. **Referencias huérfanas:** revisa todas las claves foráneas (25 en la Práctica 5; 26 desde la migración 003) y busca filas hijas sin padre. Los `NULL` de referencias opcionales no cuentan.
2. **Duplicados:** revisa claves primarias, restricciones `UNIQUE` e índices únicos, incluidos los de minúsculas y el índice parcial de nombres de cuentas abiertas.
3. **Nulos indebidos:** revisa las columnas declaradas `NOT NULL`.

Las consultas son `SELECT * FROM auditoria_fks`, `SELECT * FROM auditoria_unicos` y `SELECT * FROM auditoria_not_null`. En la corrida guardada, las tres mostraron `(0 rows)`. Si aparece una fila, el script falla en lugar de reportar que todo pasó.

## Cómo ejecutarlo

Desde la raíz del repositorio:

```bash
make -C sql pruebas
```

El objetivo reconstruye `comandas_pruebas`, aplica el esquema y las migraciones, corre las pruebas de dominio y después estas. La salida final fue:

```text
Todas las pruebas referenciales pasaron; los datos de ejemplo quedaron restaurados.
==> Todas las pruebas pasaron sobre comandas_pruebas
```

Este documento cubre el proyecto de Comandas. Las comprobaciones de huérfanos, duplicados y nulos en la base del proyecto asignado (Sismos) quedan para esa parte, según el orden de trabajo acordado.
