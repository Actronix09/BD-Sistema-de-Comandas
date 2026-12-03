# Álgebra relacional del Sistema de Comandas

Prácticas 6, 7 y 8 · Bases de Datos (3CV4)

Consultas en álgebra relacional sobre una muestra de la base normalizada, cada una con su expresión, su árbol en RelaX y su SQL equivalente en PostgreSQL.

---

## 2.1 Los datos en RelaX

El grupo [`relax/grupo.txt`](<../../sql/practica6-8/relax/grupo.txt>) se genera desde la base con un solo comando. No se edita a mano: si la base cambia, se vuelve a correr el mismo comando.

```bash
sql/practica6-8/relax/exportar-grupo.sh
```

El script usa la conexión de las variables de libpq (`PGHOST`, `PGDATABASE`, `PGUSER`, …). Para usar el `psql` de un contenedor se le pasa el comando completo:

```bash
PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_normalizada" \
    sql/practica6-8/relax/exportar-grupo.sh
```

### Cómo funciona

[`relax/exportar-grupo.sql`](<../../sql/practica6-8/relax/exportar-grupo.sql>) hace tres cosas en orden:

1. **Copia una muestra al esquema `relax`** de la misma base. Las tablas de `public` no se tocan. El SQL equivalente de cada consulta del 2.2 corre sobre ese esquema (`SET search_path = relax`), así que PostgreSQL y RelaX ven exactamente las mismas filas.
2. **Revisa la integridad de la muestra.** Recorre las claves foráneas de `public` en el catálogo y, para cada una entre dos tablas de la muestra, busca filas hijas sin su fila padre. Si encuentra una, se detiene con error y no escribe nada. Con la muestra actual revisa 26 claves foráneas, y ninguna tiene huérfanas.
3. **Escribe el grupo** en el formato de RelaX. Toma las columnas del catálogo, así que si una migración agrega una columna, el grupo la incluye solo.

### Qué entra en la muestra

La muestra parte de los eventos y baja por las claves foráneas, para que cada fila tenga a quien apunta:

| Paso | Qué se toma | Por qué |
| :-- | :-- | :-- |
| Eventos | 171 y 176 a 180 (finalizados), 231 (en curso) y 236, 237 y 240 (programados) | Hay de los tres estados; el 177 y el 236 tienen paquete |
| Cuentas | 2 por evento, de la misma mesa | Las atiende un solo mesero; las del 231 siguen abiertas y no tienen pagos |
| Comandas | 2 por cuenta, solo de los 25 productos más pedidos | Repite productos entre eventos, como necesita la división |
| Pagos, anticipos, organizadores y acuerdos | Todos los de las cuentas o los eventos elegidos | |
| Mesas | Las de las cuentas, más la mesa 1 de cada evento programado | Hay mesas sin cuentas |
| Productos | Los pedidos, los acordados y el principal de cada variante | Los acordados del evento programado nunca se pidieron |
| Recetas e ingredientes | Las recetas completas de los productos más pedidos, hasta 30 renglones | Una receta nunca queda a la mitad |
| Personal | Solo quien aparece en la muestra, sin la contraseña | |

Entre las comandas de una cuenta se prefieren las que preparó la persona de bar o cocina que más se repite en la muestra. Sin esa preferencia, cada comanda traía a otra persona y `usuario` pasaba de 30 filas.

| Relación | Filas | | Relación | Filas |
| :-- | --: | :-- | :-- | --: |
| `evento` | 10 | | `estacion` | 2 |
| `evento_organizador` | 11 | | `producto` | 30 |
| `anticipo` | 12 | | `ingrediente` | 23 |
| `mesa` | 10 | | `receta` | 28 |
| `cuenta` | 14 | | `paquete` | 2 |
| `usuario` | 29 | | `paquete_producto` | 2 |
| `mesero` | 10 | | `acuerdo` | 8 |
| `bar_cocina` | 9 | | `comanda` | 16 |
| `cajero_admin` | 10 | | `pago` | 13 |

Cinco relaciones quedan abajo de 10 filas porque así es la base o porque lo pide la integridad:

- **`estacion`** solo tiene bar y cocina.
- **`paquete`** solo incluye los paquetes acordados en los eventos elegidos.
- **`paquete_producto`** solo incluye los pares cuyo producto ya está en la muestra; traer el contenido completo de los paquetes pasaba de 40 productos.
- **`acuerdo`** son los 8 acuerdos de los eventos elegidos.
- **`bar_cocina`** son las 9 personas que prepararon las comandas de la muestra.

### Formato

| En la base | En RelaX | Ejemplo |
| :-- | :-- | :-- |
| `INTEGER`, `SMALLINT`, `NUMERIC` | `number` | `557.75` |
| `DATE` | `date` | `2025-12-11` |
| `TIMESTAMPTZ` | `string`, en la hora del salón | `'2025-12-11 21:54'` |
| `TIME` y texto | `string` | `'21:54:00'`, `'entregada'` |
| `NULL` | `null` | |

### Comprobación en RelaX

El grupo se pegó en la pestaña **Group Editor** de [RelaX](https://dbis-uibk.github.io/relax/calc/local/uibk/local/0): la vista previa no marcó errores y se cargó con **use Group in editor**. La consulta de prueba `π numero_evento, fecha, estado (σ fecha_mes = 12 (evento))` devolvió los 8 eventos de diciembre:

![El grupo cargado en RelaX con la consulta de prueba](<../../evidencias/practica6-8/2.1-relax-grupo.png>)

---

## 2.2 Consultas en álgebra

Trece consultas sobre la muestra del 2.1, al menos las que pide cada operador:

| Operador | Consultas | Qué demuestra |
| :-- | :-- | :-- |
| Selección $\sigma$ y proyección $\pi$ | [01](#01-bebidas-de-100-pesos-o-más), [02](#02-turnos-de-los-meseros), [03](#03-ingredientes-por-resurtir) | Filtrar filas y columnas, componerlos y quitar repetidos |
| Unión, diferencia e intersección | [04](#04-personal-del-evento-178), [05](#05-productos-que-nunca-se-pidieron), [06](#06-ingrediente-de-un-alimento-y-de-una-bebida) | Compatibilidad de unión, con renombre cuando hace falta |
| Producto cartesiano $\times$ | [07](#07-cada-mesa-con-cada-mesero) | Por qué casi nunca se usa solo |
| Reunión natural, theta y externa | [08](#08-el-mesero-de-cada-cuenta), [09](#09-la-propina-de-cada-pago), [10](#10-las-cuentas-con-sus-pagos) | Qué filas se pierden y cuáles se conservan |
| Agregación y agrupación $\gamma$ | [11](#11-lo-cobrado-por-evento), [12](#12-asistentes-por-tipo-de-evento) | Un resumen por grupo, con una o varias funciones |
| División $\div$ | [13](#13-ingredientes-de-todas-las-bebidas-preparadas) | Una pregunta con «todos» |

Cada consulta es un archivo de [`consultas/`](<../../sql/practica6-8/consultas/>) con la pregunta, la expresión y el SQL equivalente. Las líneas con sangría del `\echo` son la expresión que se pega tal cual en RelaX, así que la pregunta y el álgebra se escriben una sola vez.

```bash
# La pregunta, la expresión y el resultado de PostgreSQL, en orden
sql/practica6-8/consultas/correr.sh

# Cada expresión en RelaX contra el SQL del mismo archivo (necesita Playwright)
sql/practica6-8/relax/comprobar-consultas.js
```

Los dos usan la misma conexión que el exportador (variables de libpq o `PSQL`). El SQL corre sobre el esquema `relax`, el mismo que se exportó a `grupo.txt`, así que RelaX y PostgreSQL parten de las mismas filas.

### Cómo se comprobó

[`relax/comprobar-consultas.js`](<../../sql/practica6-8/relax/comprobar-consultas.js>) abre RelaX en un Chromium sin ventana, carga el grupo una vez y, por cada archivo de `consultas/`:

1. Pega la expresión, la ejecuta y guarda la captura del árbol y del resultado en `evidencias/practica6-8/2.2-NN-relax.png`.
2. Lee todas las filas del resultado. RelaX las enseña de 10 en 10, así que recorre las páginas.
3. Corre el SQL del mismo archivo en PostgreSQL.
4. Compara las dos listas de filas sin importar el orden (el álgebra no ordena), con los números sin ceros de sobra y los nulos como `null`.

Las 13 devuelven las mismas filas ([`2.2-comprobacion.txt`](<../../evidencias/practica6-8/2.2-comprobacion.txt>)). La salida de `correr.sh` está en [`2.2-consultas.txt`](<../../evidencias/practica6-8/2.2-consultas.txt>). Cuando un resultado tiene varias páginas, la captura muestra la última, que es donde quedan los nulos de la reunión externa.

Tres detalles de RelaX que salieron al comprobar:

- **El producto se escribe `⨯`** (U+2A2F) o `x`. El `×` de multiplicación (U+00D7) marca error de sintaxis.
- **En la división, los atributos del divisor van al final del dividendo.** `π id_producto, id_ingrediente (receta) ÷ preparadas` devuelve 0 filas; `π id_ingrediente, id_producto (receta) ÷ preparadas` devuelve las 2 correctas. En la definición del álgebra el orden no importa; es una limitación de RelaX.
- **Las columnas del resultado llevan el nombre de su relación** (`producto.nombre`). En la unión toman el de la primera relación, igual que `UNION` en SQL.

### 01. Bebidas de 100 pesos o más

**¿Qué bebidas cuestan 100 pesos o más?** · [`01-bebidas-de-100.sql`](<../../sql/practica6-8/consultas/01-bebidas-de-100.sql>)

```text
π nombre, precio (σ categoria = 'bebidas' ∧ precio ≥ 100 (producto))
```

La selección se queda con las filas y la proyección con las columnas. Una condición con $\wedge$ es lo mismo que dos selecciones en cascada: $\sigma_{c_1 \wedge c_2}(R) = \sigma_{c_1}(\sigma_{c_2}(R))$. Devuelve 10 de los 30 productos: los refrescos y las caguamas de 100 pesos y el cubetazo de 180. En SQL, $\sigma$ es el `WHERE` y $\pi$ la lista del `SELECT`.

![Consulta 01 en RelaX](<../../evidencias/practica6-8/2.2-01-relax.png>)

### 02. Turnos de los meseros

**¿En qué turnos trabajan los meseros?** · [`02-turnos-de-meseros.sql`](<../../sql/practica6-8/consultas/02-turnos-de-meseros.sql>)

```text
π turno_asignado (mesero)
```

`mesero` tiene 10 filas, pero la proyección devuelve 3: matutino, nocturno y vespertino. Una relación es un conjunto, así que $\pi$ elimina las filas repetidas. SQL trabaja con multiconjuntos y sin `DISTINCT` devolvería las 10.

![Consulta 02 en RelaX](<../../evidencias/practica6-8/2.2-02-relax.png>)

### 03. Ingredientes por resurtir

**¿Qué ingredientes están por debajo de su stock mínimo?** · [`03-ingredientes-por-resurtir.sql`](<../../sql/practica6-8/consultas/03-ingredientes-por-resurtir.sql>)

```text
π nombre, unidad_medida, stock_actual, stock_minimo (σ stock_actual < stock_minimo (ingrediente))
```

La condición compara dos atributos de la misma fila, no un atributo contra una constante. Salen 7 de 23 ingredientes, entre ellos la Coca de 3 L, el hielo y la tortilla. Es la misma condición con la que la pantalla de ingredientes del administrador marca los que hay que resurtir.

![Consulta 03 en RelaX](<../../evidencias/practica6-8/2.2-03-relax.png>)

### 04. Personal del evento 178

**¿Quién del personal atendió o cobró en el evento 178?** · [`04-personal-del-evento-178.sql`](<../../sql/practica6-8/consultas/04-personal-del-evento-178.sql>)

```text
meseros = ρ id_usuario←id_mesero (π id_mesero (σ numero_evento = 178 (mesa)))
cajeros = ρ id_usuario←id_cajero (π id_cajero (σ numero_evento = 178 (pago)))
π id_usuario, nombre, rol ((meseros ∪ cajeros) ⋈ usuario)
```

La unión solo existe entre relaciones **compatibles**: el mismo número de atributos y los mismos dominios. `π id_mesero (mesa)` y `π id_cajero (pago)` tienen un atributo de enteros cada una, pero se renombran los dos a `id_usuario` para poder reunir el resultado con `usuario`. Salen 4 personas: el mesero 43 de la mesa 1 y los cajeros 185, 193 y 196 de los tres pagos.

![Consulta 04 en RelaX](<../../evidencias/practica6-8/2.2-04-relax.png>)

### 05. Productos que nunca se pidieron

**¿Qué productos de la muestra nunca se han pedido en una comanda?** · [`05-productos-sin-pedir.sql`](<../../sql/practica6-8/consultas/05-productos-sin-pedir.sql>)

```text
sin_pedir = π id_producto (producto) - π id_producto (comanda)
π id_producto, nombre, categoria (sin_pedir ⋈ producto)
```

La diferencia también exige compatibilidad, y a diferencia de la unión no es conmutativa: $R - S \neq S - R$. De los 30 productos quedan 17, de dos tipos:

- **8 productos principales**, como Tacos o Refresco de 3 L. Lo que se pide es una variante (Coca de 3 L fría), así que tampoco tienen comandas en la base completa.
- **9 productos que la muestra dejó sin comandas**, como las gorditas, la Cuba libre o la Michelada de 1 L. En la base completa cada uno tiene entre 106 y 327 comandas, pero la muestra solo trae dos comandas por cuenta.

El «nunca» de la pregunta vale para la muestra, que es lo que ven RelaX y el SQL. En SQL es `EXCEPT`.

![Consulta 05 en RelaX](<../../evidencias/practica6-8/2.2-05-relax.png>)

### 06. Ingrediente de un alimento y de una bebida

**¿Qué ingredientes se usan a la vez en un alimento y en una bebida?** · [`06-ingrediente-de-alimento-y-bebida.sql`](<../../sql/practica6-8/consultas/06-ingrediente-de-alimento-y-bebida.sql>)

```text
de_alimentos = π id_ingrediente (σ categoria = 'alimentos' (producto) ⋈ receta)
de_bebidas = π id_ingrediente (σ categoria = 'bebidas' (producto) ⋈ receta)
π id_ingrediente, nombre ((de_alimentos ∩ de_bebidas) ⋈ ingrediente)
```

Los ingredientes de alimentos son 5 y los de bebidas 19. Solo la **sal** está en los dos: va en los tacos de longaniza, en la escarcha del vaso, en el Tehuacán preparado y en la michelada. La intersección no es un operador básico: $R \cap S = R - (R - S)$.

![Consulta 06 en RelaX](<../../evidencias/practica6-8/2.2-06-relax.png>)

### 07. Cada mesa con cada mesero

**¿Qué sale de combinar cada mesa con cada mesero, sin condición?** · [`07-mesas-por-meseros.sql`](<../../sql/practica6-8/consultas/07-mesas-por-meseros.sql>)

```text
mesa ⨯ mesero
```

El producto junta cada fila de `mesa` con cada fila de `mesero`. Salen 3 + 3 = 6 atributos y 10 × 10 = **100 filas**, de las que solo 10 tienen sentido: las que cumplen `id_mesero = id_usuario`. Las otras 90 dicen, por ejemplo, que la mesa 1 del evento 240 la atiende el mesero de turno vespertino 17, cuando la atiende el 6.

Por eso el producto casi nunca se usa solo. Lo que se busca es siempre una selección sobre él, que es justo la reunión theta: `σ id_mesero = id_usuario (mesa ⨯ mesero)` devuelve en RelaX las 10 filas correctas, lo mismo que `mesa ⋈ id_mesero = id_usuario mesero`. En SQL es `CROSS JOIN`.

![Consulta 07 en RelaX](<../../evidencias/practica6-8/2.2-07-relax.png>)

### 08. El mesero de cada cuenta

**¿Qué mesero atiende cada cuenta?** · [`08-mesero-de-cada-cuenta.sql`](<../../sql/practica6-8/consultas/08-mesero-de-cada-cuenta.sql>)

```text
π numero_evento, numero_mesa, id_mesero, folio, nombre (mesa ⋈ cuenta)
```

La reunión natural iguala **todos los atributos con el mismo nombre**, aquí `numero_evento` y `numero_mesa`, y los deja una sola vez. De las 10 mesas, las 3 de los eventos programados (236, 237 y 240) todavía no tienen cuentas y **se pierden**: no hay con qué emparejarlas. Las 14 cuentas sí aparecen, cada una con su mesero.

Igualar por nombre puede fallar. `cuenta ⋈ evento` devuelve **0 filas** en RelaX, porque las dos relaciones tienen un atributo `estado` con distinto significado: una cuenta está `cerrada` y un evento `finalizado`, y nunca coinciden. Ahí hace falta una reunión theta por `numero_evento` o renombrar uno de los dos.

![Consulta 08 en RelaX](<../../evidencias/practica6-8/2.2-08-relax.png>)

### 09. La propina de cada pago

**¿Qué mesero recibió la propina de cada pago y en qué turno trabaja?** · [`09-propina-de-cada-pago.sql`](<../../sql/practica6-8/consultas/09-propina-de-cada-pago.sql>)

```text
π numero_pago, monto_propina, id_usuario, turno_asignado (pago ⋈ id_mesero_propina = id_usuario mesero)
```

Los atributos se llaman distinto en cada relación, así que la reunión natural no sirve: sin atributos comunes sería un producto. La reunión theta dice la condición explícitamente. De los 13 pagos quedan 7. Los otros 6 no dejaron propina y tienen `id_mesero_propina` nulo, y una comparación con nulo nunca es verdadera, así que se pierden. También se pierden los meseros que no recibieron propina.

![Consulta 09 en RelaX](<../../evidencias/practica6-8/2.2-09-relax.png>)

### 10. Las cuentas con sus pagos

**¿Qué pagos tiene cada cuenta, incluidas las que todavía no tienen ninguno?** · [`10-cuentas-con-sus-pagos.sql`](<../../sql/practica6-8/consultas/10-cuentas-con-sus-pagos.sql>)

```text
π folio, estado, numero_pago, monto (cuenta ⟕ pago)
```

La reunión externa izquierda **conserva** todas las filas de `cuenta`, aunque no tengan pareja en `pago`. Las 14 cuentas dan 15 filas:

- La cuenta 178-1-2 aparece dos veces porque se pagó en dos partes (7366 y 7367).
- Las dos cuentas del evento 231, que sigue en curso, están **abiertas** y aún no tienen pagos. La reunión natural las perdería; la externa las deja con `numero_pago` y `monto` nulos.

En SQL es `LEFT JOIN … USING (numero_evento, secuencial)`.

![Consulta 10 en RelaX](<../../evidencias/practica6-8/2.2-10-relax.png>)

### 11. Lo cobrado por evento

**¿Cuántos pagos se registraron y cuánto se cobró en cada evento?** · [`11-cobrado-por-evento.sql`](<../../sql/practica6-8/consultas/11-cobrado-por-evento.sql>)

```text
γ numero_evento; count(*)→pagos, sum(monto)→cobrado (pago)
```

$\gamma$ forma un grupo por cada valor de `numero_evento` y devuelve una fila por grupo con sus funciones de agregación. Los 13 pagos dan 6 grupos; el 178 tiene 3 pagos y suma 1 025 pesos. Los eventos sin pagos (el 231 en curso y los programados) no aparecen, porque $\gamma$ solo forma grupos con las filas que existen. Las sumas son de las dos cuentas por evento que trae la muestra, no del evento completo. En SQL es `GROUP BY`.

![Consulta 11 en RelaX](<../../evidencias/practica6-8/2.2-11-relax.png>)

### 12. Asistentes por tipo de evento

**¿Cuántos eventos hay de cada tipo, con cuántos asistentes en total y cuál fue el más grande?** · [`12-asistentes-por-tipo.sql`](<../../sql/practica6-8/consultas/12-asistentes-por-tipo.sql>)

```text
γ tipo_evento; count(*)→eventos, sum(numero_asistentes)→asistentes, max(numero_asistentes)→mayor (evento)
```

Varias funciones sobre los mismos grupos. Los 10 eventos dan 5 tipos: las posadas son las más frecuentes (3 eventos, 548 asistentes) y el evento más grande es empresarial, con 281 personas.

![Consulta 12 en RelaX](<../../evidencias/practica6-8/2.2-12-relax.png>)

### 13. Ingredientes de todas las bebidas preparadas

**¿Qué ingredientes llevan todas las bebidas preparadas (preparadas y micheladas de 1 L)?** · [`13-ingredientes-de-todas-las-preparadas.sql`](<../../sql/practica6-8/consultas/13-ingredientes-de-todas-las-preparadas.sql>)

```text
preparadas = π id_producto (σ id_producto_principal = 80 ∨ id_producto_principal = 88 (producto))
π id_ingrediente, nombre ((π id_ingrediente, id_producto (receta) ÷ preparadas) ⋈ ingrediente)
```

La división responde preguntas con «todos». $R(\text{ingrediente}, \text{producto}) \div S(\text{producto})$ devuelve los ingredientes que aparecen en $R$ junto a **cada uno** de los productos de $S$. Aquí $S$ son las dos bebidas preparadas de la muestra, el Tehuacán preparado y la michelada con Clamato, y el resultado son el **jugo de limón** y la **sal**. Son los dos ingredientes que la barra no puede dejar que se acaben si quiere seguir sirviendo cualquier bebida preparada.

La división se puede escribir con los operadores básicos:

$$R \div S = \pi_{ing}(R) - \pi_{ing}\big((\pi_{ing}(R) \times S) - R\big)$$

Es decir: todos los ingredientes, menos los que **les falta** algún producto. SQL no tiene división y se escribe igual, con un doble `NOT EXISTS`: un ingrediente entra si no existe una bebida preparada cuya receta no lo lleve.

![Consulta 13 en RelaX](<../../evidencias/practica6-8/2.2-13-relax.png>)
