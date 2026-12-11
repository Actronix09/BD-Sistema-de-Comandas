# Trabajo por integrante · Prácticas 6, 7 y 8

**Integrante:** Damas Garnica Adrian  
**Boleta:** 2023630785  
**Proyecto:** Sistema de Comandas Profesional

Las tres consultas corren sobre la misma muestra de RelaX que usó el equipo ([`grupo.txt`](<../../../sql/practica6-8/relax/grupo.txt>)) y no repiten ninguna de las 13 de [`algebra.md`](<../algebra.md>). Cada una tiene su archivo en [`sql/practica6-8/integrantes/adrian/`](<../../../sql/practica6-8/integrantes/adrian/>). Las comprobé con el mismo script del equipo, [`comprobar-consultas.js`](<../../../sql/practica6-8/relax/comprobar-consultas.js>), apuntado a mi carpeta. En las tres, RelaX y PostgreSQL devuelven las mismas filas ([salida](<../../../evidencias/practica6-8/integrantes/adrian-comprobacion.txt>)).

---

## Consulta 1. Los eventos con sus acuerdos, tengan o no

**¿Qué productos tiene acordados cada evento, incluidos los que no acordaron ninguno?** · [`01-eventos-con-sus-acuerdos.sql`](<../../../sql/practica6-8/integrantes/adrian/01-eventos-con-sus-acuerdos.sql>)

Quería ver de un vistazo qué eventos ya tienen su pedido pactado y cuáles todavía no. Con una reunión natural los segundos desaparecen, así que usé la reunión externa izquierda.

$$\pi_{numero\_evento,\ tipo\_evento,\ estado,\ numero\_paquete,\ id\_producto,\ cantidad\_acordada}(evento \mathbin{\text{⟕}} acuerdo)$$

```text
π numero_evento, tipo_evento, estado, numero_paquete, id_producto, cantidad_acordada (evento ⟕ acuerdo)
```

![Consulta 1 en RelaX](<../../../evidencias/practica6-8/integrantes/adrian/01-relax.png>)

```sql
SELECT e.numero_evento, e.tipo_evento, e.estado,
       a.numero_paquete, a.id_producto, a.cantidad_acordada
  FROM evento e
  LEFT JOIN acuerdo a USING (numero_evento)
 ORDER BY e.numero_evento, a.id_producto;
```

**16 filas.** El 177 aparece 5 veces y el 236 aparece 3 (las 8 filas de `acuerdo`). Los otros 8 eventos salen una vez, con el paquete, el producto y la cantidad en `null`: son los que no acordaron nada, por ejemplo el 231, que está en curso.

**Si me piden cambiarla:** para quedarme solo con los que no acordaron nada, filtro las filas con el producto en `null` (en SQL, `WHERE a.id_producto IS NULL`); para ver también los acuerdos sin evento, cambio `⟕` por `⟗`.

---

## Consulta 2. Anticipos de los eventos que no han terminado

**¿Cuántos anticipos y cuánto dinero han dejado los eventos que todavía no terminan?** · [`02-anticipos-de-eventos-pendientes.sql`](<../../../sql/practica6-8/integrantes/adrian/02-anticipos-de-eventos-pendientes.sql>)

Lo que más nos importa de un evento próximo es cuánto dinero ya entró. Primero agrupo los anticipos por evento con $\gamma$ y luego los reúno con los eventos que no están finalizados.

$$anticipado = \gamma_{numero\_evento;\ count(*)\rightarrow anticipos,\ sum(monto)\rightarrow total}(anticipo)$$

$$\pi_{numero\_evento,\ tipo\_evento,\ estado,\ anticipos,\ total}\big(\sigma_{estado \neq 'finalizado'}(evento) \Join anticipado\big)$$

```text
anticipado = γ numero_evento; count(*)→anticipos, sum(monto)→total (anticipo)
π numero_evento, tipo_evento, estado, anticipos, total (σ estado <> 'finalizado' (evento) ⋈ anticipado)
```

![Consulta 2 en RelaX](<../../../evidencias/practica6-8/integrantes/adrian/02-relax.png>)

```sql
SELECT e.numero_evento, e.tipo_evento, e.estado,
       count(*) AS anticipos, sum(a.monto) AS total
  FROM evento e
  JOIN anticipo a USING (numero_evento)
 WHERE e.estado <> 'finalizado'
 GROUP BY e.numero_evento, e.tipo_evento, e.estado
 ORDER BY e.numero_evento;
```

**4 filas.** La posada 231 (en curso) lleva 2 anticipos y 6,000 pesos; la boda 236, 2,600; los XV años del 237, 3,200, y los del 240, 1,700. Cada uno de los otros tres tiene un solo anticipo.

**Si me piden cambiarla:** para los finalizados, cambio la condición a `estado = 'finalizado'`; para el promedio por evento, agrego `avg(monto)→promedio` en la $\gamma$.

---

## Consulta 3. Los eventos que contrataron todo el Paquete Plata

**¿Qué eventos acordaron todos los productos que incluye el Paquete Plata (el paquete 2)?** · [`03-eventos-con-todo-el-paquete.sql`](<../../../sql/practica6-8/integrantes/adrian/03-eventos-con-todo-el-paquete.sql>)

Es una pregunta con «todos», así que uso la división. El divisor son los productos del paquete 2 y el dividendo son las parejas evento-producto de `acuerdo`. Igual que en la consulta 13 del equipo, el atributo del divisor (`id_producto`) va al final del dividendo.

$$plata = \pi_{id\_producto}\big(\sigma_{numero\_paquete = 2}(paquete\_producto)\big)$$

$$\pi_{numero\_evento,\ tipo\_evento,\ numero\_asistentes}\big(evento \Join (\pi_{numero\_evento,\ id\_producto}(acuerdo) \div plata)\big)$$

```text
plata = π id_producto (σ numero_paquete = 2 (paquete_producto))
π numero_evento, tipo_evento, numero_asistentes (evento ⋈ (π numero_evento, id_producto (acuerdo) ÷ plata))
```

![Consulta 3 en RelaX](<../../../evidencias/practica6-8/integrantes/adrian/03-relax.png>)

```sql
SELECT e.numero_evento, e.tipo_evento, e.numero_asistentes
  FROM evento e
 WHERE NOT EXISTS (
         SELECT 1
           FROM paquete_producto pp
          WHERE pp.numero_paquete = 2
            AND NOT EXISTS (
                  SELECT 1
                    FROM acuerdo a
                   WHERE a.numero_evento = e.numero_evento
                     AND a.id_producto = pp.id_producto));
```

SQL no tiene división, así que uso el doble `NOT EXISTS`: un evento entra si no existe un producto del paquete que le falte en sus acuerdos.

**1 fila:** el evento 177, empresarial, de 51 asistentes. El paquete 2 solo incluye los tacos de longaniza con queso (producto 6), y el 177 los acordó (40 porciones). Otros eventos pueden tener acuerdos, como el 236, pero no de ese producto, por eso no salen.

**Si me piden cambiarla:** cambio el 2 por otro paquete. Con el 6 (Paquete Infantil), que incluye el producto 189, da 0 filas: el 236 es de ese paquete, pero no acordó el agua fresca de sandía.

---

## La descomposición que explico: `bar_cocina` y `estacion`

Elegí la única que hicimos, la de la tabla `bar_cocina`, que quedó como la migración [`004-estacion.sql`](<../../../sql/migraciones/004-estacion.sql>). Está completa en [`normalizacion.md`](<../normalizacion.md#13-formas-normales>).

**Qué fallaba.** La tabla era `bar_cocina (id_usuario, rol, estado, estacion_asignada)`. Cada persona trabaja en una sola estación (`id_usuario → estacion_asignada`), y el estado, ocupado o desocupado, es de la estación y no de la persona: `estacion_asignada → estado`, la `df9`. Pero `estacion_asignada` no es clave ni parte de una, y `estado` tampoco es parte de una clave. Eso es una dependencia transitiva, y por eso la tabla no estaba en 3FN: `id_usuario → estacion_asignada → estado`.

**La anomalía.** El estado de la cocina estaba escrito una vez por cada una de sus 25 personas. Antes de la migración, la barra tenía 20 personas con 6 ocupadas y 14 desocupadas, así que la misma barra decía las dos cosas. Para marcar la cocina como ocupada había que actualizar 25 filas, y si se olvidaba una, quedaba contradicha. Tampoco se podía guardar el estado de una estación sin personal, y al dar de baja a la última persona se perdía el estado. La Práctica 5 tropezó justo con eso: su `UPDATE` sobre `bar_cocina.estado` calculaba un estado por persona.

**La descomposición.** Saqué el estado junto con su determinante:

```text
R1 = bar_cocina (id_usuario, rol, estacion_asignada)   F1 = { id_usuario → estacion_asignada, ∅ → rol }
R2 = estacion   (estacion, estado)                     F2 = { estacion → estado }
```

- **Sin pérdida:** $R_1 \cap R_2 = \{estacion\}$, y `estacion` es la clave de $R_2$. Por eso $R_1 \Join R_2$ devuelve exactamente la tabla original. En la base, la reunión da las mismas 45 personas.
- **Conserva las dependencias:** la `df8` y la `df7` quedan en $R_1$ y la `df9` en $R_2$. Ninguna se tiene que revisar entre dos tablas. `id_usuario → estado` se sigue deduciendo por transitividad.
- **Forma normal:** en las dos tablas, el único lado izquierdo que no es vacío es su clave, así que están en FNBC.

**Qué hizo la migración 004.** En una sola transacción, sobre la base ya poblada: creó `estacion` (2 filas), le pasó los datos con `INSERT … SELECT`, agregó la clave foránea `fk_bar_cocina_estacion`, revisó que nadie se quedara sin estación y quitó `bar_cocina.estado`. Como cada persona traía su propio estado, decidimos que una estación está desocupada si al menos una persona de ella lo está, porque todavía puede recibir una comanda. Así, la barra y la cocina quedaron `desocupado`. Las 45 personas y las 36,906 comandas que prepararon siguieron iguales.

---

Firmado: Damas Garnica Adrian · 11-Diciembre-2026
