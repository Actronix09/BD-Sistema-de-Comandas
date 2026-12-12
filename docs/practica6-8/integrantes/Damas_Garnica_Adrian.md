# Trabajo por integrante · Prácticas 6, 7 y 8

**Integrante:** Damas Garnica Adrian  
**Boleta:** 2023630785  
**Proyecto:** Sistema de Comandas Profesional

Mis tres consultas son sobre el sistema de comandas y usan la misma muestra que las del equipo: el grupo de [`grupo.txt`](<../../../sql/practica6-8/relax/grupo.txt>) en RelaX y el esquema `relax` en PostgreSQL. No repiten ninguna de las 13 del ejercicio 2.2. La primera usa una reunión externa y la segunda una división.

| Consulta | Operación | SQL | Filas |
| :-- | :-- | :-- | :--: |
| I1. Eventos con sus comandas | Reunión externa izquierda `⟕` | [`01-eventos-con-sus-comandas.sql`](<../../../sql/practica6-8/integrantes/adrian/01-eventos-con-sus-comandas.sql>) | 19 |
| I2. Cajeros de todas las graduaciones | División `÷` | [`02-cajeros-de-todas-las-graduaciones.sql`](<../../../sql/practica6-8/integrantes/adrian/02-cajeros-de-todas-las-graduaciones.sql>) | 1 |
| I3. Productos pedidos en varios eventos | Agrupación `γ` y selección | [`03-productos-en-varios-eventos.sql`](<../../../sql/practica6-8/integrantes/adrian/03-productos-en-varios-eventos.sql>) | 3 |

Las tres las corrí con [`comprobar-consultas.js`](<../../../sql/practica6-8/relax/comprobar-consultas.js>), el mismo script del 2.2. Ejecuta la expresión en RelaX, toma la captura, corre el SQL en PostgreSQL y compara las filas. RelaX y PostgreSQL devolvieron las mismas filas en las tres ([salida](<../../../evidencias/practica6-8/integrantes/adrian-consultas.txt>)).

```sh
CONSULTAS=sql/practica6-8/integrantes/adrian EVIDENCIAS=evidencias/practica6-8/integrantes PREFIJO=adrian \
PSQL="docker exec -i comandas-p68-db psql -U comandas -d comandas" \
NODE_PATH="$(npm root -g)" sql/practica6-8/relax/comprobar-consultas.js
```

## Consulta I1. Eventos con sus comandas

**Pregunta.** ¿Qué comandas se levantaron en cada evento, incluidos los que todavía no tienen ninguna?

Con una reunión natural, los eventos sin comandas desaparecerían del resultado. La reunión externa izquierda los conserva y llena con nulos las columnas de la comanda. Antes de reunir proyecté las dos tablas porque `evento` y `comanda` tienen las dos una columna `estado`. La reunión natural también la compararía y solo dejaría las parejas en las que el estado del evento se escribe igual que el de la comanda.

```text
π numero_evento, tipo_evento (evento) ⟕ π id_comanda, numero_evento, id_producto (comanda)
```

```sql
SELECT e.numero_evento, e.tipo_evento, c.id_comanda, c.id_producto
  FROM evento e
  LEFT JOIN comanda c ON c.numero_evento = e.numero_evento
 ORDER BY e.numero_evento, c.id_comanda;
```

Salen 19 filas: las 16 comandas de la muestra y una fila con nulos por cada evento que no tiene comandas. Esos eventos son la boda 236 y los XV años 237 y 240, que siguen en estado `programado`, así que tiene sentido que todavía nadie haya pedido nada.

![I1 en RelaX](<../../../evidencias/practica6-8/integrantes/adrian-01-relax.png>)

## Consulta I2. Cajeros de todas las graduaciones

**Pregunta.** ¿Qué cajeros cobraron en todos los eventos de graduación?

La palabra «todos» pide una división. El dividendo son las parejas cajero-evento de `pago` y el divisor son los eventos de graduación. Un cajero queda en el resultado solo si tiene pareja con cada uno de los eventos del divisor. Después reúno el resultado con `usuario` para mostrar el nombre.

```text
graduaciones = π numero_evento (σ tipo_evento = 'Graduación' (evento))
cobros = π id_cajero, numero_evento (pago)
π id_cajero, nombre ((cobros ÷ graduaciones) ⋈ id_cajero = id_usuario usuario)
```

SQL no tiene división, así que usé el doble `NOT EXISTS`: un cajero entra si no existe ninguna graduación en la que no haya cobrado.

```sql
SELECT u.id_usuario AS id_cajero, u.nombre
  FROM usuario u
 WHERE EXISTS (SELECT 1 FROM pago p WHERE p.id_cajero = u.id_usuario)
   AND NOT EXISTS (
         SELECT 1
           FROM evento e
          WHERE e.tipo_evento = 'Graduación'
            AND NOT EXISTS (
                  SELECT 1
                    FROM pago p
                   WHERE p.id_cajero = u.id_usuario
                     AND p.numero_evento = e.numero_evento));
```

En la muestra hay dos graduaciones, la 178 y la 180. En la 178 cobraron los cajeros 185, 193 y 196, y en la 180 el 192 y el 193. Solo Diego Morales Pérez (193) estuvo en las dos.

Si se cambia `'Graduación'` por otro tipo de evento, el resultado sale vacío. En las posadas, el 231 sigue en curso y no tiene pagos. En las bodas y los XV años nadie ha pagado todavía, y en los dos eventos empresariales cobraron cajeros distintos.

![I2 en RelaX](<../../../evidencias/practica6-8/integrantes/adrian-02-relax.png>)

## Consulta I3. Productos pedidos en varios eventos

**Pregunta.** ¿Qué productos se pidieron en más de un evento?

Primero me quedo con las parejas producto-evento de `comanda`. Como el álgebra trabaja con conjuntos, si un producto se pide dos veces en el mismo evento, la pareja queda una sola vez. Luego cuento los eventos de cada producto, dejo los que tienen más de uno y los reúno con `producto` para mostrar el nombre.

```text
pedidos = π id_producto, numero_evento (comanda)
veces = γ id_producto; count(*)→eventos (pedidos)
π id_producto, nombre, eventos (σ eventos > 1 (veces) ⋈ producto)
```

En SQL la proyección sin repetidos es el `DISTINCT` dentro del `count`, y la selección sobre el conteo es el `HAVING`.

```sql
SELECT p.id_producto, p.nombre, count(DISTINCT c.numero_evento) AS eventos
  FROM comanda c
  JOIN producto p ON p.id_producto = c.id_producto
 GROUP BY p.id_producto, p.nombre
HAVING count(DISTINCT c.numero_evento) > 1;
```

Salen tres refrescos, cada uno pedido en dos eventos: el Squirt de 600 ml (62), la Coca de 3 L (67) y el Sidral de 3 L (71). Los tres aparecen en la graduación 180, que fue la que más comandas tuvo en la muestra.

![I3 en RelaX](<../../../evidencias/practica6-8/integrantes/adrian-03-relax.png>)

## Descomposición explicada: `bar_cocina`

Elegí la descomposición de `bar_cocina`, la que hicimos en la [Parte 2](<../normalizacion.md#la-descomposición-de-bar_cocina>). La explico con lo que pasaría en el salón y después con la prueba de que no pierde información.

**El problema.** Antes, cada persona de barra o cocina tenía su propia columna `estado`. Pero ese estado no es de la persona, es de su estación. Si la cocina se llena de comandas, está ocupada para los 25 cocineros a la vez. Con el diseño anterior, marcar la cocina como ocupada obligaba a cambiar 25 filas. Si una se quedaba sin cambiar, la base decía al mismo tiempo que la cocina estaba ocupada y desocupada. Eso pasaba en los datos: la cocina tenía 12 personas en ocupado y 13 en desocupado.

En términos de dependencias, `id_usuario → estacion_asignada` y `estacion_asignada → estado`, así que `estado` dependía de la clave solo a través de la estación. Es una dependencia transitiva, y por eso la tabla no estaba en 3FN: un atributo no primo no puede depender transitivamente de la clave (Elmasri y Navathe, 2016, cap. 14).

**La descomposición.** Sacamos el estado a una tabla con su determinante como clave:

```text
R1 = bar_cocina (id_usuario, rol, estacion_asignada)
R2 = estacion   (estacion, estado)
```

**Por qué no se pierde nada.** Una descomposición en dos tablas no pierde información si el atributo que comparten es clave de una de ellas (Elmasri y Navathe, 2016, cap. 15). Aquí comparten la estación, y la estación es la clave de `R2`. Al reunirlas, cada persona encuentra una sola fila de estación y salen exactamente las 45 personas originales.

Para comprobarlo, lo comparo con una descomposición mal hecha que separa por el estado:

```text
R1' = (id_usuario, rol, estado)
R2' = (estado, estacion_asignada)
```

Ahora comparten `estado`, que no es clave de ninguna de las dos. Al reunirlas, un bartender «desocupado» se junta con todas las filas de `R2'` que dicen «desocupado», tanto la del bar como la de la cocina, y aparece también como cocinero. Salen filas que nunca existieron. Esa es la pérdida: ya no se puede saber en qué estación trabaja cada quien.

**Qué ganamos.** Cada dependencia quedó dentro de una sola tabla: `id_usuario → estacion_asignada` en `R1` y `estacion → estado` en `R2`. PostgreSQL las hace cumplir con las claves y no hace falta un disparador. El estado de la cocina ahora es una sola fila, así que ya no puede contradecirse, y se puede registrar aunque la estación todavía no tenga personal.

## Referencias

Elmasri, R. y Navathe, S. B. (2016). *Fundamentals of database systems* (7.ª ed.). Pearson.

**Firma:** Damas Garnica Adrian · 11-Diciembre-2026
