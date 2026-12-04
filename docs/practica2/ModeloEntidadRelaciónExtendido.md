# Modelo Entidad-Relación Extendido del Sistema de Comandas

Práctica 2 · Bases de Datos (3CV4)

Partimos del modelo entidad-relación de la Práctica 1 y lo extendimos para expresar reglas que el cliente mencionó en la entrevista y que el E-R básico no alcanzaba a decir.

---

**Cliente:** Salón de eventos, sistema de comandas

**Contenido:** Requisitos ampliados, entidades y atributos revisados, tabla de relaciones con cardinalidades `(mín,máx)`, inventario de ingredientes con recetas, entidades débiles, jerarquía de Usuario y restricciones del modelo.

---

## El problema

Un salón de eventos lleva sus comandas en papel. Los meseros levantan los pedidos y los entregan al responsable en caja, que los reenvía a cocina o a bar. Se atiende un evento a la vez, con alrededor de 20 mesas, 2 o 3 cuentas por mesa y de 1 a 3 pedidos por cuenta. Se manejan anticipos, paquetes contratados y consumo extra a la carta. La entrevista completa está en [Entrevista con el Cliente](<../practica1/Entrevista.md>).

El problema es el mismo de la Práctica 1: digitalizar el flujo de comandas, cuentas y cobros. Lo que cambia son las herramientas. El E-R básico nos obligaba a aplanar o dejar fuera varias reglas, y el extendido permite expresarlas:

| Regla del negocio | En el E-R básico | En el EER |
| :-- | :-- | :-- |
| Los números de mesa y los folios de cuenta se reinician en cada evento | Mesa y Cuenta con clave propia, como si existieran por su cuenta | Entidades débiles con dependencia de identificación |
| Mesero, cocina/bar y cajero guardan datos distintos y hacen cosas distintas | Un solo atributo `Rol` dentro de Usuario | Jerarquía de especialización, con atributos y relaciones propias por subtipo |
| Ninguna mesa se queda sin mesero, pero un mesero puede no traer mesas | Solo `1:N`, sin decir qué es obligatorio | Cardinalidades con mínimo y máximo `(mín,máx)` |
| Lo acordado de cada producto cambia de un evento a otro, aunque sea el mismo paquete | Solo se podía decir qué trae el paquete en general | Relación ternaria *Acuerda*, con `Cantidad acordada` |
| Un evento puede tener varios organizadores | Un solo valor por campo | Atributo multivaluado |
| Cada producto tiene una receta y hay que saber cuánto queda de cada ingrediente | `Ingredientes` como un campo de Producto | Entidad *Ingrediente* con su stock y relación muchos a muchos *Receta* con `Cantidad por porción` |
| La fecha y la hora se consultan por día, mes y año por separado | Campos sueltos | Atributos compuestos |

El modelo del que partimos es el de la práctica anterior:

![Diagrama Entidad-Relación de la Práctica 1](<../../modelo/diagrama-er.svg>)

---

## Reconsideración de requisitos

### Notación

En el diagrama cada marca tiene su color. Aquí la escribimos como etiqueta entre paréntesis: `(entidad débil)`, `(PK)` clave primaria, `(AK)` clave alternativa, `(clave parcial)`, `(derivado)`, `(multivaluado)`, `(opcional)` y `(identificadora)` para las relaciones identificadoras.

### Entidades y atributos

- **Evento:**
  - Número de evento `(PK)`
  - Organizador/cliente `(multivaluado)`
  - Fecha
    - Día
    - Mes
    - Año
  - Tipo de evento
  - Número de asistentes
  - Número de mesas `(derivado)`
  - Estado del evento
- **Mesa:** `(entidad débil)`
  - Número de mesa `(clave parcial)`
- **Cuenta:** `(entidad débil)`
  - Secuencial `(clave parcial)`
  - Nombre (alias de la cuenta)
  - Folio ([#Evento]-[#Mesa]-[#Secuencial]) `(derivado)`
  - Estado (abierta/cerrada)
  - Total acumulado `(derivado)`
  - Saldo `(derivado)`
- **Usuario:**
  - ID `(PK)`
  - Nombre
  - Usuario `(AK)`
  - Fecha de nacimiento
    - Día
    - Mes
    - Año
  - Edad `(derivado)`
  - Contraseña
  - **Mesero:**
    - Propinas acumuladas `(derivado)`
    - Turno asignado
  - **Bar/Cocina:**
    - Estado (ocupado/desocupado)
    - Estación asignada
  - **Cajero/Administrador:**
    - Nivel de acceso
    - Caja asignada
- **Producto:**
  - ID `(PK)`
  - Nombre
  - Descripción `(opcional)`
  - Categoría
  - Precio
  - Disponible `(derivado)`
- **Ingrediente:**
  - ID `(PK)`
  - Nombre `(AK)`
  - Unidad de medida
  - Stock actual
  - Stock mínimo
- **Comanda:**
  - ID `(PK)`
  - Time Stamp
    - Día
    - Mes
    - Año
    - Hora
  - Precio cobrado
  - Estado (pendiente/en preparación/lista/entregada/cancelada)
  - Detalles `(opcional)`
  - Precio `(derivado)`
- **Pago:**
  - Número de pago `(PK)`
  - Monto
  - Forma de pago
  - Time Stamp
    - Día
    - Mes
    - Año
    - Hora
- **Anticipo:**
  - ID `(PK)`
  - Monto
  - Fecha
    - Día
    - Mes
    - Año
- **Paquete:**
  - Número de paquete `(PK)`
  - Monto
  - Detalles

---

## Relaciones

| Relación | Acción | Descripción | Cardinalidad |
| :-- | :-- | :-- | :-- |
| **Mesa - Mesero** | *Atiende* | Un mesero atiende una o varias mesas; una mesa es atendida por un mesero. | (1,1):(0,N) |
| **Mesa - Cuenta** | *Tiene* | Una mesa puede tener varias cuentas (grupos de invitados). Solo dice en qué mesa se abrió la cuenta; su identidad la da el evento. | (0,N):(1,1) |
| **Cuenta - Comanda** | *Genera* | Una cuenta genera varias comandas (rondas) durante el evento. | (0,N):(1,1) |
| **Mesero - Comanda** | *Levanta* | Un mesero levanta varias comandas; cada comanda la levanta un solo mesero. | (0,N):(1,1) |
| **Comanda - Producto** | *Referencia* | Cada comanda hace referencia a un producto. | (1,1):(0,N) |
| **Cuenta - Pago** | *Recibe* | Una cuenta puede recibir uno o varios pagos. | (0,N):(1,1) |
| **Evento - Anticipo** | *Recibe* | Un evento puede tener uno o varios anticipos. | (0,N):(1,1) |
| **Paquete - Producto** | *Incluye* | Contenido base del paquete en el catálogo, sin cantidades. Un paquete incluye uno o varios productos, y un producto puede estar en varios paquetes. No es una lista cerrada: lo que se pacta en cada evento va en *Acuerda*. | (1,N):(0,N) |
| **Producto - Ingrediente** | *Receta* | Qué ingredientes lleva cada producto y cuánto de cada uno. Todo producto lleva al menos uno (una bebida embotellada es su propio ingrediente); un ingrediente puede estar en inventario sin usarse todavía, o usarse en muchos productos. | (1,N):(0,N) |
| **Producto - Producto** | *Variante* | Un producto principal puede o no tener variantes; una variante no tiene más variantes ni más de un producto principal. | (0,N):(0,1)<br>Principal / Variante |
| **Cajero / Administrador - Pago** | *Maneja* | Un cajero maneja múltiples pagos; un pago solo es manejado por un cajero. | (0,N):(1,1) |
| **Mesero - Pago** | *Recibe Propina* | Un mesero recibe una propina a partir de un pago, y puede recibir múltiples propinas. | (0,N):(0,1) |
| **Cocina / Bar - Comanda** | *Prepara* | Una estación prepara de cero a muchas comandas; una comanda la prepara una sola estación, o ninguna si está pendiente o se canceló. | (0,N):(0,1) |
| **Evento - Paquete - Producto** | *Acuerda* | Cuánto se acordó de cada producto, de cada paquete, para un evento concreto. Permite comparar el consumo real contra lo presupuestado. Un mismo producto puede venir de dos paquetes con cantidades distintas. | Evento (0,N)<br>Paquete (0,N)<br>Producto (0,N) |
| **Cajero / Administrador - Comanda** | *Cancela* | Un administrador puede cancelar múltiples comandas; una comanda puede ser o no cancelada por un administrador. | (0,N):(0,1) |
| **Mesa - Evento** | *Pertenece* `(identificadora)` | Cada mesa tiene un evento, y cada evento tiene múltiples mesas. | (1,1):(1,N) |
| **Evento - Cuenta** | *Abre* `(identificadora)` | Cada cuenta se abre dentro de un evento y de ahí saca su identidad; un evento puede no tener cuentas todavía, o tener varias. | (0,N):(1,1) |

### Por qué *Acuerda* es ternaria y *Prepara* no

Una relación entre tres entidades se justifica solo si el trío no se puede reconstruir a partir de los pares.

- *Acuerda* sí la necesita: si el evento 17 contrata dos paquetes y los dos incluyen refresco, saber el evento y el producto no dice cuántos refrescos van por cada paquete.
- *Prepara* no: cada comanda apunta a un solo producto, que se obtiene navegando hasta ella. Meterlo en la relación no agregaba información.

### Por qué Ingrediente es entidad y no atributo

En la Práctica 1 `Ingredientes` era un atributo de Producto, y la primera versión de este modelo lo dejó multivaluado. Alcanza para listar qué lleva un platillo, pero no para el inventario que pidió el cliente:

- Un atributo multivaluado guarda valores sueltos y el ingrediente necesita datos propios (`Stock actual`, `Stock mínimo`, `Unidad de medida`).
- El mismo ingrediente va en muchos productos. Como atributo, "hielo" se repetiría en cada bebida y no habría un solo stock del cual descontar.
- `Cantidad por porción` es de la pareja producto-ingrediente, así que va en la relación.

Tampoco es derivado, porque la receta es un dato que alguien captura. Lo que sí sale derivado es `Disponible` de Producto: está disponible si todos los ingredientes de su receta alcanzan para una porción. Las variantes no necesitan nada extra, cada una es un Producto con su propia receta (el refresco de dieta usa refresco light).

### Atributos de relación

Son datos que no pertenecen a ninguna entidad de la relación sino a la relación misma; en Chen se dibujan como óvalos colgados del rombo.

| Relación | Atributo | Por qué va ahí |
| :-- | :-- | :-- |
| *Evento-Acuerda-Paquete-Producto* | `Cantidad acordada` | Solo tiene sentido con los tres juntos. Es la base del reporte de presupuestado contra real |
| *Producto-Receta-Ingrediente* | `Cantidad por porción` | El mismo hielo va en cantidades distintas en cada bebida: es de la pareja. Con ella se descuenta el stock al preparar una comanda |
| *Mesero-Recibe Propina-Pago* | `Monto de propina` | No es el `Monto` del pago (lo que pagó el cliente): es lo que le tocó al mesero de ese cobro. Se registra al cerrar la cuenta y el cajero lo verifica. De aquí se calcula `Propinas acumuladas` |

---

## Restricciones

### Cardinalidades y su regla de negocio

| Relación | Cardinalidad | Regla |
| :-- | :-- | :-- |
| Mesa-Pertenece-Evento | (1,1):(1,N) | Cada mesa es de un solo evento, y cada evento tiene al menos una mesa. Las mesas se ponen según cuánta gente va y se numeran al montar el salón |
| Mesa-Atiende-Mesero | (1,1):(0,N) | Cada mesa la atiende un solo mesero; un mesero puede traer de cero a muchas mesas |
| Cuenta-Recibe-Pago | (0,N):(1,1) | Se cobra por grupo de invitados (2 o 3 cuentas por mesa). Una cuenta puede no tener pagos todavía, o varios si la dividen; cada pago es de una sola cuenta |

### Entidades débiles y de qué dependen

| Entidad débil | Depende de | Relación que la identifica | Tipo de dependencia | Clave parcial | Clave completa |
| :-- | :-- | :-- | :-- | :-- | :-- |
| **Mesa** | Evento | *Mesa-Pertenece-Evento* | Identificación | Número de mesa | (Número de evento, Número de mesa) |
| **Cuenta** | Evento | *Evento-Abre-Cuenta* | Identificación | Secuencial | (Número de evento, Secuencial) |

### Jerarquía de Usuario

**Usuario → {Mesero, Bar/Cocina, Cajero/Administrador}**

| Restricción | Valor |
| :-- | :-- |
| Disyunción | Disjunta |
| Completitud | Total |

El razonamiento de cada valor está en la [Justificación](#justificación).

### Lo que el diagrama no puede mostrar

- Cuántas mesas caben en el salón como máximo.
- Que el `Total acumulado` de una cuenta tiene que dar lo mismo que la suma de sus comandas.
- Que solo el cajero/administrador puede cancelar comandas.
- Que el rol que guardamos es el de ahora, no el historial: si un mesero se pasa a caja, lo que ya registró se queda a su nombre.
- Que el `Precio cobrado` de una comanda se copia del producto al levantarla y ya no cambia, aunque después suba el precio del catálogo.
- Que la propina siempre la verifica el cajero antes de quedar registrada.
- Que al preparar una comanda se descuenta del `Stock actual` de cada ingrediente la `Cantidad por porción` de la receta, y que el stock nunca queda negativo.
- Que un producto deja de estar `Disponible` en cuanto un ingrediente ya no alcanza para una porción.
- Que el contenido de catálogo de un paquete es una base y no una lista cerrada: en un evento se pueden acordar productos que el paquete no traía, o cantidades distintas. El diagrama no puede obligar a que lo acordado salga del catálogo, justo porque no debe.

---

## Conceptos del modelo extendido que el caso no necesita

Dejar dicho por qué no los usamos también es parte del análisis.

**Categoría o unión.** Es un tipo cuyos miembros salen de la unión de varios tipos de entidad: `PROPIETARIO ⊆ PERSONA ∪ EMPRESA`. No tiene que ver con el atributo `Categoría` de Producto, que es solo una etiqueta (alimentos, bebidas, dulcería). No identificamos ninguna: cada entidad viene de un solo tipo. Lo más parecido sería juntar Anticipo y Pago en un "ingreso del evento", pero los dos ya se relacionan directo con Evento y con Cuenta, y unirlos solo sumaría un nivel de indirección.

**Agregación.** Sirve para relacionar una relación completa con una tercera entidad. El único caso que la pediría, que la estación prepare el producto de la comanda, ya lo resuelve la binaria *Prepara*, porque la comanda apunta a un solo producto.

**Caracterización.** No la ocupamos. Conviene confirmar con el profesor la definición exacta que usa, porque no aparece igual en todas las bibliografías.

---

## Modelo en notación de Peter Chen

![Diagrama entidad-relación extendido en notación de Peter Chen](<../../modelo/diagrama-eer-chen.svg>)

---

## Justificación

### Por qué las entidades débiles no pueden existir solas

Mesa y Cuenta dependen de Evento por identificación, una dependencia más fuerte que la de existencia. El número de mesa se decide al montar el salón y cambia según cuánta gente va a cada evento, así que la mesa 3 del evento 17 y la mesa 3 del evento 22 no tienen nada que ver. Con la cuenta pasa igual: el secuencial se reinicia en cada evento y "la cuenta 10" no identifica nada sin decir de qué evento hablamos.

Por eso la clave parcial no alcanza y se completa con el número de evento: (Número de evento, Número de mesa) y (Número de evento, Secuencial). Si se borrara un evento, las mesas y cuentas no quedarían huérfanas sino como registros que ya no significan nada.

Cuenta se identifica por Evento y no por Mesa, aunque el folio que ve el usuario incluya la mesa. El secuencial cuenta las cuentas de todo el evento sin importar la mesa, así que la mesa no ayuda a distinguirlas y *Tiene* queda como relación normal que solo registra dónde se abrió.

### Por qué esa especialización

La jerarquía de Usuario quedó disjunta y total, y cada restricción responde a una regla del salón.

**Disjunta.** Una persona hace un solo trabajo a la vez. Puede cambiar de rol con el tiempo (un mesero que se pasa a caja), pero no está en los dos puestos al mismo tiempo; la restricción habla del rol vigente. Además sostiene la separación de responsabilidades del negocio: si un usuario fuera mesero y cajero, manejaría el pago del que sale su propia propina y podría cancelar las comandas que levantó. En la entrevista los pedidos pasan por caja justo para ese control, que solo sirve si cajero y mesero son personas distintas.

**Total.** Todos los usuarios son personal del salón y tienen un rol (mesero, cocina, bar o cajero/administrador); un usuario sin subtipo no tendría permisos ni función. El organizador del evento no cuenta, porque no es usuario sino un atributo de Evento.

**Bar y cocina en un solo subtipo.** La entrevista los nombra aparte, pero tienen los mismos atributos y los dos preparan comandas. `Estación asignada` ya distingue cuál es cuál, y separarlos daría dos subtipos idénticos.

**Por qué hace falta la jerarquía.** Cada subtipo tiene atributos y relaciones propias (el mesero con las mesas, bar/cocina con *Prepara*, el cajero con los pagos). Si solo cambiaran los atributos, bastaría un campo "rol".

### Cómo reflejan las cardinalidades las reglas del negocio

Lo que carga la regla de negocio es el mínimo: dice si algo es obligatorio u opcional. El modelo básico solo podía decir 1:N, y varias reglas del cliente se quedaban fuera.

- **Mesa-Pertenece-Evento (1,1):(1,N).** El (1,1) obliga a que toda mesa esté dentro de un evento, que sostiene la dependencia de identificación; el 1 del lado del evento dice que no hay eventos sin mesas.
- **Mesa-Atiende-Mesero (1,1):(0,N).** El (1,1) dice que ninguna mesa queda sin responsable, con lo que sabemos a quién reclamarle y a quién darle la propina. El 0 del lado del mesero permite que uno registrado no traiga mesas ese día; con (1,N) prohibiríamos que exista un mesero que no trabaja.
- **Cuenta-Recibe-Pago (0,N):(1,1).** El 0 permite una cuenta abierta sin pagos, que es el estado normal durante el evento, y el N que se liquide con varios pagos si la dividen. Con mínimo 1 no podríamos representar una cuenta abierta.

### Tres consultas que este modelo responde y uno sin extensiones no

**1. ¿Cuánto se desvió el consumo real del evento 17 respecto a lo que se acordó de cada producto en cada paquete?** Necesita la ternaria *Acuerda*. Con relaciones binarias sabríamos qué paquetes contrató el evento y qué trae cada uno, pero no cuántas porciones se acordaron de cada producto para ese evento, ni cuánto corresponde a cada paquete si dos comparten un producto. Es el reporte de real contra presupuestado que pidió el cliente.

**2. ¿Cuánto acumuló de propinas cada mesero y cuántos pagos manejó cada cajero, sin que se mezclen?** Necesita la jerarquía. Con Usuario como una sola entidad con atributo `Rol`, nada impediría que una propina quedara asignada a alguien de cocina o que un mesero apareciera cancelando una comanda: `Rol` sirve para filtrar, no para impedir el dato incorrecto. Con *Recibe propina* colgando de Mesero y *Maneja* de Cajero, la separación queda en la estructura y no en la disciplina de quien captura.

**3. ¿Cuántas cuentas se abrieron en la mesa 3 del evento 17 y cuánto consumió cada una?** Depende de las entidades débiles. Con claves independientes, la mesa 3 sería una sola fila compartida por todos los eventos y habría que inventar una numeración global que el salón no usa. Con la dependencia de identificación, la mesa 3 del evento 17 es un registro distinto de la de cualquier otro evento y no se mezclan cuentas de eventos distintos.
