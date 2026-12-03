# Normalización del Sistema de Comandas

Prácticas 6, 7 y 8 · Bases de Datos (3CV4)

Revisión del esquema de la Práctica 3 ([`sql/esquema.sql`](<../../sql/esquema.sql>)) con las migraciones `001` a `003` ([`sql/migraciones/`](<../../sql/migraciones>)). Las reglas del negocio salen de la [Entrevista con el Cliente](<../practica1/Entrevista.md>) y del [Caso de Estudio](<../practica1/CasoDeEstudio.md>).

Los números de este documento los devolvió la base poblada de la Práctica 4 (`comandas_carga`). El script que los obtiene es [`verificaciones/1.1-pautas.sql`](<../../sql/practica6-8/1.1-pautas.sql>) y su salida está en [`evidencias/1.1-pautas.txt`](<../../evidencias/practica6-8/1.1-pautas.txt>).

---

## 1.1 Pautas informales de diseño

Cada tabla se revisa contra las cuatro pautas:

1. **Semántica clara.** Cada fila describe una sola cosa del negocio, una entidad o una relación, y no mezcla dos.
2. **Sin anomalías.** No hay que repetir un dato para insertar, borrar una fila no hace perder otro hecho, y cambiar un dato no obliga a cambiarlo en varias filas.
3. **Pocos nulos.** Una columna que casi siempre está vacía describe algo que solo les pasa a algunas filas, y suele pertenecer a otra tabla.
4. **Sin tuplas espurias.** Las tablas se reúnen por sus claves primarias y foráneas. Si se reúnen por otra columna, aparecen filas que no existen en el negocio.

### Evento, organizador y personal

**`evento`.** *Cada fila es un evento que el salón atiende en una fecha, con su tipo, sus asistentes esperados y su estado.*
- Semántica clara: describe solo al evento.
- `fecha_dia`, `fecha_mes` y `fecha_anio` repiten lo que ya dice `fecha`. No causan anomalías porque son columnas generadas (`GENERATED ALWAYS … STORED`): el gestor las recalcula y no se pueden escribir a mano.
- `secuencial_anfitrion` (migración `003`) apunta a la cuenta del anfitrión. Solo la llenan los eventos que cargan excedentes al anfitrión; los demás la dejan en `NULL`.

**`evento_organizador`.** *Cada fila dice que una persona organiza el evento N o es su cliente.*
- Es el atributo multivaluado Organizador. Toda la fila es la clave: no hay nada que se repita ni que se pueda contradecir.
- Cumple las cuatro pautas.

**`usuario`.** *Cada fila es una persona del personal que entra al sistema, con su nombre de acceso, su fecha de nacimiento y su rol.*
- Los componentes de la fecha de nacimiento son generados, igual que en `evento`.
- `rol` es el discriminador de la jerarquía.
- Cumple las cuatro pautas.

**`mesero`, `bar_cocina` y `cajero_admin`.** *Cada fila dice que el usuario X es mesero (o trabaja en bar o cocina, o es cajero o administrador), con los datos propios de ese puesto.*
- La columna `rol` repite en cada fila el mismo valor (`'mesero'`, etcétera). Es redundancia a propósito: sirve para la clave foránea compuesta `(id_usuario, rol)`, que impide que un usuario esté en dos subtipos. No admite anomalías porque un `CHECK` fija su valor.
- **`bar_cocina` falla la pauta 1 en `estado`.** El diccionario de datos la describe como «disponibilidad de la estación», pero la fila es una persona. Hoy hay 25 personas en cocina y 20 en bar (18 ocupadas y 27 desocupadas). Con varias personas en cocina, el estado de la estación queda repartido en varias filas que pueden decir cosas distintas, y no hay una fila que diga si la cocina está ocupada.

### Mesa y cuenta

**`mesa`.** *Cada fila es la mesa número M montada para el evento E y atendida por el mesero X.*
- Es entidad débil de `evento`: su clave es `(numero_evento, numero_mesa)`.
- Cumple las cuatro pautas, con una advertencia sobre la pauta 4 que se explica en `cuenta`.

**`cuenta`.** *Cada fila es la cuenta S del evento E, abierta en la mesa M a nombre de un grupo de invitados, abierta o cerrada.*
- `folio` repite datos de la propia fila (`evento-mesa-secuencial`). Es generado, así que no se puede contradecir.
- **Riesgo de la pauta 4.** La clave de `mesa` y la de `cuenta` empiezan con `numero_evento`. Si alguien reúne `cuenta` con `mesa` solo por `numero_mesa`, cada cuenta se empareja con la mesa de ese número en todos los eventos:

  | Reunión | Filas |
  | :-- | --: |
  | Por la clave completa `(numero_evento, numero_mesa)` | 7,515 |
  | Solo por `numero_mesa` | 1,303,369 |

  Sobran 1,295,854 filas que no existen. El esquema no tiene la falla, porque la clave foránea es compuesta, pero las consultas deben reunir siempre por la clave completa.

### Catálogo: producto, inventario y paquetes

**`producto`.** *Cada fila es un producto del menú con su categoría y su precio vigente; si es variante de otro, dice cuál es el principal.*
- **Falla la pauta 3.** De 214 productos:
  - 131 (61 %) tienen `id_producto_principal` en `NULL`, porque no son variantes. La relación Variante solo les pasa a 83 productos.
  - 115 (54 %) no tienen `descripcion`. Esta sí es un dato opcional del propio producto (la entrevista la pide «breve», no obligatoria), así que no se mueve.
- La alternativa para la variante es una tabla `variante (id_producto, id_producto_principal)` con una fila solo por cada variante. Se conserva como está porque el `NULL` tiene un significado único («es principal») y no genera anomalías.

**`ingrediente`.** *Cada fila es un insumo del inventario con su unidad, su existencia y su mínimo para resurtir.*
- Cumple las cuatro pautas. Un ingrediente compartido, como el hielo, tiene un solo stock, que es la razón por la que dejó de ser atributo de Producto.

**`receta`.** *Cada fila dice cuánto lleva una porción del producto P del ingrediente I.*
- La cantidad es de la pareja, no de uno de los dos. Cumple las cuatro pautas.

**`paquete`.** *Cada fila es un paquete del catálogo con su precio.*
- `detalles` guarda el nombre del paquete («Paquete Básico», «Paquete Oro»). El nombre de la columna no dice lo que guarda, pero no hay anomalía.

**`paquete_producto`.** *Cada fila dice que el paquete P incluye el producto X en su contenido base.*
- Toda la fila es la clave. Cumple las cuatro pautas.

**`acuerdo`.** *Cada fila dice que, en el evento E, el paquete P incluye Q unidades del producto X, que se cobran en el modo M.*
- **Falla la pauta 2.** El caso de estudio tiene la relación Evento–Incluye–Paquete («un evento puede contratar uno o varios paquetes»), pero el esquema no tiene una tabla para ella: que un evento contrató un paquete solo se sabe porque hay filas de `acuerdo`.
  - **Inserción:** no se puede registrar que un evento contrató un paquete hasta acordar al menos un producto.
  - **Borrado:** al borrar el último producto acordado de un paquete, se pierde el hecho de que el evento lo contrató.
- En la base, 141 de los 240 eventos tienen paquete. En todos aparece por medio de `acuerdo`.

### Operación: comanda, pago y anticipo

**`comanda`.** *Cada fila es una porción de un producto que un mesero pidió para una cuenta, con el precio que se le cobró, su estado y, cuando aplica, quién la preparó y quién la canceló.*
- `precio_cobrado` **no** repite `producto.precio`. La entrevista dice que los precios «tienen tendencia a cambiar por temporada», y la comanda guarda el que se cobró en ese momento. No hay una dependencia `id_producto → precio_cobrado`.
- Los componentes de `fecha_hora` son generados.
- **Falla la pauta 3 en la cancelación.** De 37,528 comandas, 36,390 (97 %) tienen `id_cajero_cancela` en `NULL`. Solo 1,138 se cancelaron. La cancelación es un hecho que les pasa a pocas comandas, y una tabla aparte, `cancelacion (id_comanda, id_cajero, fecha_hora)`, guardaría además cuándo se canceló, que hoy no se sabe.
- `detalles` está vacía en 34,555 comandas (92 %). Es la nota opcional del cliente y la entrevista dice que se registra «de ser necesario», así que es un atributo opcional del propio pedido y se queda.
- `id_bar_cocina` está vacía en 622 comandas, las pendientes o canceladas antes de prepararse. Es poco y tiene un significado claro.
- **El mesero no depende de la mesa.** En la base, las 37,528 comandas tienen el mismo mesero que la mesa de su cuenta. Aun así, no es una dependencia:
  - El caso de estudio dice que «una mesa puede ser atendida por más de un mesero».
  - La entrevista pide saber «qué mesero hizo qué orden», que es un dato de cada comanda y no de la mesa.
  - Si el mesero de una mesa cambia a mitad del evento, las comandas anteriores deben seguir diciendo quién las levantó.

  Los datos coinciden porque el generador de la Práctica 4 siempre usa al mesero de la mesa, no porque lo pida una regla.
- **Riesgo de la pauta 4.** `comanda` y `pago` apuntan a `cuenta`, pero no entre sí. Si se reúnen por la cuenta, cada comanda se repite por cada pago:

  | | Filas |
  | :-- | --: |
  | Comandas de cuentas que tienen pago | 37,354 |
  | `comanda ⋈ pago` por `(numero_evento, secuencial)` | 48,610 |

  Sobran 11,256 filas, y un `SUM(precio_cobrado)` sobre esa reunión da un total de ventas inflado. Por eso `v_cuenta` suma comandas y pagos en subconsultas separadas.

**`pago`.** *Cada fila es un pago de un monto, en una forma de pago, a una cuenta, recibido por un cajero; si el cliente dejó propina, dice para qué mesero y de cuánto.*
- **Falla la pauta 1 y la 3.** La fila mezcla dos hechos: el pago a la cuenta y la propina al mesero. 4,817 de 9,640 pagos (50 %) no llevan propina, así que `id_mesero_propina` y `monto_propina` quedan en `NULL` juntos. El `CHECK ck_pago_propina_completa` existe solo para que esas dos columnas no se contradigan, señal de que forman un hecho aparte.
- La alternativa es `propina (numero_pago, id_mesero, monto)`, con una fila solo cuando hubo propina.

**`anticipo`.** *Cada fila es un anticipo de un monto pagado en una fecha a cuenta de un evento.*
- Cumple las cuatro pautas.

### Resumen

| Tabla | 1 Semántica | 2 Anomalías | 3 Nulos | 4 Espurias | Por qué |
| :-- | :--: | :--: | :--: | :--: | :-- |
| `evento` | ✓ | ✓ | ✓ | ✓ | Columnas de fecha generadas |
| `evento_organizador` | ✓ | ✓ | ✓ | ✓ | |
| `usuario` | ✓ | ✓ | ✓ | ✓ | |
| `mesero` | ✓ | ✓ | ✓ | ✓ | `rol` repetido a propósito, fijado por `CHECK` |
| `bar_cocina` | ✗ | ✓ | ✓ | ✓ | `estado` es de la estación, pero la fila es una persona |
| `cajero_admin` | ✓ | ✓ | ✓ | ✓ | |
| `mesa` | ✓ | ✓ | ✓ | ⚠ | Hay que reunirla por la clave completa |
| `cuenta` | ✓ | ✓ | ✓ | ⚠ | Hay que reunirla por la clave completa |
| `producto` | ✓ | ✓ | ✗ | ✓ | 61 % sin principal |
| `ingrediente` | ✓ | ✓ | ✓ | ✓ | |
| `receta` | ✓ | ✓ | ✓ | ✓ | |
| `paquete` | ✓ | ✓ | ✓ | ✓ | `detalles` guarda el nombre |
| `paquete_producto` | ✓ | ✓ | ✓ | ✓ | |
| `acuerdo` | ✓ | ✗ | ✓ | ✓ | La contratación del paquete no tiene tabla propia |
| `comanda` | ✓ | ✓ | ✗ | ⚠ | 97 % sin cancelación; reunirla con `pago` duplica filas |
| `pago` | ✗ | ✓ | ✗ | ⚠ | Mezcla el pago y la propina; 50 % sin propina |
| `anticipo` | ✓ | ✓ | ✓ | ✓ | |

✓ cumple · ✗ falla · ⚠ el esquema cumple, pero una consulta mal escrita produce tuplas espurias.

Ninguna de estas fallas viene de una dependencia funcional que rompa una forma normal: son decisiones de diseño (columnas opcionales, una relación sin tabla propia). Las formas normales se revisan en el ejercicio 1.3 con el conjunto de dependencias del 1.2.

---

## 1.2 Dependencias funcionales

Una **dependencia funcional** `X → Y` dice que dos filas que coinciden en `X` coinciden también en `Y`: el valor de `X` determina el de `Y` (Elmasri & Navathe, 2016, cap. 14). Es una afirmación sobre **todos** los estados válidos de la tabla, no solo sobre los que hay hoy. Por eso cada dependencia de abajo lleva la regla del negocio que la justifica y no sale de mirar los datos.

Las reglas se citan de cuatro fuentes:

| Fuente | Documento |
| :-- | :-- |
| **E** | [Entrevista con el Cliente](<../practica1/Entrevista.md>) |
| **CE** | [Caso de Estudio](<../practica1/CasoDeEstudio.md>) |
| **DD** | [Diccionario de datos](<../practica3/DiccionarioDeDatos.md>) |
| **M003** | [Migración 003, cobro de los paquetes](<../../sql/migraciones/003-cobro-paquetes.sql>) |

Las claves se nombran como en los apuntes de clase: la **clave candidata** identifica cada fila y es mínima, la **primaria** es la candidata elegida y las demás candidatas son **alternativas**.

El script [`verificaciones/1.2-dependencias.sql`](<../../sql/practica6-8/1.2-dependencias.sql>) revisa que la base poblada no contradiga ninguna dependencia, y su salida está en [`evidencias/1.2-dependencias.txt`](<../../evidencias/practica6-8/1.2-dependencias.txt>). La base `comandas_carga` no tiene la migración `003`, así que las columnas de esa migración solo se justifican con la regla.

### 1. El conjunto F

Las dependencias que salen de la clave primaria se escriben juntas, con todos los atributos que determina la clave. Los atributos generados (los componentes de las fechas y el folio) también son dependencias: el gestor los calcula de otras columnas.

**Evento, organizador y personal**

| # | Dependencia | Regla del negocio |
| :-- | :-- | :-- |
| df1 | `numero_evento → fecha, tipo_evento, numero_asistentes, estado, secuencial_anfitrion` | CE: cada evento tiene «fecha, tipo de evento, … estado del evento». M003: el evento tiene **una** cuenta del anfitrión |
| df2 | `fecha → fecha_dia, fecha_mes, fecha_anio` | Calendario: el día, el mes y el año son partes de la fecha (atributo compuesto, Regla 2) |
| — | `evento_organizador` solo tiene dependencias triviales | CE: el organizador es multivaluado. Un evento tiene varios organizadores y una persona puede organizar varios eventos |
| df3 | `id_usuario → nombre, usuario, fecha_nacimiento, contrasena_hash, rol` | E: «hay mesero, cocina, bar, y cajero/administrador»; la jerarquía es disjunta, así que cada persona tiene un solo rol |
| df4 | `usuario → id_usuario` | DD: `usuario` es el «nombre de acceso al sistema»; con él se entra, así que no puede ser de dos personas |
| df5 | `fecha_nacimiento → fecha_nacimiento_dia, fecha_nacimiento_mes, fecha_nacimiento_anio` | Calendario (Regla 2) |
| df6 | `id_usuario → turno_asignado` (en `mesero`) | DD: «turno en el que trabaja» |
| df7 | `∅ → rol` (en `mesero`, `bar_cocina` y `cajero_admin`) | Jerarquía disjunta: la tabla de un subtipo solo guarda personas de ese rol, así que `rol` vale lo mismo en todas sus filas |
| df8 | `id_usuario → estacion_asignada` (en `bar_cocina`) | E: el personal de preparación trabaja en «cocina» o en «bar». DD: «estación en la que trabaja» |
| df9 | `estacion_asignada → estado` (en `bar_cocina`) | DD: `estado` es la «disponibilidad de la estación», o sea, de la cocina o del bar y no de la persona |
| df10 | `id_usuario → nivel_acceso, caja_asignada` (en `cajero_admin`) | DD: «nivel de acceso: cajero o administrador» y «número de caja que atiende» |

`df7` tiene el lado izquierdo vacío: dice que la columna es constante. Se cumple en cualquier estado válido porque un `CHECK` fija el valor (`rol = 'mesero'`).

**Mesa y cuenta**

| # | Dependencia | Regla del negocio |
| :-- | :-- | :-- |
| df11 | `numero_evento, numero_mesa → id_mesero` | E: «cada mesa tiene su número», la cantidad «varía entre eventos» y «se asignan a cada mesero un grupo de mesas» |
| df12 | `numero_evento, secuencial → numero_mesa, nombre, estado` | E: se cobra «por grupo de invitados», con «2 - 3 cuentas por mesa». DD: `secuencial` es el «número de cuenta dentro del evento» |
| df13 | `numero_evento, numero_mesa, secuencial → folio` | DD: el folio es «evento-mesa-secuencial» |
| df14 | `folio → numero_evento, numero_mesa, secuencial` | CE: la cuenta tiene un «identificador». Las partes del folio van separadas por guiones, así que se pueden leer de vuelta |

**Catálogo: producto, inventario y paquetes**

| # | Dependencia | Regla del negocio |
| :-- | :-- | :-- |
| df15 | `id_producto → nombre, descripcion, categoria, precio, id_producto_principal` | E: cada producto tiene «nombre, precio e ingredientes», una descripción breve y una categoría; las variantes apuntan a su principal |
| df16 | `nombre → id_producto` | E: el producto se pide por su nombre en la carta, y las variantes tienen nombre propio porque tienen «tamaños distintos o preparación distintas» |
| df17 | `id_ingrediente → nombre, unidad_medida, stock_actual, stock_minimo` | E: «queremos saber cuánto queda de cada ingrediente y cuándo hay que resurtir» |
| df18 | `nombre → id_ingrediente` (en `ingrediente`) | E: «el tomate o el hielo se usan en muchos platillos y bebidas»: es un solo ingrediente con un solo stock |
| df19 | `id_producto, id_ingrediente → cantidad_por_porcion` | E: «cada platillo o bebida tiene su receta con las cantidades» |
| df20 | `numero_paquete → monto, detalles` | CE: el paquete tiene un «monto presupuestado» |
| — | `paquete_producto` solo tiene dependencias triviales | CE: «el paquete incluye uno o varios productos», y un producto está en varios paquetes |
| df21 | `numero_evento, numero_paquete, id_producto → cantidad_acordada, modo_cobro` | E: se compara «el consumo real contra lo presupuestado en el paquete del evento». M003: «cada producto acordado tiene un modo de cobro» |

**Operación: comanda, pago y anticipo**

| # | Dependencia | Regla del negocio |
| :-- | :-- | :-- |
| df22 | `id_comanda → fecha_hora, precio_cobrado, estado, detalles, numero_evento, secuencial, id_mesero, id_producto, id_bar_cocina, id_cajero_cancela, tipo_cobro` | CE: «cada comanda hace referencia a un producto», «cada comanda la levanta un solo mesero» y la cuenta «genera varias comandas» |
| df23 | `fecha_hora → fecha_hora_dia, fecha_hora_mes, fecha_hora_anio, fecha_hora_hora` (en `comanda`) | Calendario (Regla 2) |
| df24 | `numero_pago → monto, forma_pago, fecha_hora, numero_evento, secuencial, id_cajero, id_mesero_propina, monto_propina` | E: se registran los pagos con su forma de pago. CE: «una cuenta puede recibir uno o varios pagos» |
| df25 | `fecha_hora → fecha_hora_dia, fecha_hora_mes, fecha_hora_anio, fecha_hora_hora` (en `pago`) | Calendario (Regla 2) |
| df26 | `id_anticipo → monto, fecha, numero_evento` | E: el salón maneja «anticipos o depósitos antes del evento». CE: «un evento puede tener uno o varios anticipos» |
| df27 | `fecha → fecha_dia, fecha_mes, fecha_anio` (en `anticipo`) | Calendario (Regla 2) |

#### Lo que dicen los datos

Ninguna dependencia de F tiene violaciones en la base, con una excepción: `df9`.

| `estacion_asignada` | `estado` | Personas |
| :-- | :-- | --: |
| bar | desocupado | 14 |
| bar | ocupado | 6 |
| cocina | desocupado | 13 |
| cocina | ocupado | 12 |

Las dos estaciones aparecen a la vez ocupadas y desocupadas. Los datos usan `estado` como disponibilidad de **cada persona**, mientras que la regla del diccionario la define como disponibilidad de la **estación**. Es la anomalía que el 1.1 señaló en la pauta 1, y se resuelve en el 1.3.

#### Reglas que no son dependencias

Las cinco relaciones siguientes **se cumplen en todos los datos** y aun así no son dependencias, porque una regla del negocio permite un estado válido que las rompe. Si F se dedujera de los datos, las cinco habrían entrado por error.

| No es dependencia | Lo que dicen los datos | Regla que la descarta |
| :-- | :-- | :-- |
| `fecha → numero_evento` | Ninguna fecha tiene dos eventos (240 eventos en 240 fechas) | E: «se **suele** atender un único evento a la vez»: suele, no siempre |
| `numero_evento, secuencial → id_mesero` (en `comanda`) | Ninguna cuenta tiene comandas de dos meseros | CE: «una mesa puede ser atendida por más de un mesero», y E pide saber «qué mesero hizo qué orden» |
| `id_producto → precio_cobrado` | Ningún producto se cobró a dos precios | E: los precios «tienen tendencia a cambiar por temporada», y la comanda guarda el que se cobró |
| `numero_evento, id_producto → cantidad_acordada` (en `acuerdo`) | Ningún producto viene en dos paquetes del mismo evento | M003: «si el mismo producto viene en dos paquetes del evento, se suman»; cada paquete tiene su cantidad y su modo |
| `numero_evento, numero_mesa, nombre → secuencial` (en `cuenta`) | Ninguna mesa repite un nombre de cuenta | El índice `ux_cuenta_nombre_abierta` solo lo prohíbe entre las cuentas **abiertas**: una cuenta cerrada puede llamarse igual que otra |

### 2. Cierres y claves candidatas

El **cierre** `X⁺` es el conjunto de todos los atributos que `X` determina. Se calcula así: se empieza con `X⁺ = X`, y mientras haya una dependencia `A → B` con `A ⊆ X⁺`, se agrega `B`. `X` es superclave si `X⁺` tiene todos los atributos de la tabla, y es clave candidata si además ningún subconjunto propio de `X` lo logra.

Para no probar todas las combinaciones se usa una observación: un atributo que **no aparece a la derecha** de ninguna dependencia solo se obtiene si ya está en `X`, así que está en todas las claves.

**Las tablas con más de una clave candidata**

`usuario`. Ningún atributo queda fuera de los lados derechos (`id_usuario` está a la derecha de `df4` y `usuario` a la de `df3`), así que se prueba con cada atributo:

1. `id_usuario⁺`: se empieza con `{id_usuario}`. Por `df3` entran `nombre, usuario, fecha_nacimiento, contrasena_hash, rol`, y por `df5` entran el día, el mes y el año. Tiene los 9 atributos.
2. `usuario⁺`: se empieza con `{usuario}`. Por `df4` entra `id_usuario`, y desde ahí sigue igual que el paso 1. Tiene los 9 atributos.
3. `nombre⁺ = {nombre}` y `fecha_nacimiento⁺ = {fecha_nacimiento, día, mes, año}`: no llegan a todo.

Las claves candidatas son `{id_usuario}` (primaria) y `{usuario}` (alternativa, `uq_usuario_usuario`).

`cuenta`. Los seis atributos son `numero_evento, secuencial, numero_mesa, nombre, folio, estado`.

1. `{numero_evento, secuencial}⁺`: por `df12` entran `numero_mesa, nombre, estado`; ya están las tres partes del folio, y por `df13` entra `folio`. Tiene los 6.
2. `folio⁺`: por `df14` entran `numero_evento, numero_mesa, secuencial`, y desde ahí `df12` agrega `nombre, estado`. Tiene los 6.
3. `{numero_evento}⁺ = {numero_evento}` y `{secuencial}⁺ = {secuencial}`: ninguno solo es superclave, así que `{numero_evento, secuencial}` es mínima.

Las claves candidatas son `{numero_evento, secuencial}` (primaria) y `{folio}`. `folio` es una clave alternativa que el esquema no declara como `UNIQUE`: no hace falta, porque es generada y el gestor la deriva de la primaria.

`producto` e `ingrediente` tienen el mismo patrón que `usuario`: `id⁺` y `nombre⁺` tienen todos los atributos, así que `nombre` es la clave alternativa (`uq_producto_nombre`, `uq_ingrediente_nombre`).

**Las tablas con una sola clave candidata**

| Tabla | Atributos que no están a la derecha | Cierre de esos atributos | Clave candidata |
| :-- | :-- | :-- | :-- |
| `evento` | `numero_evento` | `df1` y luego `df2`: los 9 atributos | `{numero_evento}` |
| `evento_organizador` | los 2 | ya son todos | `{numero_evento, organizador}` |
| `mesero` | `id_usuario` | `df6` y `df7`: los 3 | `{id_usuario}` |
| `bar_cocina` | `id_usuario` | `df8`, luego `df9` y `df7`: los 4 | `{id_usuario}` |
| `cajero_admin` | `id_usuario` | `df10` y `df7`: los 4 | `{id_usuario}` |
| `mesa` | `numero_evento, numero_mesa` | `df11`: los 3 | `{numero_evento, numero_mesa}` |
| `receta` | `id_producto, id_ingrediente` | `df19`: los 3 | `{id_producto, id_ingrediente}` |
| `paquete` | `numero_paquete` | `df20`: los 3 | `{numero_paquete}` |
| `paquete_producto` | los 2 | ya son todos | `{numero_paquete, id_producto}` |
| `acuerdo` | `numero_evento, numero_paquete, id_producto` | `df21`: los 5 | `{numero_evento, numero_paquete, id_producto}` |
| `comanda` | `id_comanda` | `df22` y luego `df23`: los 16 | `{id_comanda}` |
| `pago` | `numero_pago` | `df24` y luego `df25`: los 13 | `{numero_pago}` |
| `anticipo` | `id_anticipo` | `df26` y luego `df27`: los 7 | `{id_anticipo}` |

En estas tablas los atributos que no están a la derecha ya forman una superclave, y cualquier clave tiene que contenerlos, así que esa es la única candidata.

### 3. Conjunto mínimo

Un conjunto mínimo de `F` es equivalente a `F` y cumple tres condiciones: cada lado derecho tiene un solo atributo, ningún lado izquierdo tiene atributos sobrantes y ninguna dependencia se deduce de las demás.

**Paso 1. Lados derechos simples.** Cada dependencia se parte en una por atributo, con la regla de descomposición (`X → AB` implica `X → A` y `X → B`). Por ejemplo, `df14` se vuelve tres:

```text
df14a  folio → numero_evento
df14b  folio → numero_mesa
df14c  folio → secuencial
```

**Paso 2. Atributos sobrantes del lado izquierdo.** Solo hay que revisar las dependencias con más de un atributo a la izquierda. Un atributo `B` de `X → A` sobra si `(X − B)⁺` ya contiene `A`.

| Dependencia | Prueba | ¿Sobra? |
| :-- | :-- | :-- |
| `numero_evento, numero_mesa → id_mesero` | `{numero_evento}⁺` y `{numero_mesa}⁺` no tienen `id_mesero` | No |
| `numero_evento, secuencial → numero_mesa` (y `nombre`, `estado`) | `{numero_evento}⁺` y `{secuencial}⁺` no los tienen | No |
| `numero_evento, numero_mesa, secuencial → folio` | `{numero_evento, secuencial}⁺` tiene `numero_mesa` por `df12`, y con él `folio` | **Sí, sobra `numero_mesa`** |
| `id_producto, id_ingrediente → cantidad_por_porcion` | ninguno de los dos solo determina la cantidad | No |
| `numero_evento, numero_paquete, id_producto → cantidad_acordada` (y `modo_cobro`) | ningún par la determina; el par `(numero_evento, id_producto)` se descartó arriba con M003 | No |

`df13` queda como `numero_evento, secuencial → folio`. La regla del diccionario dice que el folio se **escribe** con la mesa, pero la mesa ya depende de la cuenta, así que no hace falta para determinarlo.

**Paso 3. Dependencias redundantes.** Una dependencia `X → A` es redundante si, quitándola, `X⁺` calculado con las demás todavía contiene `A`.

| Dependencia | Cierre sin ella | ¿Redundante? |
| :-- | :-- | :-- |
| `folio → numero_mesa` (`df14b`) | `folio⁺`: por `df14a` y `df14c` entran `numero_evento` y `secuencial`, y por `df12` entra `numero_mesa` | **Sí, se quita** |
| `numero_evento, secuencial → folio` | sin ella, `{numero_evento, secuencial}⁺` no tiene `folio` | No |
| `id_usuario → usuario` y `usuario → id_usuario` | cada una es la única forma de llegar a su lado derecho | No |
| las demás | cada atributo derecho solo aparece en esa dependencia | No |

**Resultado.** El conjunto mínimo es igual a `F` con los lados derechos partidos, salvo en `cuenta`, donde queda:

```text
numero_evento, secuencial → numero_mesa
numero_evento, secuencial → nombre
numero_evento, secuencial → estado
numero_evento, secuencial → folio
folio → numero_evento
folio → secuencial
```

### 4. Comparación con otro equipo

> **Pendiente.** Falta intercambiar `F` con un equipo que conozca el dominio y demostrar si los dos conjuntos son equivalentes: cada dependencia de uno debe deducirse del otro (`F⁺ = G⁺`).

---

## 1.3 Formas normales

El esquema está en 3FN y FNBC salvo en tres puntos. Uno es una falla real, `bar_cocina`, y la migración 004 la corrige. Los otros dos son redundancias que se conservan a propósito: las columnas generadas de las fechas y la columna `rol` de los subtipos. Ninguno de los dos admite anomalías.

### 1. Las definiciones

**Primera forma normal (1FN).** Se usan los criterios de los apuntes de clase. Una tabla está en 1FN si:

1. Todos sus atributos contienen solo valores atómicos.
2. Cada columna contiene valores de un solo tipo.
3. Cada fila es única y se identifica con una clave primaria.
4. No hay grupos repetidos ni arreglos en ninguna fila.

**Atributo primo.** Es el que forma parte de alguna clave candidata. Las demás formas normales se escriben con esta idea (Elmasri & Navathe, 2016, cap. 14):

- **2FN.** Está en 1FN, y ningún atributo no primo depende de una **parte** de una clave candidata (no hay dependencias parciales).
- **3FN.** Para toda dependencia no trivial `X → A`, `X` es superclave o `A` es primo. Así se prohíben las dependencias transitivas: `clave → X → A` con `X` que no es clave.
- **FNBC.** Para toda dependencia no trivial `X → A`, `X` es superclave. Es la 3FN sin la excepción del atributo primo.

### 2. La forma normal de cada tabla

**1FN: las 17 tablas de la Práctica 3 cumplen.** Se revisaron contra las cuatro reglas de los apuntes:

| Regla | Cómo la cumple el esquema |
| :-- | :-- |
| 1. Valores atómicos | Los atributos multivaluados del modelo ya salieron a su tabla en la Práctica 3, como en el ejemplo de los libros y sus autores. Los organizadores están en `evento_organizador` y los ingredientes en `receta`. Las fechas se guardan en una sola columna `DATE` o `TIMESTAMPTZ`, no como texto |
| 2. Un tipo por columna | Cada columna tiene su tipo declarado, y los dominios de la migración 001 (`dinero`, `cantidad`) lo refuerzan |
| 3. Nombres únicos de columnas | PostgreSQL no admite dos columnas con el mismo nombre en una tabla |
| 4. El orden de las filas no importa | Ninguna consulta depende del orden físico. Las secuencias, como `cuenta.secuencial`, son datos, no el orden de las filas |

El único valor que podría parecer compuesto es `cuenta.folio` (`58-3-12`). Es un identificador, como una CURP: se usa entero, y sus partes también están guardadas en sus propias columnas.

**2FN: las 17 tablas de la Práctica 3 cumplen.** Solo puede fallar una tabla con una clave candidata de varias columnas:

| Tabla | Clave | Atributos no primos | ¿Alguno depende de una parte? |
| :-- | :-- | :-- | :-- |
| `evento_organizador` | `(numero_evento, organizador)` | ninguno | No hay nada que revisar |
| `paquete_producto` | `(numero_paquete, id_producto)` | ninguno | No hay nada que revisar |
| `mesa` | `(numero_evento, numero_mesa)` | `id_mesero` | No: el número de mesa se repite en cada evento |
| `cuenta` | `(numero_evento, secuencial)` y `folio` | `numero_mesa`, `nombre`, `estado` | No: `secuencial` numera las cuentas de **un** evento |
| `receta` | `(id_producto, id_ingrediente)` | `cantidad_por_porcion` | No: la cantidad es de la pareja |
| `acuerdo` | `(numero_evento, numero_paquete, id_producto)` | `cantidad_acordada`, `modo_cobro` | No: M003 descarta `numero_evento, id_producto → cantidad_acordada` |

`acuerdo` es el caso que más se acerca. Si la regla dijera que cada producto tiene una sola cantidad por evento, `cantidad_acordada` dependería de una parte de la clave y la tabla no estaría en 2FN. La migración 003 dice lo contrario: el mismo producto puede venir en dos paquetes del evento, cada uno con su cantidad.

**3FN y FNBC.** Las dependencias de F cuyo lado izquierdo no es superclave son estas:

| Dependencia | Tabla | ¿Qué rompe? | Qué se hace |
| :-- | :-- | :-- | :-- |
| `df9` `estacion_asignada → estado` | `bar_cocina` | 3FN: transitiva por `id_usuario → estacion_asignada → estado` | **Se descompone** (migración 004) |
| `df2`, `df5`, `df23`, `df25` y `df27`: `fecha → día, mes, año` | `evento`, `usuario`, `comanda`, `pago`, `anticipo` | 3FN: transitiva por `clave → fecha → día` | Se conserva: columnas generadas |
| `df7` `∅ → rol` | `mesero`, `bar_cocina`, `cajero_admin` | 3FN: `∅` no es superclave y `rol` no es primo | Se conserva: columna fija por `CHECK` |

Las demás dependencias tienen a la izquierda una clave candidata. En `cuenta`, `folio → numero_evento` cumple porque `folio` es clave, y lo mismo pasa con `usuario → id_usuario`, `nombre → id_producto` y `nombre → id_ingrediente`.

No hay ninguna tabla en 3FN que no esté en FNBC. Ese caso solo aparece cuando dos claves candidatas comparten atributos y una parte de una determina una parte de la otra. Las cuatro tablas con dos claves candidatas (`usuario`, `producto`, `ingrediente` y `cuenta`) tienen claves que no comparten columnas: en `cuenta` son `(numero_evento, secuencial)` y `folio`.

#### Por qué se conservan las columnas generadas

Los componentes de las fechas vienen de la Regla 2 de la transformación (atributo compuesto: una columna por componente). En sentido estricto son transitivos. La descomposición en 3FN sería una tabla `calendario (fecha, dia, mes, anio)` reunida con cada tabla que tiene una fecha. No se hace porque:

- Son `GENERATED ALWAYS … STORED`: el gestor las calcula al insertar y al actualizar, y no se pueden escribir. Las tres anomalías desaparecen: no se pueden contradecir con `fecha`, no se repite nada a mano y no se pierde nada al borrar.
- La tabla `calendario` tendría que contener cada fecha usada antes de poder registrar un evento, una comanda o un pago, y agregaría una reunión a todos los reportes por año o por mes.

Es una desnormalización controlada. El ejercicio 1.4 trata cuándo conviene.

#### Por qué se conserva `rol` en los subtipos

`rol` vale siempre lo mismo en cada subtipo (`'mesero'` en `mesero`). Está ahí para la clave foránea compuesta `(id_usuario, rol) → usuario`, que impide que una persona esté en dos subtipos, como pide la jerarquía disjunta. Si se quitara, esa garantía tendría que pasar a un disparador. No admite anomalías porque un `CHECK` fija su valor y el `DEFAULT` lo llena.

### 3. La descomposición de `bar_cocina`

La tabla y sus dependencias, del 1.2:

```text
bar_cocina (id_usuario, rol, estado, estacion_asignada)

df8  id_usuario        → estacion_asignada
df9  estacion_asignada → estado
df7  ∅                 → rol
```

Se elimina `df9` de la tabla: el atributo `estado` sale junto con su determinante a una relación nueva.

```text
R1 = bar_cocina (id_usuario, rol, estacion_asignada)     F1 = { id_usuario → estacion_asignada,  ∅ → rol }
R2 = estacion   (estacion, estado)                       F2 = { estacion → estado }
```

`estacion_asignada` de R1 es clave foránea hacia `estacion` de R2.

**Reunión sin pérdida.** La prueba de los atributos comunes pide que `R1 ∩ R2` determine a una de las dos relaciones:

- `R1 ∩ R2 = {estacion}`.
- `{estacion}⁺` en R2 es `{estacion, estado}`, o sea, todo R2.
- Por lo tanto `R1 ∩ R2 → R2`, y `R1 ⋈ R2` devuelve exactamente las filas de la tabla original.

En la base poblada, `bar_cocina ⋈ estacion` da 45 filas, las mismas 45 personas que había antes ([evidencia](<../../evidencias/practica6-8/1.3-migracion-004.txt>)).

**Preservación de dependencias.** Hay que mostrar que `(F1 ∪ F2)⁺ = F⁺`:

- `F1 ∪ F2 = { id_usuario → estacion_asignada, ∅ → rol, estacion → estado }`. Son `df8`, `df7` y `df9`, cada una dentro de una sola tabla.
- Es el mismo conjunto mínimo que tenía `bar_cocina`, así que los dos generan el mismo cierre.
- `id_usuario → estado` no se pierde: se deduce por transitividad, pasando por `estacion`.

**FNBC.** En R1 el único lado izquierdo no vacío es `id_usuario`, su clave, y `∅ → rol` se conserva como ya se explicó. En R2 el único lado izquierdo es `estacion`, su clave. Las dos quedan en FNBC.

**Qué gana el esquema.**

- **Actualización.** Hoy, para decir que la cocina está ocupada hay que cambiar 25 filas, y si una se queda sin cambiar, la cocina queda ocupada y desocupada a la vez. Con la descomposición es una sola fila. La Práctica 5 tropezó con esto: su `UPDATE` sobre `bar_cocina.estado` calculó un estado por persona aunque la columna decía ser de la estación.
- **Inserción.** Ya se puede registrar el estado de una estación que todavía no tiene personal.
- **Borrado.** Dar de baja a la última persona de la estación ya no borra su estado.

### 4. La migración 004

[`sql/migraciones/004-estacion.sql`](<../../sql/migraciones/004-estacion.sql>) hace la descomposición sobre la base poblada, en una sola transacción:

1. Crea `estacion (estacion, estado)` con sus `CHECK`.
2. Mueve los renglones con `INSERT … SELECT` desde `bar_cocina`: una fila por estación. No se vuelven a cargar.
3. Agrega la clave foránea `fk_bar_cocina_estacion` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`).
4. Revisa que toda persona tenga su estación y, si no, revierte todo.
5. Quita `bar_cocina.estado` y da los permisos de la tabla nueva.

Los datos de la Práctica 4 traen un estado por persona, y dentro de cada estación se contradicen (ver el 1.2). Para quedarse con uno se aplica la regla de la disponibilidad: **la estación está desocupada si al menos una persona de ella está desocupada**, porque todavía puede recibir otra comanda, y ocupada solo si todas lo están. El estado por persona se pierde, y no es un error: según el diccionario, ese dato nunca fue de la persona.

**Resultado sobre la base poblada.** Se aplicó a `comandas_normalizada`, una copia de `comandas_carga`; la original no se tocó. La salida completa está en [`evidencias/1.3-migracion-004.txt`](<../../evidencias/practica6-8/1.3-migracion-004.txt>) y el script que la produce es [`verificaciones/1.3-estacion.sql`](<../../sql/practica6-8/1.3-estacion.sql>).

| | Antes | Después |
| :-- | :-- | :-- |
| Columnas de `bar_cocina` | `id_usuario, rol, estado, estacion_asignada` | `id_usuario, rol, estacion_asignada` |
| Personas en `bar_cocina` | 45 (20 en bar y 25 en cocina) | 45 (20 en bar y 25 en cocina) |
| Estado del bar | 6 personas ocupadas y 14 desocupadas | `desocupado` |
| Estado de la cocina | 12 personas ocupadas y 13 desocupadas | `desocupado` |
| Filas de `bar_cocina ⋈ estacion` | — | 45 |
| Comandas preparadas que apuntan a una persona | 36,906 | 36,906 |

**La migración funciona en los dos órdenes en que se arma la base:**

- **Después de la carga**, como pide la práctica: la base poblada de arriba.
- **Antes de la carga**, como hacen `make -C sql pruebas`, `poblar.sh` y la demo de lilyth, que aplican todas las migraciones y luego cargan.
  - Con la base vacía crea las dos estaciones desocupadas.
  - `poblar.sql` ya no inserta `estado` en `bar_cocina`, porque solo copia las columnas que existen, y le pone su estado a cada estación con la misma regla.
  - `make -C sql pruebas` pasó completo con las migraciones 001 a 004 y 099.
  - Una carga completa de prueba en una base desechable confirmó los 61,809 renglones sin rechazos y dejó las mismas dos estaciones. Después se borró esa base.

Además se ajustó `099-permisos.sql`: si la tabla `estacion` existe, le da a `comandas_app` permiso para actualizar su estado.
