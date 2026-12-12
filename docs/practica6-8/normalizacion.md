# Normalización del Sistema de Comandas

Prácticas 6, 7 y 8 · Bases de Datos (3CV4)

Revisamos el esquema de la Práctica 3 ([`sql/esquema.sql`](<../../sql/esquema.sql>)) con las migraciones 001 a 003. Las reglas del negocio salen de la [Entrevista con el Cliente](<../practica1/Entrevista.md>) y del [Caso de Estudio](<../practica1/CasoDeEstudio.md>), y los números de la base poblada de la Práctica 4 (`comandas_carga`). Al final de cada sección va el script que los obtiene y su salida.

---

## 1.1 Pautas informales de diseño

Revisamos cada tabla con las cuatro pautas de diseño (Elmasri & Navathe, 2016, cap. 14):

1. **Semántica clara:** cada fila describe una sola cosa del negocio.
2. **Sin anomalías** al insertar, borrar o actualizar.
3. **Pocos nulos:** una columna casi siempre vacía describe algo que solo les pasa a algunas filas.
4. **Sin tuplas espurias:** reunir por las claves no inventa filas.

| Tabla | 1 | 2 | 3 | 4 | Observación |
| :-- | :--: | :--: | :--: | :--: | :-- |
| `evento`, `usuario`, `anticipo` | ✔ | ✔ | ✔ | ✔ | Las columnas de día, mes y año son generadas |
| `evento_organizador`, `paquete_producto` | ✔ | ✔ | ✔ | ✔ | Toda la fila es la clave |
| `mesero`, `cajero_admin` | ✔ | ✔ | ✔ | ✔ | `rol` se repite a propósito (ver 1.3) |
| `ingrediente`, `receta`, `paquete` | ✔ | ✔ | ✔ | ✔ | |
| `bar_cocina` | ✘ | ✔ | ✔ | ✔ | `estado` es de la estación, pero la fila es una persona |
| `mesa`, `cuenta` | ✔ | ✔ | ✔ | ⚠ | Hay que reunirlas por la clave completa |
| `producto` | ✔ | ✔ | ✘ | ✔ | 61 % sin producto principal |
| `acuerdo` | ✔ | ✘ | ✔ | ✔ | La contratación del paquete no tiene tabla propia |
| `comanda` | ✔ | ✔ | ✘ | ⚠ | 97 % sin cancelación; reunida con `pago` duplica filas |
| `pago` | ✘ | ✔ | ✘ | ⚠ | Mezcla el pago y la propina |

✔ cumple · ✘ falla · ⚠ el esquema cumple, pero una consulta mal escrita produce filas que no existen.

### Las que fallan

**`bar_cocina` (pauta 1).** El diccionario define `estado` como «disponibilidad de la estación», pero cada fila es una persona. Hay 25 personas en cocina y 20 en bar, y cada una trae su propio estado. Si tres cocineros dicen «ocupado» y uno «desocupado», ¿la cocina está ocupada? No hay una fila que lo diga. Es la única falla que viene de una dependencia funcional, y la corregimos en el 1.3.

**`producto` (pauta 3).** 131 de 214 productos (61 %) tienen `id_producto_principal` en `NULL` porque no son variantes. Podríamos sacar la relación a una tabla `variante`, pero decidimos dejarla: el `NULL` solo significa «es principal» y no causa anomalías. `descripcion` también está vacía en 54 %, pero la entrevista la pide breve y opcional.

**`acuerdo` (pauta 2).** El caso de estudio dice que «un evento puede contratar uno o varios paquetes», pero esa relación no tiene tabla: solo sabemos que un evento contrató un paquete porque hay filas en `acuerdo`. No podemos registrar la contratación antes de acordar un producto, y al borrar el último producto acordado se pierde el hecho de que el evento lo contrató.

**`comanda` (pauta 3).** 36,390 de 37,528 comandas (97 %) tienen `id_cajero_cancela` vacío. Una tabla `cancelacion (id_comanda, id_cajero, fecha_hora)` además guardaría cuándo se canceló. `detalles` (92 % vacía) es la nota opcional del cliente y se queda.

**`pago` (pautas 1 y 3).** Cada fila mezcla dos hechos: el pago a la cuenta y la propina al mesero. La mitad de los pagos no lleva propina, y el `CHECK ck_pago_propina_completa` existe solo para que `id_mesero_propina` y `monto_propina` no se contradigan, señal de que son otro hecho. La alternativa sería `propina (numero_pago, id_mesero, monto)`.

### Las de la pauta 4

`mesa` y `cuenta` tienen claves que empiezan con `numero_evento`. Si alguien las reúne solo por `numero_mesa`, la mesa 3 de un evento se junta con la mesa 3 de todos los demás:

| Reunión de `cuenta` con `mesa` | Filas |
| :-- | --: |
| Por `(numero_evento, numero_mesa)` | 7,515 |
| Solo por `numero_mesa` | 1,303,369 |

Con `comanda` y `pago` pasa algo parecido: los dos apuntan a la cuenta, así que reunirlos por la cuenta repite cada comanda por cada pago (48,610 filas en lugar de 37,354) y un `SUM(precio_cobrado)` sale inflado. Por eso la vista `v_cuenta` los suma por separado.

Ninguna de estas fallas, salvo `bar_cocina`, rompe una forma normal: son decisiones de diseño, y las dejamos como están.

**Resultado** de [`1.1-pautas.sql`](<../../sql/practica6-8/1.1-pautas.sql>) sobre la base poblada ([salida completa](<../../evidencias/practica6-8/1.1-pautas.txt>)):

![Salida de 1.1-pautas.sql](<../../evidencias/practica6-8/1.1-pautas.png>)

---

## 1.2 Dependencias funcionales

Una dependencia `X → Y` dice que dos filas que coinciden en `X` coinciden también en `Y` (Elmasri & Navathe, 2016, cap. 14). Tiene que valer para **cualquier** estado válido de la tabla, no solo para los datos de hoy. Por eso cada dependencia trae la regla del negocio de donde sale:

- **E:** Entrevista con el Cliente
- **CE:** Caso de Estudio
- **DD:** [Diccionario de datos](<../practica3/DiccionarioDeDatos.md>)
- **M003:** [migración 003](<../../sql/migraciones/003-cobro-paquetes.sql>), el cobro de los paquetes

### 1. El conjunto F

Las dependencias que salen de una clave van juntas. Los atributos generados (los componentes de las fechas y el folio) también cuentan: el gestor los calcula de otras columnas.

| # | Dependencia | Regla del negocio |
| :-- | :-- | :-- |
| df1 | `numero_evento → fecha, tipo_evento, numero_asistentes, estado, secuencial_anfitrion` | CE: el evento tiene «fecha, tipo de evento, … estado del evento». M003: tiene **una** cuenta del anfitrión |
| df2 | `fecha → fecha_dia, fecha_mes, fecha_anio` | La fecha es un atributo compuesto (Regla 2) |
| df3 | `id_usuario → nombre, usuario, fecha_nacimiento, contrasena_hash, rol` | E: «hay mesero, cocina, bar, y cajero/administrador»; cada persona tiene un solo rol |
| df4 | `usuario → id_usuario` | DD: es el «nombre de acceso al sistema»; dos personas no pueden entrar con el mismo |
| df5 | `fecha_nacimiento → día, mes, año` | Regla 2 |
| df6 | `id_usuario → turno_asignado` (`mesero`) | DD: «turno en el que trabaja» |
| df7 | `∅ → rol` (los tres subtipos) | La tabla de un subtipo solo guarda personas de ese rol; un `CHECK` lo fija |
| df8 | `id_usuario → estacion_asignada` (`bar_cocina`) | E: el personal de preparación está en «cocina» o en «bar» |
| df9 | `estacion_asignada → estado` (`bar_cocina`) | DD: `estado` es la «disponibilidad de la estación» |
| df10 | `id_usuario → nivel_acceso, caja_asignada` (`cajero_admin`) | DD: «nivel de acceso» y «número de caja que atiende» |
| df11 | `numero_evento, numero_mesa → id_mesero` | E: «cada mesa tiene su número» y «se asignan a cada mesero un grupo de mesas» |
| df12 | `numero_evento, secuencial → numero_mesa, nombre, estado` | E: se cobra «por grupo de invitados», con «2 - 3 cuentas por mesa» |
| df13 | `numero_evento, numero_mesa, secuencial → folio` | DD: el folio es «evento-mesa-secuencial» |
| df14 | `folio → numero_evento, numero_mesa, secuencial` | El folio se lee de vuelta: sus partes van separadas por guiones |
| df15 | `id_producto → nombre, descripcion, categoria, precio, id_producto_principal` | E: cada producto tiene «nombre, precio e ingredientes» |
| df16 | `nombre → id_producto` | E: se pide por su nombre en la carta, y cada variante tiene nombre propio |
| df17 | `id_ingrediente → nombre, unidad_medida, stock_actual, stock_minimo` | E: «queremos saber cuánto queda de cada ingrediente y cuándo hay que resurtir» |
| df18 | `nombre → id_ingrediente` | E: «el tomate o el hielo se usan en muchos platillos»: es un solo ingrediente con un solo stock |
| df19 | `id_producto, id_ingrediente → cantidad_por_porcion` | E: «cada platillo o bebida tiene su receta con las cantidades» |
| df20 | `numero_paquete → monto, detalles` | CE: el paquete tiene un «monto presupuestado» |
| df21 | `numero_evento, numero_paquete, id_producto → cantidad_acordada, modo_cobro` | M003: «cada producto acordado tiene un modo de cobro» |
| df22 | `id_comanda → fecha_hora, precio_cobrado, estado, detalles, numero_evento, secuencial, id_mesero, id_producto, id_bar_cocina, id_cajero_cancela, tipo_cobro` | CE: «cada comanda hace referencia a un producto» y «la levanta un solo mesero» |
| df23 | `fecha_hora → día, mes, año, hora` (`comanda`) | Regla 2 |
| df24 | `numero_pago → monto, forma_pago, fecha_hora, numero_evento, secuencial, id_cajero, id_mesero_propina, monto_propina` | CE: «una cuenta puede recibir uno o varios pagos» |
| df25 | `fecha_hora → día, mes, año, hora` (`pago`) | Regla 2 |
| df26 | `id_anticipo → monto, fecha, numero_evento` | E: el salón recibe «anticipos o depósitos antes del evento» |
| df27 | `fecha → día, mes, año` (`anticipo`) | Regla 2 |

`evento_organizador` y `paquete_producto` solo tienen dependencias triviales: toda la fila es la clave.

### 2. Lo que dicen los datos

Comprobamos F contra la base poblada. Todas se cumplen menos `df9`: las dos estaciones aparecen ocupadas y desocupadas a la vez, porque los datos guardan el estado de cada persona.

| `estacion_asignada` | ocupado | desocupado |
| :-- | --: | --: |
| bar | 6 | 14 |
| cocina | 12 | 13 |

También encontramos lo contrario: relaciones que se cumplen en **todos** los datos y que aun así no son dependencias, porque una regla del negocio permite romperlas. Si hubiéramos sacado F de los datos, estas cinco habrían entrado por error:

| Parece dependencia | Lo que dicen los datos | Regla que la descarta |
| :-- | :-- | :-- |
| `fecha → numero_evento` | 240 eventos en 240 fechas distintas | E: «se **suele** atender un único evento a la vez»: suele, no siempre |
| `numero_evento, secuencial → id_mesero` (`comanda`) | Ninguna cuenta tiene comandas de dos meseros | CE: «una mesa puede ser atendida por más de un mesero» |
| `id_producto → precio_cobrado` | Ningún producto se cobró a dos precios | E: los precios «tienen tendencia a cambiar por temporada» |
| `numero_evento, id_producto → cantidad_acordada` | Ningún producto viene en dos paquetes del mismo evento | M003: si viene en dos paquetes, cada uno tiene su cantidad |
| `numero_evento, numero_mesa, nombre → secuencial` | Ninguna mesa repite un nombre de cuenta | Solo se prohíbe entre cuentas **abiertas** (`ux_cuenta_nombre_abierta`) |

El caso del mesero es el más tramposo. El generador de la Práctica 4 siempre usa al mesero de la mesa, así que los datos coinciden. Pero si a media fiesta el mesero de la mesa 5 se va y otro lo cubre, las comandas anteriores tienen que seguir diciendo quién las levantó.

**Resultado** de [`1.2-dependencias.sql`](<../../sql/practica6-8/1.2-dependencias.sql>) ([salida completa](<../../evidencias/practica6-8/1.2-dependencias.txt>)):

![Salida de 1.2-dependencias.sql](<../../evidencias/practica6-8/1.2-dependencias.png>)

### 3. Cierres y claves candidatas

El cierre `X⁺` es todo lo que `X` determina: empezamos con `X` y vamos agregando el lado derecho de cada dependencia cuyo lado izquierdo ya tenemos. Un atajo: un atributo que no aparece a la derecha de ninguna dependencia tiene que estar en todas las claves.

En casi todas las tablas, los atributos que no aparecen a la derecha ya alcanzan para todo, y esa es la única clave candidata (por ejemplo, `{id_comanda}⁺` con `df22` y `df23` da las 16 columnas de `comanda`). Cuatro tablas tienen dos:

| Tabla | Claves candidatas | Cómo se llega |
| :-- | :-- | :-- |
| `usuario` | `{id_usuario}` y `{usuario}` | `usuario⁺`: por `df4` entra `id_usuario`, y desde ahí `df3` y `df5` dan las 9 columnas |
| `producto` | `{id_producto}` y `{nombre}` | Igual, con `df16` y `df15` |
| `ingrediente` | `{id_ingrediente}` y `{nombre}` | Igual, con `df18` y `df17` |
| `cuenta` | `{numero_evento, secuencial}` y `{folio}` | `folio⁺`: por `df14` entran sus tres partes y `df12` da el resto |

`folio` es una clave que el esquema no declara `UNIQUE`, y no hace falta: el gestor la calcula de la clave primaria.

### 4. Conjunto mínimo

Partimos los lados derechos en un atributo cada uno y buscamos atributos y dependencias que sobren. Solo `cuenta` cambia:

- **Sobra `numero_mesa` en `df13`.** `{numero_evento, secuencial}⁺` ya trae `numero_mesa` por `df12`, así que basta con la cuenta para saber el folio.
- **Sobra `folio → numero_mesa`.** Con `folio → numero_evento` y `folio → secuencial` llegamos a la cuenta, y `df12` nos da la mesa.

En las demás, ningún atributo del lado izquierdo sobra y cada atributo derecho solo se alcanza por su dependencia. Para `cuenta` queda:

```text
numero_evento, secuencial → numero_mesa
numero_evento, secuencial → nombre
numero_evento, secuencial → estado
numero_evento, secuencial → folio
folio → numero_evento
folio → secuencial
```

### 5. Comparación con otro equipo

Le pasamos F a otro equipo del grupo y nos regresó su versión, G, de cuatro tablas: `evento`, `cuenta`, `comanda` y `bar_cocina` ([su archivo](<../../evidencias/practica6-8/1.2-dependencias-otro-equipo.md>)). Dos conjuntos son equivalentes si cada dependencia de uno se deduce del otro (Elmasri & Navathe, 2016, cap. 15), así que revisamos las dos direcciones solo en esas cuatro tablas.

| Tabla | G | ¿G se deduce de F? | ¿F se deduce de G? |
| :-- | :-- | :--: | :--: |
| `evento` | `numero_evento → fecha, tipo_evento, …` y `fecha → fecha_dia, fecha_mes, fecha_anio` | ✔ son `df1` y `df2` | ✔ |
| `comanda` | `id_comanda → fecha_hora, precio_cobrado, …` y `fecha_hora → día, mes, año, hora` | ✔ son `df22` y `df23`, con las mismas columnas | ✔ |
| `cuenta` | `numero_evento, secuencial → numero_mesa, nombre, folio, estado` y `numero_evento, secuencial, numero_mesa → folio` | ✔ la primera sale de `df12` y `df13`; la segunda es `df13` | ✘ falta `df14` |
| `bar_cocina` | `id_usuario → rol, estacion_asignada` | ✔ `df8`, y `id_usuario → rol` sale de `df7` por aumento | ✘ falta `df7` |

**No son equivalentes.** Todo lo de G está en `F⁺`, pero dos de nuestras dependencias no se deducen de G, así que `G⁺ ⊂ F⁺`. Las dos diferencias:

- **`df14` `folio → numero_evento, numero_mesa, secuencial`.** Con G, `{folio}⁺ = {folio}`, y el folio no es clave de `cuenta`. Nosotros sí la tomamos como clave candidata: el folio se arma como `evento-mesa-secuencial` con guiones, así que de un folio se leen de vuelta sus tres partes, y dos cuentas no pueden tener el mismo. No cambia la forma normal: con las dos versiones `cuenta` está en FNBC. Su segunda dependencia sobra, igual que nos pasó en el conjunto mínimo: `numero_mesa` está de más en el lado izquierdo.
- **`df7` `∅ → rol`.** Para G, el rol depende de cada persona. Para nosotros es el mismo en toda la tabla, porque un `CHECK` solo deja guardar `bar_cocina`. `∅ → rol` implica `id_usuario → rol`, pero no al revés. Con G, `bar_cocina` queda en FNBC sin excepciones. Con F, el lado izquierdo vacío no es superclave, y por eso en la 1.3 la dejamos como una excepción que decidimos conservar.

En lo importante coincidimos: G también describe la dependencia transitiva `id_usuario → estacion_asignada → estado` y la misma descomposición en `bar_cocina` y `estacion`.

---

## 1.3 Formas normales

Con las definiciones de Elmasri y Navathe (2016, cap. 14), donde un atributo **primo** es el que forma parte de alguna clave candidata:

- **2FN:** ningún atributo no primo depende de una parte de una clave.
- **3FN:** en toda `X → A` no trivial, `X` es superclave o `A` es primo.
- **FNBC:** en toda `X → A` no trivial, `X` es superclave.

Para la 1FN usamos los criterios de los apuntes: valores atómicos, un tipo por columna, nombres únicos y el orden de las filas no importa.

### La forma normal de cada tabla

**1FN.** Las 17 tablas de la Práctica 3 cumplen. Los atributos multivaluados ya tienen su tabla desde la Práctica 3 (`evento_organizador`, `receta`), y las fechas se guardan como `DATE` o `TIMESTAMPTZ`, no como texto. `cuenta.folio` (`58-3-12`) parece compuesto, pero es un identificador que se usa entero, como una CURP, y sus partes ya están en sus columnas.

**2FN.** Solo puede fallar una tabla con clave de varias columnas y atributos no primos:

| Tabla | Atributos no primos | ¿Dependen de una parte de la clave? |
| :-- | :-- | :-- |
| `mesa` | `id_mesero` | No: el número de mesa se repite en cada evento |
| `cuenta` | `numero_mesa`, `nombre`, `estado` | No: `secuencial` numera las cuentas de **un** evento |
| `receta` | `cantidad_por_porcion` | No: la cantidad es de la pareja producto-ingrediente |
| `acuerdo` | `cantidad_acordada`, `modo_cobro` | No: M003 permite el mismo producto en dos paquetes |

`acuerdo` fue el que más dudas nos dio. Si cada producto tuviera una sola cantidad por evento, `cantidad_acordada` dependería de `(numero_evento, id_producto)` y la tabla no estaría en 2FN.

**3FN y FNBC.** Estas son las únicas dependencias cuyo lado izquierdo no es superclave:

| Dependencia | Tablas | Qué decidimos |
| :-- | :-- | :-- |
| `df9` `estacion_asignada → estado` | `bar_cocina` | **Descomponer** (migración 004) |
| `fecha → día, mes, año` | `evento`, `usuario`, `comanda`, `pago`, `anticipo` | Conservar: son columnas generadas |
| `df7` `∅ → rol` | `mesero`, `bar_cocina`, `cajero_admin` | Conservar: un `CHECK` fija el valor |

Las fechas las conservamos porque son `GENERATED ALWAYS … STORED`: nadie puede escribirlas, así que no se pueden contradecir con `fecha`. Sacarlas a una tabla `calendario` obligaría a registrar cada fecha antes de abrir un evento y agregaría una reunión a todos los reportes por mes. Es una desnormalización controlada.

`rol` está en cada subtipo para la clave foránea `(id_usuario, rol) → usuario`, que impide que una persona sea mesero y cajero a la vez. Sin la columna, esa regla tendría que pasar a un disparador.

Ninguna tabla está en 3FN sin estar en FNBC: las cuatro tablas con dos claves candidatas tienen claves que no comparten columnas.

### La descomposición de `bar_cocina`

```text
bar_cocina (id_usuario, rol, estado, estacion_asignada)
df8  id_usuario        → estacion_asignada
df9  estacion_asignada → estado
df7  ∅                 → rol
```

Sacamos `estado` junto con su determinante a una tabla nueva:

```text
R1 = bar_cocina (id_usuario, rol, estacion_asignada)   F1 = { id_usuario → estacion_asignada, ∅ → rol }
R2 = estacion   (estacion, estado)                     F2 = { estacion → estado }
```

- **Reunión sin pérdida.** `R1 ∩ R2 = {estacion}` y `{estacion}⁺` es todo R2, así que `R1 ⋈ R2` devuelve exactamente la tabla original. En la base, `bar_cocina ⋈ estacion` da 45 filas, las mismas 45 personas.
- **Preservación de dependencias.** `F1 ∪ F2` son `df8`, `df7` y `df9`, cada una dentro de una sola tabla. `id_usuario → estado` se sigue deduciendo por transitividad.
- **FNBC.** En cada tabla el único lado izquierdo no vacío es su clave.

Ahora, para marcar la cocina como ocupada se cambia una fila y no 25, se puede registrar el estado de una estación que aún no tiene personal, y dar de baja a la última persona ya no borra el estado. La Práctica 5 tropezó justo con esto: su `UPDATE` sobre `bar_cocina.estado` calculaba un estado por persona.

### La migración 004

[`004-estacion.sql`](<../../sql/migraciones/004-estacion.sql>) hace la descomposición sobre la base poblada, en una sola transacción: crea `estacion`, le pasa los datos con `INSERT … SELECT`, agrega la clave foránea `fk_bar_cocina_estacion`, revisa que nadie se quede sin estación y quita `bar_cocina.estado`.

Como cada persona traía su propio estado, decidimos que **una estación está desocupada si al menos una persona de ella lo está**, porque todavía puede recibir otra comanda.

| | Antes | Después |
| :-- | :-- | :-- |
| Columnas de `bar_cocina` | `id_usuario, rol, estado, estacion_asignada` | `id_usuario, rol, estacion_asignada` |
| Personas | 45 (20 en bar y 25 en cocina) | 45 |
| Estado del bar | 6 ocupadas y 14 desocupadas | `desocupado` |
| Estado de la cocina | 12 ocupadas y 13 desocupadas | `desocupado` |
| Comandas preparadas por alguien de bar o cocina | 36,906 | 36,906 |

La aplicamos a una copia de la base poblada, como pide la práctica. También funciona al revés, cuando las migraciones van antes de la carga (`poblar.sh`, `make -C sql pruebas` y la demo): crea las dos estaciones y `poblar.sql` les asigna su estado con la misma regla.

**Resultado** de [`1.3-estacion.sql`](<../../sql/practica6-8/1.3-estacion.sql>) antes y después de la migración ([salida completa](<../../evidencias/practica6-8/1.3-migracion-004.txt>)):

![bar_cocina antes de la migración 004](<../../evidencias/practica6-8/1.3-antes.png>)

![bar_cocina y estacion después de la migración 004](<../../evidencias/practica6-8/1.3-despues.png>)
