# Normalized database container (Practices 6, 7 and 8, Part 4)

One command builds the normalized database of the *Sistema de Comandas*, runs the relational algebra queries of exercise 2.2 and regenerates the RelaX group.

## Run it

From the root of a fresh clone, with Docker and Docker Compose v2:

```bash
docker compose -f entorno/practica6-8/compose.yaml up --exit-code-from consultas
```

It needs no `.env` and asks for nothing. The first run takes a few minutes because it loads about 62,000 rows. The command stops by itself and returns `0` when everything worked.

## What happens

| Service | Container | What it does |
| :-- | :-- | :-- |
| `db` | `comandas-p68-db` | PostgreSQL 16.4 on port **5434**. On an empty volume, [`initdb/10-armar-base.sh`](initdb/10-armar-base.sh) runs the schema, migrations 001 to 003 and 099, the data load of Practices 4 and 5 and, last, the normalization migration 004 |
| `consultas` | `comandas-p68-consultas` | Waits until `db` is healthy, regenerates [`grupo.txt`](../../sql/practica6-8/relax/grupo.txt) from the database and runs the 13 queries, showing the question, the algebra expression and the result of each one |

Migration 004 runs on the already loaded database, and the script prints `bar_cocina` before and after it, so you can see that the rows were moved, not loaded again: 45 people before and after, and the same 36,906 prepared orders.

## What you should see

While `db` initializes (first run only), its log shows each step and `bar_cocina` before and after migration 004:

```text
comandas-p68-db  | ==> 1. Esquema de la Práctica 3
comandas-p68-db  | ==> 2. Migraciones
comandas-p68-db  | ==> 3. Carga de las Prácticas 4 y 5
comandas-p68-db  | ==> Carga confirmada
comandas-p68-db  | ==> 4. Migración de normalización (004) sobre la base poblada
comandas-p68-db  | NOTICE:  004: 45 personas en bar_cocina, 2 estaciones
comandas-p68-db  | ==> Base lista
```

Then `consultas` starts and its first lines are:

```text
comandas-p68-consultas  | ==> Grupo de RelaX
comandas-p68-consultas  | NOTICE:  integridad de la muestra: 27 claves foráneas revisadas
comandas-p68-consultas  | grupo.txt: 18 relaciones
comandas-p68-consultas  |
comandas-p68-consultas  | ==> Consultas en álgebra relacional (ejercicio 2.2)
comandas-p68-consultas  |
comandas-p68-consultas  | == 01. ¿Qué bebidas cuestan 100 pesos o más?
comandas-p68-consultas  |
comandas-p68-consultas  |    π nombre, precio (σ categoria = 'bebidas' ∧ precio ≥ 100 (producto))
```

and it ends with:

```text
comandas-p68-consultas  | ==> Listo: 13 consultas sin errores y grupo de RelaX regenerado
comandas-p68-consultas exited with code 0
```

The output of each query is the same as [`2.2-consultas.txt`](../../evidencias/practica6-8/2.2-consultas.txt). On our machine the first run took about three and a half minutes.

## Running it again

The data lives in the `comandas-p68_datos` volume, so it survives a restart: the next `up` skips the initialization and only runs the queries again. To build the database from scratch:

```bash
docker compose -f entorno/practica6-8/compose.yaml down -v
```

To connect with `psql` while `db` is running: `psql -h localhost -p 5434 -U comandas comandas` (password `comandas_prueba`). These are test credentials; [`.env.example`](.env.example) lists them and shows how to change them.

## Use of generative AI

We used Claude (Anthropic) through Claude Code as a writing and coding assistant in this part: it drafted the compose file and the scripts, ran them and checked their output. We reviewed every change before committing it, and the design decisions (load order, ports, what to show) are ours.

## Verification on a clean clone

| Date | Commit | Who | Result |
| :-- | :-- | :-- | :-- |
| 2026-12-11 | [`9dba7d6`](https://github.com/Actronix09/BD-Sistema-de-Comandas/commit/9dba7d6) | Hernandez Barrios Samuel Rodrigo | Passed (exit 0): 61,809 rows loaded, 0 rejected; all 13 queries completed; migration 004 retained 45 staff and 36,906 prepared orders. |
