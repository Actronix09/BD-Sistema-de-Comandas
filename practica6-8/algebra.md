# Álgebra relacional del Sistema de Comandas

Prácticas 6, 7 y 8 · Bases de Datos (3CV4)

Consultas en álgebra relacional sobre una muestra de la base normalizada, cada una con su expresión, su árbol en RelaX y su SQL equivalente en PostgreSQL.

---

## 2.1 Los datos en RelaX

El grupo [`relax/grupo.txt`](<relax/grupo.txt>) se genera desde la base con un solo comando. No se edita a mano: si la base cambia, se vuelve a correr el mismo comando.

```bash
practica6-8/relax/exportar-grupo.sh
```

El script usa la conexión de las variables de libpq (`PGHOST`, `PGDATABASE`, `PGUSER`, …). Para usar el `psql` de un contenedor se le pasa el comando completo:

```bash
PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_normalizada" \
    practica6-8/relax/exportar-grupo.sh
```

### Cómo funciona

[`relax/exportar-grupo.sql`](<relax/exportar-grupo.sql>) hace tres cosas en orden:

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

![El grupo cargado en RelaX con la consulta de prueba](<evidencias/2.1-relax-grupo.png>)
