# Álgebra relacional del Sistema de Comandas

Prácticas 6, 7 y 8 · Bases de Datos (3CV4)

Trece consultas en álgebra relacional sobre una muestra de la base normalizada. Cada una tiene su árbol en RelaX y su SQL en PostgreSQL, y comprobamos que las dos devuelvan las mismas filas.

---

## 2.1 Los datos en RelaX

El grupo [`grupo.txt`](<../../sql/practica6-8/relax/grupo.txt>) sale de la base con un solo comando, así que nunca lo editamos a mano:

```bash
PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_p68" \
    sql/practica6-8/relax/exportar-grupo.sh
```

[`exportar-grupo.sql`](<../../sql/practica6-8/relax/exportar-grupo.sql>) copia una muestra al esquema `relax` de la misma base, revisa que ninguna de las 27 claves foráneas deje filas huérfanas y escribe el grupo con las columnas que lee del catálogo. Las consultas del 2.2 corren sobre ese mismo esquema, así que RelaX y PostgreSQL ven exactamente las mismas filas.

### La muestra

Elegimos diez eventos y bajamos por las claves foráneas, para que cada fila tenga a quién apuntar:

| Qué | Cuáles | Para qué |
| :-- | :-- | :-- |
| Eventos | 171 y 176 a 180 (finalizados), 231 (en curso), 236, 237 y 240 (programados) | Tener de los tres estados; el 177 y el 236 tienen paquete |
| Cuentas | 2 por evento, de la misma mesa | Las del 231 siguen abiertas y no tienen pagos (reunión externa) |
| Comandas | 2 por cuenta, de los 25 productos más pedidos | Que los productos se repitan entre eventos (división) |
| Mesas | Las de las cuentas y la mesa 1 de cada evento programado | Tener mesas sin cuentas (reunión natural) |
| Lo demás | Pagos, anticipos, acuerdos, productos, recetas completas y el personal que aparece | Que no falte ninguna fila referenciada |

Casi todas las relaciones quedan entre 10 y 30 filas. Cinco quedan abajo porque así es la base: `estacion` (2), `paquete` (2), `paquete_producto` (2), `acuerdo` (8) y `bar_cocina` (9). Las fechas y horas van como texto en la hora del salón (`'2025-12-11 21:54'`), y los nulos como `null`.

Pegamos el grupo en el **Group Editor** de [RelaX](https://dbis-uibk.github.io/relax/calc/local/uibk/local/0), cargó sin errores, y la consulta de prueba devolvió los 8 eventos de diciembre:

![El grupo cargado en RelaX con la consulta de prueba](<../../evidencias/practica6-8/2.1-relax-grupo.png>)

---

## 2.2 Consultas en álgebra

| Operador | Consultas | Qué demuestra |
| :-- | :-- | :-- |
| Selección $\sigma$ y proyección $\pi$ | [01](#01-bebidas-de-100-pesos-o-más), [02](#02-turnos-de-los-meseros), [03](#03-ingredientes-por-resurtir) | Filtrar filas y columnas, y que $\pi$ quita repetidos |
| Unión, diferencia e intersección | [04](#04-personal-del-evento-178), [05](#05-productos-que-nunca-se-pidieron), [06](#06-ingrediente-de-un-alimento-y-de-una-bebida) | Compatibilidad de unión |
| Producto cartesiano $\times$ | [07](#07-cada-mesa-con-cada-mesero) | Por qué casi nunca se usa solo |
| Reunión natural, theta y externa | [08](#08-el-mesero-de-cada-cuenta), [09](#09-la-propina-de-cada-pago), [10](#10-las-cuentas-con-sus-pagos) | Qué filas se pierden y cuáles se conservan |
| Agrupación $\gamma$ | [11](#11-lo-cobrado-por-evento), [12](#12-asistentes-por-tipo-de-evento) | Un resumen por grupo |
| División $\div$ | [13](#13-ingredientes-de-todas-las-bebidas-preparadas) | Una pregunta con «todos» |

Cada consulta es un archivo de [`consultas/`](<../../sql/practica6-8/consultas/>) con la pregunta, la expresión y el SQL. La expresión se escribe una sola vez, en las líneas con sangría del `\echo`, y de ahí la toman los dos scripts:

- [`correr.sh`](<../../sql/practica6-8/consultas/correr.sh>) muestra en orden la pregunta, la expresión y el resultado de PostgreSQL ([salida](<../../evidencias/practica6-8/2.2-consultas.txt>)).
- [`comprobar-consultas.js`](<../../sql/practica6-8/relax/comprobar-consultas.js>) pega cada expresión en RelaX, guarda la captura, lee todas las páginas del resultado y las compara con las filas de PostgreSQL. Las 13 coinciden ([salida completa](<../../evidencias/practica6-8/2.2-comprobacion.txt>)):

![Las 13 consultas dan las mismas filas en RelaX y en PostgreSQL](<../../evidencias/practica6-8/2.2-comprobacion.png>)

Al comprobarlas aprendimos tres cosas de RelaX:

- El producto se escribe `⨯`; con el `×` de multiplicación marca error de sintaxis.
- En la división, los atributos del divisor tienen que ir al final del dividendo. Con `π id_producto, id_ingrediente (receta) ÷ preparadas` da 0 filas; al revés da las 2 correctas.
- Las columnas del resultado llevan el nombre de su relación (`producto.nombre`), y en la unión toman el de la primera, igual que `UNION` en SQL.

### 01. Bebidas de 100 pesos o más

**¿Qué bebidas cuestan 100 pesos o más?** · [`01-bebidas-de-100.sql`](<../../sql/practica6-8/consultas/01-bebidas-de-100.sql>)

```text
π nombre, precio (σ categoria = 'bebidas' ∧ precio ≥ 100 (producto))
```

$\sigma$ se queda con las filas y $\pi$ con las columnas: 10 de los 30 productos, los refrescos de 3 L, las caguamas y el cubetazo de 180. En SQL, $\sigma$ es el `WHERE` y $\pi$ la lista del `SELECT`.

![Consulta 01 en RelaX](<../../evidencias/practica6-8/2.2-01-relax.png>)

![Consulta 01 en PostgreSQL](<../../evidencias/practica6-8/2.2-01-psql.png>)

### 02. Turnos de los meseros

**¿En qué turnos trabajan los meseros?** · [`02-turnos-de-meseros.sql`](<../../sql/practica6-8/consultas/02-turnos-de-meseros.sql>)

```text
π turno_asignado (mesero)
```

Hay 10 meseros, pero solo salen 3 turnos. Una relación es un conjunto, así que $\pi$ quita los repetidos; en SQL hace falta escribir `DISTINCT`, o salen las 10 filas.

![Consulta 02 en RelaX](<../../evidencias/practica6-8/2.2-02-relax.png>)

![Consulta 02 en PostgreSQL](<../../evidencias/practica6-8/2.2-02-psql.png>)

### 03. Ingredientes por resurtir

**¿Qué ingredientes están por debajo de su stock mínimo?** · [`03-ingredientes-por-resurtir.sql`](<../../sql/practica6-8/consultas/03-ingredientes-por-resurtir.sql>)

```text
π nombre, unidad_medida, stock_actual, stock_minimo (σ stock_actual < stock_minimo (ingrediente))
```

Aquí la condición compara dos columnas de la misma fila. Salen 7 ingredientes, entre ellos la Coca de 3 L y el hielo. Es la misma condición con la que la pantalla de ingredientes del administrador marca lo que hay que resurtir.

![Consulta 03 en RelaX](<../../evidencias/practica6-8/2.2-03-relax.png>)

![Consulta 03 en PostgreSQL](<../../evidencias/practica6-8/2.2-03-psql.png>)

### 04. Personal del evento 178

**¿Quién del personal atendió o cobró en el evento 178?** · [`04-personal-del-evento-178.sql`](<../../sql/practica6-8/consultas/04-personal-del-evento-178.sql>)

```text
meseros = ρ id_usuario←id_mesero (π id_mesero (σ numero_evento = 178 (mesa)))
cajeros = ρ id_usuario←id_cajero (π id_cajero (σ numero_evento = 178 (pago)))
π id_usuario, nombre, rol ((meseros ∪ cajeros) ⋈ usuario)
```

La unión pide relaciones compatibles: mismo número de atributos y mismos dominios. Las dos son de un entero, pero las renombramos a `id_usuario` para luego reunirlas con `usuario`. Salen 4 personas: el mesero 43 y los tres cajeros de sus pagos.

![Consulta 04 en RelaX](<../../evidencias/practica6-8/2.2-04-relax.png>)

![Consulta 04 en PostgreSQL](<../../evidencias/practica6-8/2.2-04-psql.png>)

### 05. Productos que nunca se pidieron

**¿Qué productos de la muestra nunca se han pedido en una comanda?** · [`05-productos-sin-pedir.sql`](<../../sql/practica6-8/consultas/05-productos-sin-pedir.sql>)

```text
sin_pedir = π id_producto (producto) - π id_producto (comanda)
π id_producto, nombre, categoria (sin_pedir ⋈ producto)
```

A diferencia de la unión, la diferencia no es conmutativa. Quedan 17 productos: 8 son principales, como «Refresco de 3 L», que nunca se piden porque lo que se pide es una variante («Coca de 3 L fría»); los otros 9 sí tienen comandas en la base completa, pero no en la muestra. En SQL es `EXCEPT`.

![Consulta 05 en RelaX](<../../evidencias/practica6-8/2.2-05-relax.png>)

![Consulta 05 en PostgreSQL](<../../evidencias/practica6-8/2.2-05-psql.png>)

### 06. Ingrediente de un alimento y de una bebida

**¿Qué ingredientes se usan a la vez en un alimento y en una bebida?** · [`06-ingrediente-de-alimento-y-bebida.sql`](<../../sql/practica6-8/consultas/06-ingrediente-de-alimento-y-bebida.sql>)

```text
de_alimentos = π id_ingrediente (σ categoria = 'alimentos' (producto) ⋈ receta)
de_bebidas = π id_ingrediente (σ categoria = 'bebidas' (producto) ⋈ receta)
π id_ingrediente, nombre ((de_alimentos ∩ de_bebidas) ⋈ ingrediente)
```

Solo la sal: va en los tacos de longaniza, en la escarcha del vaso, en el Tehuacán preparado y en la michelada. La intersección no es un operador básico, porque se obtiene con dos diferencias: $R \cap S = R - (R - S)$.

![Consulta 06 en RelaX](<../../evidencias/practica6-8/2.2-06-relax.png>)

![Consulta 06 en PostgreSQL](<../../evidencias/practica6-8/2.2-06-psql.png>)

### 07. Cada mesa con cada mesero

**¿Qué sale de combinar cada mesa con cada mesero, sin condición?** · [`07-mesas-por-meseros.sql`](<../../sql/practica6-8/consultas/07-mesas-por-meseros.sql>)

```text
mesa ⨯ mesero
```

Salen 10 × 10 = **100 filas**, y solo 10 tienen sentido. Las otras dicen cosas falsas, como que la mesa 1 del evento 240 la atiende el mesero 17, cuando la atiende el 6. Por eso el producto casi siempre va con una selección encima: `σ id_mesero = id_usuario (mesa ⨯ mesero)` da las 10 correctas, y eso ya es una reunión theta.

![Consulta 07 en RelaX](<../../evidencias/practica6-8/2.2-07-relax.png>)

![Consulta 07 en PostgreSQL](<../../evidencias/practica6-8/2.2-07-psql.png>)

### 08. El mesero de cada cuenta

**¿Qué mesero atiende cada cuenta?** · [`08-mesero-de-cada-cuenta.sql`](<../../sql/practica6-8/consultas/08-mesero-de-cada-cuenta.sql>)

```text
π numero_evento, numero_mesa, id_mesero, folio, nombre (mesa ⋈ cuenta)
```

La reunión natural iguala todas las columnas que se llaman igual, aquí `numero_evento` y `numero_mesa`. Las 14 cuentas salen con su mesero, y las 3 mesas de los eventos programados se pierden porque todavía no tienen cuentas.

Igualar por nombre también puede salir mal: `cuenta ⋈ evento` da **0 filas**, porque las dos tienen una columna `estado` que significa cosas distintas («cerrada» y «finalizado») y nunca coinciden.

![Consulta 08 en RelaX](<../../evidencias/practica6-8/2.2-08-relax.png>)

![Consulta 08 en PostgreSQL](<../../evidencias/practica6-8/2.2-08-psql.png>)

### 09. La propina de cada pago

**¿Qué mesero recibió la propina de cada pago y en qué turno trabaja?** · [`09-propina-de-cada-pago.sql`](<../../sql/practica6-8/consultas/09-propina-de-cada-pago.sql>)

```text
π numero_pago, monto_propina, id_usuario, turno_asignado (pago ⋈ id_mesero_propina = id_usuario mesero)
```

Como las columnas se llaman distinto, usamos una reunión theta con la condición explícita. De 13 pagos quedan 7: los otros 6 no dejaron propina, su `id_mesero_propina` es nulo, y una comparación con nulo nunca es verdadera.

![Consulta 09 en RelaX](<../../evidencias/practica6-8/2.2-09-relax.png>)

![Consulta 09 en PostgreSQL](<../../evidencias/practica6-8/2.2-09-psql.png>)

### 10. Las cuentas con sus pagos

**¿Qué pagos tiene cada cuenta, incluidas las que todavía no tienen ninguno?** · [`10-cuentas-con-sus-pagos.sql`](<../../sql/practica6-8/consultas/10-cuentas-con-sus-pagos.sql>)

```text
π folio, estado, numero_pago, monto (cuenta ⟕ pago)
```

La reunión externa izquierda conserva todas las cuentas. Salen 15 filas: la cuenta 178-1-2 aparece dos veces porque se pagó en dos partes, y las dos cuentas del evento 231, que siguen abiertas, salen con el pago en `null`. Una reunión natural las habría perdido. En SQL es `LEFT JOIN`.

![Consulta 10 en RelaX](<../../evidencias/practica6-8/2.2-10-relax.png>)

![Consulta 10 en PostgreSQL](<../../evidencias/practica6-8/2.2-10-psql.png>)

### 11. Lo cobrado por evento

**¿Cuántos pagos se registraron y cuánto se cobró en cada evento?** · [`11-cobrado-por-evento.sql`](<../../sql/practica6-8/consultas/11-cobrado-por-evento.sql>)

```text
γ numero_evento; count(*)→pagos, sum(monto)→cobrado (pago)
```

$\gamma$ forma un grupo por evento y devuelve una fila por grupo. Los 13 pagos dan 6 eventos; el 178 tiene 3 pagos y suma 1,025 pesos. Los eventos sin pagos no aparecen, porque $\gamma$ solo agrupa filas que existen. Las sumas son de las dos cuentas por evento de la muestra, no del evento completo.

![Consulta 11 en RelaX](<../../evidencias/practica6-8/2.2-11-relax.png>)

![Consulta 11 en PostgreSQL](<../../evidencias/practica6-8/2.2-11-psql.png>)

### 12. Asistentes por tipo de evento

**¿Cuántos eventos hay de cada tipo, con cuántos asistentes en total y cuál fue el más grande?** · [`12-asistentes-por-tipo.sql`](<../../sql/practica6-8/consultas/12-asistentes-por-tipo.sql>)

```text
γ tipo_evento; count(*)→eventos, sum(numero_asistentes)→asistentes, max(numero_asistentes)→mayor (evento)
```

Varias funciones sobre los mismos grupos: las posadas son las más frecuentes (3 eventos y 548 asistentes), y el evento más grande fue uno empresarial, con 281 personas.

![Consulta 12 en RelaX](<../../evidencias/practica6-8/2.2-12-relax.png>)

![Consulta 12 en PostgreSQL](<../../evidencias/practica6-8/2.2-12-psql.png>)

### 13. Ingredientes de todas las bebidas preparadas

**¿Qué ingredientes llevan todas las bebidas preparadas (preparadas y micheladas de 1 L)?** · [`13-ingredientes-de-todas-las-preparadas.sql`](<../../sql/practica6-8/consultas/13-ingredientes-de-todas-las-preparadas.sql>)

```text
preparadas = π id_producto (σ id_producto_principal = 80 ∨ id_producto_principal = 88 (producto))
π id_ingrediente, nombre ((π id_ingrediente, id_producto (receta) ÷ preparadas) ⋈ ingrediente)
```

La división responde preguntas con «todos»: devuelve los ingredientes que aparecen junto a **cada una** de las bebidas preparadas. Salen el jugo de limón y la sal, o sea, lo que la barra no puede dejar que se acabe si quiere seguir sirviendo cualquier preparada. Con los operadores básicos se escribe así:

$$R \div S = \pi_{ing}(R) - \pi_{ing}\big((\pi_{ing}(R) \times S) - R\big)$$

Es decir, todos los ingredientes menos los que tienen alguna bebida a la que les falta. SQL no tiene división, así que lo escribimos con un doble `NOT EXISTS`: un ingrediente entra si no existe una bebida preparada cuya receta no lo lleve.

![Consulta 13 en RelaX](<../../evidencias/practica6-8/2.2-13-relax.png>)

![Consulta 13 en PostgreSQL](<../../evidencias/practica6-8/2.2-13-psql.png>)
