# Cálculo relacional del Sistema de Comandas

Prácticas 9, 10, 11 y 12 · Parte 1 · Bases de Datos (3CV4)

Escribimos cinco consultas de nuestro proyecto en cálculo de tuplas antes de pasarlas a SQL, una de ellas también en cálculo de dominios, y volvimos a escribir la división de las Prácticas 6-8 en los tres lenguajes. Todo corre sobre la misma muestra de las Prácticas 6-8: el grupo [`grupo.txt`](<../../sql/practica6-8/relax/grupo.txt>) en RelaX y el esquema `relax` en PostgreSQL, que tienen exactamente las mismas filas.

Las capturas de RelaX se toman en la pestaña **TRC** (Tuple Relational Calculus) con el grupo de 6-8 cargado en el Group Editor, pegando la expresión de «Para RelaX» tal cual. Cada consulta es un archivo de [`calculo/`](<../../sql/practica9-12/calculo/>) y [`correr.sh`](<../../sql/practica9-12/calculo/correr.sh>) las corre en orden ([salida](<../../evidencias/practica9-12/1-calculo.txt>)).

```bash
PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_p68" \
    sql/practica9-12/calculo/correr.sh
```

---

## 1.1 Cinco consultas en cálculo de tuplas

| # | Pregunta | Cuantificador | SQL | Filas |
| :-- | :-- | :-- | :-- | --: |
| 1 | Eventos con algún pago por transferencia | $\exists$ | `EXISTS` | 3 |
| 2 | Cuentas sin ningún pago | $\neg\exists$ | `NOT EXISTS` | 2 |
| 3 | Productos que llevan jugo de limón | $\exists$ anidado (dos niveles) | `EXISTS` dentro de `EXISTS` | 2 |
| 4 | Meseros con una propina de más de 50 pesos | $\exists$ con una comparación | `EXISTS` | 2 |
| 5 | Eventos con comandas y todas entregadas | $\forall$ como $\neg\exists\neg$ (más un $\exists$) | `NOT EXISTS` | 6 |

En las cinco, cada variable queda atada a su relación: la que va a la izquierda de la barra tiene su `relación(variable)`, y las del interior se atan dentro de su propio $\exists$. Por eso ninguna es insegura como `{ t | t.carrera = 'ISC' }`. Como RelaX no acepta $\forall$, el «todos» de la 5 lo escribimos como «no existe uno que no», igual que el ejemplo del enunciado.

La columna «Filas» es lo que devolvió PostgreSQL. Una consulta de tuplas devuelve un conjunto, así que en SQL solo hace falta `DISTINCT` cuando se proyecta algo que no es la llave; en estas cinco proyectamos la llave de la variable libre y no se repite nada.

### 1. Eventos con algún pago por transferencia

**¿Qué eventos tuvieron al menos un pago por transferencia?** · [`01-eventos-con-transferencia.sql`](<../../sql/practica9-12/calculo/01-eventos-con-transferencia.sql>)

$$\{\, e.numero\_evento,\ e.tipo\_evento \mid evento(e) \wedge \exists p\,(pago(p) \wedge p.numero\_evento = e.numero\_evento \wedge p.forma\_pago = \text{'transferencia'}) \,\}$$

Para RelaX:

```text
{ e.numero_evento, e.tipo_evento | evento(e) and exists p (pago(p) and p.numero_evento = e.numero_evento and p.forma_pago = 'transferencia') }
```

```sql
SELECT e.numero_evento, e.tipo_evento
  FROM evento e
 WHERE EXISTS (SELECT 1
                 FROM pago p
                WHERE p.numero_evento = e.numero_evento
                  AND p.forma_pago = 'transferencia')
 ORDER BY e.numero_evento;
```

| numero_evento | tipo_evento |
| --: | :-- |
| 178 | Graduación |
| 179 | Posada |
| 180 | Graduación |

El $\exists p$ pasa tal cual a `EXISTS`: el evento entra si hay un solo pago que cumpla. Es el caso más directo, `evento e` en el `FROM` es el `evento(e)` de la expresión.

![Consulta 1 en la pestaña TRC de RelaX](<../../evidencias/practica9-12/relax/1.1-c1.png>)

### 2. Cuentas sin ningún pago

**¿Qué cuentas no tienen ningún pago?** · [`02-cuentas-sin-pagos.sql`](<../../sql/practica9-12/calculo/02-cuentas-sin-pagos.sql>)

$$\{\, c.folio,\ c.nombre,\ c.estado \mid cuenta(c) \wedge \neg\exists p\,(pago(p) \wedge p.numero\_evento = c.numero\_evento \wedge p.secuencial = c.secuencial) \,\}$$

Para RelaX:

```text
{ c.folio, c.nombre, c.estado | cuenta(c) and not exists p (pago(p) and p.numero_evento = c.numero_evento and p.secuencial = c.secuencial) }
```

```sql
SELECT c.folio, c.nombre, c.estado
  FROM cuenta c
 WHERE NOT EXISTS (SELECT 1
                     FROM pago p
                    WHERE p.numero_evento = c.numero_evento
                      AND p.secuencial = c.secuencial)
 ORDER BY c.folio;
```

| folio | nombre | estado |
| :-- | :-- | :-- |
| 231-1-1 | Vecinos | abierta |
| 231-1-2 | Abuelos | abierta |

La llave de `cuenta` es compuesta (evento y secuencial), así que el pago se une con las dos columnas. Son las dos cuentas abiertas del evento en curso, las mismas que en 6-8 se perdían con una reunión natural y se conservaban con la externa.

![Consulta 2 en la pestaña TRC de RelaX](<../../evidencias/practica9-12/relax/1.1-c2.png>)

### 3. Productos que llevan jugo de limón

**¿Qué productos llevan jugo de limón en su receta?** · [`03-productos-con-jugo-de-limon.sql`](<../../sql/practica9-12/calculo/03-productos-con-jugo-de-limon.sql>)

$$\{\, p.id\_producto,\ p.nombre \mid producto(p) \wedge \exists r\,(receta(r) \wedge r.id\_producto = p.id\_producto \wedge \exists i\,(ingrediente(i) \wedge i.id\_ingrediente = r.id\_ingrediente \wedge i.nombre = \text{'Jugo de limón'})) \,\}$$

Para RelaX:

```text
{ p.id_producto, p.nombre | producto(p) and exists r (receta(r) and r.id_producto = p.id_producto and exists i (ingrediente(i) and i.id_ingrediente = r.id_ingrediente and i.nombre = 'Jugo de limón')) }
```

```sql
SELECT p.id_producto, p.nombre
  FROM producto p
 WHERE EXISTS (SELECT 1
                 FROM receta r
                WHERE r.id_producto = p.id_producto
                  AND EXISTS (SELECT 1
                                FROM ingrediente i
                               WHERE i.id_ingrediente = r.id_ingrediente
                                 AND i.nombre = 'Jugo de limón'))
 ORDER BY p.id_producto;
```

| id_producto | nombre |
| --: | :-- |
| 81 | Tehuacán preparado de 1 L |
| 89 | Michelada de 1 L con Clamato |

Esta pasa por tres relaciones: el producto, su renglón de receta y el ingrediente. En álgebra serían dos reuniones; aquí son dos $\exists$ uno dentro de otro, y en SQL dos `EXISTS` anidados. Es la que usamos en el 1.2.

![Consulta 3 en la pestaña TRC de RelaX](<../../evidencias/practica9-12/relax/1.1-c3.png>)

### 4. Meseros con una propina de más de 50 pesos

**¿Qué meseros recibieron una propina de más de 50 pesos en algún pago?** · [`04-meseros-con-propina-mayor-a-50.sql`](<../../sql/practica9-12/calculo/04-meseros-con-propina-mayor-a-50.sql>)

$$\{\, u.id\_usuario,\ u.nombre \mid usuario(u) \wedge u.rol = \text{'mesero'} \wedge \exists p\,(pago(p) \wedge p.id\_mesero\_propina = u.id\_usuario \wedge p.monto\_propina > 50) \,\}$$

Para RelaX:

```text
{ u.id_usuario, u.nombre | usuario(u) and u.rol = 'mesero' and exists p (pago(p) and p.id_mesero_propina = u.id_usuario and p.monto_propina > 50) }
```

```sql
SELECT u.id_usuario, u.nombre
  FROM usuario u
 WHERE u.rol = 'mesero'
   AND EXISTS (SELECT 1
                 FROM pago p
                WHERE p.id_mesero_propina = u.id_usuario
                  AND p.monto_propina > 50)
 ORDER BY u.id_usuario;
```

| id_usuario | nombre |
| --: | :-- |
| 78 | Julia Jiménez Torres |
| 88 | Carmen Ortiz Gutiérrez |

Aquí la condición sobre la variable libre (`rol = 'mesero'`) va fuera del $\exists$ y la comparación `>` dentro. La 88 cumple con 72.75 (pago 7110) y la 78 con 63.00 (pago 7356). La 65 se queda fuera por poco, con 48.50 en el pago 7286.

![Consulta 4 en la pestaña TRC de RelaX](<../../evidencias/practica9-12/relax/1.1-c4.png>)

### 5. Eventos con comandas y todas entregadas

**¿Qué eventos tienen comandas y todas están entregadas?** · [`05-eventos-todo-entregado.sql`](<../../sql/practica9-12/calculo/05-eventos-todo-entregado.sql>)

$$\{\, e.numero\_evento,\ e.tipo\_evento \mid evento(e) \wedge \exists c\,(comanda(c) \wedge c.numero\_evento = e.numero\_evento) \wedge \forall d\,(comanda(d) \wedge d.numero\_evento = e.numero\_evento \rightarrow d.estado = \text{'entregada'}) \,\}$$

El $\forall$ se reescribe como $\neg\exists\neg$, y como $a \rightarrow b$ es $\neg a \vee b$, queda «no existe una comanda del evento que no esté entregada». Para RelaX:

```text
{ e.numero_evento, e.tipo_evento | evento(e) and exists c (comanda(c) and c.numero_evento = e.numero_evento) and not exists d (comanda(d) and d.numero_evento = e.numero_evento and not (d.estado = 'entregada')) }
```

```sql
SELECT e.numero_evento, e.tipo_evento
  FROM evento e
 WHERE EXISTS (SELECT 1
                 FROM comanda c
                WHERE c.numero_evento = e.numero_evento)
   AND NOT EXISTS (SELECT 1
                     FROM comanda d
                    WHERE d.numero_evento = e.numero_evento
                      AND NOT (d.estado = 'entregada'))
 ORDER BY e.numero_evento;
```

| numero_evento | tipo_evento |
| --: | :-- |
| 171 | Empresarial |
| 176 | Posada |
| 177 | Empresarial |
| 178 | Graduación |
| 179 | Posada |
| 180 | Graduación |

Faltan cuatro de los diez eventos, por dos motivos distintos. El 231 está en curso y tiene una comanda pendiente (la 89), así que sí existe una que no está entregada. Los eventos 236, 237 y 240 todavía no tienen comandas: sin el primer $\exists$ pasarían «por vacuidad», porque no existe ninguna comanda que no esté entregada. Ese $\exists$ es el que convierte «todas» en «todas, y hay al menos una».

![Consulta 5 en la pestaña TRC de RelaX](<../../evidencias/practica9-12/relax/1.1-c5.png>)

### Comprobación

Las cinco corren sin errores en PostgreSQL y la tabla de cada una es lo que devolvió. Las comprobamos a mano contra la muestra: los pagos por transferencia son el 7367, el 7402 y el 7432 (eventos 178, 179 y 180); las cuentas sin pago son las dos del 231; el jugo de limón está en la receta de los productos 81 y 89; y la comanda pendiente es la única que deja fuera al 231.

Además, las seis expresiones se corrieron en la pestaña TRC de RelaX con el mismo grupo. Lo hicimos con [`capturar-relax.js`](<../../sql/practica9-12/calculo/capturar-relax.js>), que es el script de 6-8 cambiado a esa pestaña: pega cada expresión, guarda la captura y compara las filas de RelaX con las de PostgreSQL. Las seis dieron las mismas filas ([comprobación](<../../evidencias/practica9-12/1-relax-comprobacion.txt>)). En cada captura se ve también cómo RelaX traduce el cálculo a álgebra: el $\exists$ queda como semirreunión ($\ltimes$) y el $\neg\exists$ como una diferencia.

---

## 1.2 La consulta 3 en cálculo de dominios

En el cálculo de dominios no hay variables de fila: cada variable vale un solo atributo y las relaciones se escriben con todas sus columnas, en el orden de la tabla. Para saber en qué lugar va cada una, usamos las columnas de `producto`, `receta` e `ingrediente` tal como están en el grupo.

$$\{\, \langle id, n \rangle \mid \exists d, c, pr, pp\,(producto(id, n, d, c, pr, pp) \wedge \exists ing, q\,(receta(id, ing, q) \wedge \exists u, s_1, s_2\,(ingrediente(ing, \text{'Jugo de limón'}, u, s_1, s_2)))) \,\}$$

Aquí no se escribe ninguna igualdad de unión: `id` aparece en `producto` y en `receta`, e `ing` en `receta` e `ingrediente`, y repetir la letra es lo que une. El nombre `'Jugo de limón'` va directo en la columna que le toca de `ingrediente`.

| | Tuplas (consulta 3) | Dominios |
| :-- | :-- | :-- |
| Variables | 3: `p`, `r`, `i`, una por fila | 11: `id`, `n`, `d`, `c`, `pr`, `pp`, `ing`, `q`, `u`, `s1`, `s2`, más la constante |
| De qué es cada una | De una relación entera | De una sola columna |
| La unión | Igualdades explícitas: `r.id_producto = p.id_producto` | Repetir la variable en dos relaciones |
| Columnas que no importan | No se mencionan | Hay que cuantificarlas aunque no se usen (`d`, `c`, `pr`, `pp`, `q`, `u`, `s1`, `s2`) |
| Resultado | `p.id_producto, p.nombre` | `⟨id, n⟩` |

Nos quedamos con la de tuplas como la más clara para este esquema. La de dominios obliga a contar columnas y a recordar su orden, y ocho de sus once variables no hacen nada más que ocupar un lugar. Si se agrega una columna a `producto`, la de dominios deja de ser válida; la de tuplas no se entera. Lo bueno de dominios es que la unión es más corta de escribir, pero para leerla uno tiene que ir viendo qué letra se repite. Además, la de tuplas se parece mucho más a SQL: cada variable es el alias de la tabla (`producto p`), y es lo que ya escribimos todos los días.

---

## 1.3 La división en tres lenguajes

**¿Qué ingredientes llevan todas las bebidas preparadas (preparadas y micheladas de 1 L)?** Es la consulta 13 de 6-8. Las tres versiones están en [`06-division-en-tres-lenguajes.sql`](<../../sql/practica9-12/calculo/06-division-en-tres-lenguajes.sql>).

**Álgebra relacional**

```text
preparadas = π id_producto (σ id_producto_principal = 80 ∨ id_producto_principal = 88 (producto))
π id_ingrediente, nombre ((π id_ingrediente, id_producto (receta) ÷ preparadas) ⋈ ingrediente)
```

**Cálculo de tuplas**

$$\{\, i.id\_ingrediente,\ i.nombre \mid ingrediente(i) \wedge \exists r\,(receta(r) \wedge r.id\_ingrediente = i.id\_ingrediente) \wedge \neg\exists p\,(producto(p) \wedge (p.id\_producto\_principal = 80 \vee p.id\_producto\_principal = 88) \wedge \neg\exists s\,(receta(s) \wedge s.id\_producto = p.id\_producto \wedge s.id\_ingrediente = i.id\_ingrediente)) \,\}$$

Para RelaX:

```text
{ i.id_ingrediente, i.nombre | ingrediente(i) and exists r (receta(r) and r.id_ingrediente = i.id_ingrediente) and not exists p (producto(p) and (p.id_producto_principal = 80 or p.id_producto_principal = 88) and not exists s (receta(s) and s.id_producto = p.id_producto and s.id_ingrediente = i.id_ingrediente)) }
```

![La división en cálculo de tuplas en la pestaña TRC de RelaX](<../../evidencias/practica9-12/relax/1.3-tuplas.png>)

**SQL**

```sql
SELECT i.id_ingrediente, i.nombre
  FROM ingrediente i
 WHERE EXISTS (SELECT 1 FROM receta r WHERE r.id_ingrediente = i.id_ingrediente)
   AND NOT EXISTS (
         SELECT 1
           FROM producto p
          WHERE p.id_producto_principal IN (80, 88)
            AND NOT EXISTS (
                  SELECT 1
                    FROM receta r
                   WHERE r.id_producto = p.id_producto
                     AND r.id_ingrediente = i.id_ingrediente))
 ORDER BY i.id_ingrediente;
```

### Quién dice cómo y quién dice qué

| Lenguaje | Dice | Por qué |
| :-- | :-- | :-- |
| Álgebra | **Cómo** | Es una receta de operadores: elegir las preparadas, proyectar la receta, dividir, reunir con `ingrediente`. En el álgebra básica, la división misma es $\pi(R) - \pi((\pi(R) \times S) - R)$, o sea una secuencia de pasos con un orden. |
| Cálculo de tuplas | **Qué** | Describe cómo es una fila del resultado: un ingrediente tal que no existe una preparada sin él. No dice qué recorrer primero ni qué reunir. |
| SQL | **Qué**, casi | El `NOT EXISTS` doble es la misma frase del cálculo de tuplas. SQL es declarativo y el gestor decide el plan, así que lo que escribimos es el cálculo y no los pasos. Lo único procedimental es el `ORDER BY`, que pide un orden y no pertenece al resultado. |

Las dos versiones declarativas se traducen casi palabra por palabra: `ingrediente(i)` es `FROM ingrediente i`, `not exists p (…)` es `NOT EXISTS (SELECT … FROM producto p …)`, y las igualdades entre variables son las del `WHERE`. En cambio el álgebra tiene un operador, $\div$, que a SQL y al cálculo no les hace falta.

### Comprobación

[`06-division-en-tres-lenguajes.sql`](<../../sql/practica9-12/calculo/06-division-en-tres-lenguajes.sql>) corre tres consultas sobre la misma muestra. La de álgebra la escribimos con los operadores básicos (`CROSS JOIN`, `EXCEPT`), la de tuplas con el doble `NOT EXISTS` y la tercera es el SQL de 6-8, y las tres devolvieron lo mismo:

| id_ingrediente | nombre |
| --: | :-- |
| 39 | Jugo de limón |
| 63 | Sal |

Las preparadas de la muestra son el producto 81 (Tehuacán preparado de 1 L) y el 89 (Michelada de 1 L con Clamato), y los dos ingredientes que comparten sus recetas son el jugo de limón y la sal. Además, en 6-8 la expresión de álgebra se corrió en RelaX y dio esas mismas dos filas ([comprobación](<../../evidencias/practica6-8/2.2-comprobacion.txt>)). La versión de tuplas también da esas dos filas en la pestaña TRC (captura de arriba).

Hay un detalle que hay que cuidar al pasar de álgebra a cálculo. La división solo considera ingredientes que aparecen en `receta`, y en el cálculo eso no sale solo: sin el primer $\exists r$, un ingrediente que no está en ninguna receta cumpliría el «no existe una preparada sin él» por vacuidad y se colaría en el resultado. En esta muestra todos los ingredientes tienen receta y no se nota, pero la consulta no debería depender de eso. Es el mismo caso que el del evento sin comandas de la consulta 5.
