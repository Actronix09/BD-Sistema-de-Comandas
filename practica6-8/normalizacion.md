# Normalización del Sistema de Comandas

Prácticas 6, 7 y 8 · Bases de Datos (3CV4)

Revisión del esquema de la Práctica 3 ([`sql/esquema.sql`](<../sql/esquema.sql>)) con las migraciones `001` a `003` ([`sql/migraciones/`](<../sql/migraciones>)). Las reglas del negocio salen de la [Entrevista con el Cliente](<../docs/practica1/Entrevista.md>) y del [Caso de Estudio](<../docs/practica1/CasoDeEstudio.md>).

Los números de este documento los devolvió la base poblada de la Práctica 4 (`comandas_carga`). El script que los obtiene es [`verificaciones/1.1-pautas.sql`](<verificaciones/1.1-pautas.sql>) y su salida está en [`evidencias/1.1-pautas.txt`](<evidencias/1.1-pautas.txt>).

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
