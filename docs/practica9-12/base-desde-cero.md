# Ejercicio 2.1. La base desde cero

Queríamos poder tirar la base entera y volver a tenerla igual con un solo comando, sin acordarnos de qué migración iba antes de cuál. Eso es `sql/practica9-12/2.1-base-desde-cero.sh`: borra la base, la crea de nuevo, aplica el esquema y las migraciones, carga los datos y al final cuenta los renglones de cada tabla. No pide nada, y como empieza por el `DROP`, se puede correr las veces que se quiera: cada corrida deja la base igual que la anterior.

```bash
sql/practica9-12/2.1-base-desde-cero.sh
```

## Qué hace, en orden

| Paso | Qué se ejecuta | Por qué va aquí |
|---|---|---|
| 1 | `DROP DATABASE IF EXISTS … WITH (FORCE)` y `CREATE DATABASE` | `WITH (FORCE)` expulsa a quien esté conectado; sin él, una sesión olvidada impediría borrar |
| 2 | `esquema.sql`, migraciones 001 a 003 y 099 | La 099 da los permisos: tiene que correr antes de la carga y antes de las migraciones nuevas |
| 3 | `sql/carga/poblar.sql` | Carga los CSV de `sql/datos/generados` |
| 4 | `004-estacion.sql` | Normaliza `bar_cocina` sobre la base ya poblada, como en las Prácticas 6, 7 y 8: los renglones se mueven, no se vuelven a cargar |
| 5 | Migraciones desde la 005, por orden de nombre | Hoy: 005 (vistas), 006 (histórico), 007 (auditoría), 008 (procedimientos) y 100 (permisos de los procedimientos) |
| 6 | `count(*)` de cada tabla | El conteo es de verdad, no las estadísticas del gestor |

El paso 2 es el más delicado. Las migraciones se separan por su número, no por una lista a mano: del 1 al 3 van antes de la carga, la 99 es el permiso, la 4 espera a que haya datos, y de la 5 en adelante corren al final. Así, si alguien agrega una migración 009, el script la toma sin que lo toquemos. Y como los permisos de la 099 ya corrieron, cada tabla nueva trae sus propios `GRANT` dentro de su migración; si no, nadie podría leerla.

Dos cosas pueden salir mal sin que `psql` proteste, y las cubrimos. La primera: `poblar.sql` revierte toda la carga si rechaza un solo renglón, pero termina con éxito; el script revisa el archivo de rechazos y se detiene si trae algo. La segunda: `psql` corre con `ON_ERROR_STOP`, y el script con `set -euo pipefail`, así que cualquier error en cualquier migración corta todo.

## Cómo se conecta

Por omisión usa el contenedor de las prácticas anteriores. Todo se cambia con variables:

| Variable | Por omisión | Para qué |
|---|---|---|
| `BASE` | `comandas_desde_cero` | La base que se borra y se crea |
| `MOTOR` | `docker` | `docker` o `podman` |
| `CONTENEDOR` | `practica1-postgres` | Donde corre PostgreSQL |
| `ADMIN` | `pg-practica1` | Superusuario con el que entra |
| `PSQL` | vacío | Si se define, no usa contenedor: corre este comando de `psql` con las variables `PGHOST`, `PGUSER`… |
| `DATOS` | `sql/datos/generados` | Carpeta de los CSV |

Para conectarse directo, sin docker, por ejemplo desde el contenedor de la práctica:

```bash
PSQL="psql -X -q -v ON_ERROR_STOP=1" PGHOST=localhost PGUSER=postgres BASE=comandas_desde_cero \
    sql/practica9-12/2.1-base-desde-cero.sh
```

El script se niega a borrar `postgres`, las plantillas, ni las bases `comandas` y `comandas_pruebas` del `Makefile`: un `BASE` mal escrito no se lleva la base buena.

## La segunda corrida

La entrega pide correrlo dos veces seguidas y guardar la segunda. La salida completa está en `evidencias/practica9-12/2.1-segunda-corrida.txt`; cada corrida tarda unos tres minutos y medio, casi todos en la carga. El conteo que devolvió la base:

| Tabla | Renglones |
|---|---|
| acuerdo | 625 |
| anticipo | 343 |
| bar_cocina | 45 |
| bitacora | 0 |
| cajero_admin | 25 |
| comanda | 37,528 |
| comanda_historica | 0 |
| cuenta | 7,515 |
| estacion | 2 |
| evento | 240 |
| evento_organizador | 360 |
| ingrediente | 208 |
| mesa | 3,943 |
| mesero | 130 |
| pago | 9,640 |
| paquete | 12 |
| paquete_producto | 100 |
| producto | 214 |
| receta | 681 |
| usuario | 200 |
| **Total** | **61,811** |

`bitacora` y `comanda_historica` salen en cero a propósito: la primera es de la auditoría (007) y solo se llena cuando alguien edita datos, y la segunda, el archivado del ejercicio 2.4. Las dos corridas dieron exactamente los mismos números, que es lo que buscábamos: la base no depende de lo que hubiera antes.
