# Database container and CI (Practices 9, 10, 11 and 12, Part 5)

One command builds the database of the *Sistema de Comandas* (with views, history table, audit trigger and stored procedures), loads the university database, runs every query of Parts 1 and 3 and ends with the tests of Part 4. It exits with a non-zero code if any test fails.

![CI](https://github.com/Actronix09/BD-Sistema-de-Comandas/actions/workflows/practica9-12.yml/badge.svg)

## Run it

From the root of a fresh clone, with Docker and Docker Compose v2:

```bash
docker compose -f entorno/practica9-12/compose.yaml up --exit-code-from consultas
```

(`--exit-code-from` already implies `--abort-on-container-exit`: when `consultas` finishes, `db` is stopped.) It needs no `.env` and asks for nothing. The first run takes a few minutes because it loads about 62,000 rows; the command stops by itself and returns `0` when everything worked.

## What happens

| Service | Container | What it does |
| :-- | :-- | :-- |
| `db` | `comandas-p912-db` | PostgreSQL 16.4 on port **5435**. On an empty volume, [`initdb/10-armar-base.sh`](initdb/10-armar-base.sh) runs the schema, migrations 001 to 003 and 099, the data load, migration 004 and then migrations 005 to 008 and 100; [`initdb/20-universidad.sh`](initdb/20-universidad.sh) creates `universidad_avanzada` from its dump |
| `consultas` | `comandas-p912-consultas` | Waits until `db` is healthy and runs [`correr-todo.sh`](correr-todo.sh), in this order |

`correr-todo.sh` runs:

1. The relax schema, regenerated with a **copy** of `exportar-grupo.sh` in a temporary folder, so the versioned `grupo.txt` is never touched.
2. Part 1: the relational calculus queries ([`calculo/correr.sh`](../../sql/practica9-12/calculo/correr.sh)).
3. Part 3.1: the 30 queries ([`consultas/correr.sh`](../../sql/practica9-12/consultas/correr.sh)), each one with its question and its result.
4. Part 3.2: [`cuestionario-21-40.sql`](../../sql/practica9-12/cuestionario-21-40.sql) against `universidad_avanzada`.
5. Part 3.3: [`3.3-rendimiento.sql`](../../sql/practica9-12/rendimiento/3.3-rendimiento.sql), the 300,000-row experiment (about 30 seconds). It leaves the table `comanda_masiva` in the container database.
6. Part 4: [`pruebas/correr.sh`](../../sql/practica9-12/pruebas/correr.sh), the six tests (22, 24, 41, 42, 43 and 44). Each one rolls back what it does.

The archiving of exercise 2.4 only runs as a test (`24-archivar.sql`, which ends in `ROLLBACK`). The container never confirms it.

## What you should see

While `db` initializes (first run only), its log shows each step:

```text
comandas-p912-db  | ==> 1. Esquema
comandas-p912-db  | ==> 2. Migraciones 001 a 003 y 099 (permisos)
comandas-p912-db  | ==> 3. Carga de los datos
comandas-p912-db  | ==> 4. Migración 004 (normalización) sobre la base poblada
comandas-p912-db  | ==> 5. Migraciones desde la 005
comandas-p912-db  | ==> Base comandas lista
comandas-p912-db  | ==> universidad_avanzada lista
```

Then `consultas` prints the question and the result of every query, and ends with:

```text
comandas-p912-consultas  | ################ Resumen
comandas-p912-consultas  | Pasaron las 6 pruebas.
comandas-p912-consultas  |
comandas-p912-consultas  | ==> Listo: cálculo, consultas y pruebas sin errores
comandas-p912-consultas exited with code 0
```

If a test fails, the summary says `FALLARON n de 6: ...` and the exit code is `1`. The output of each part is in [`evidencias/practica9-12/`](../../evidencias/practica9-12/).

## Running it again

The data lives in the `comandas-p912_datos` volume, so the next `up` skips the initialization and only runs the queries and tests again. To build everything from scratch:

```bash
docker compose -f entorno/practica9-12/compose.yaml down -v
```

To connect with `psql` while `db` is running: `psql -h localhost -p 5435 -U comandas comandas` (password `comandas_prueba`). These are test credentials; [`.env.example`](.env.example) lists them and shows how to change them.

## Portability (SQLite)

Exercise 2.3 is not part of the container, because it needs `sqlite3` on the host. With `sqlite3` installed and a PostgreSQL that already has the database (for example the one this container leaves running on port 5435):

```bash
PSQL="psql -X -v ON_ERROR_STOP=1 -h localhost -p 5435 -U comandas -d comandas" \
PGPASSWORD=comandas_prueba \
    sql/practica9-12/portabilidad/correr-sqlite.sh
```

It exports the tables, builds them in SQLite, compares the row counts and runs the same five queries in both engines.

## Rebuilding from scratch without Docker Compose

[`2.1-base-desde-cero.sh`](../../sql/practica9-12/2.1-base-desde-cero.sh) drops and creates a database with the same order used here. By default it uses a running PostgreSQL container; with `PSQL="psql -X -q -v ON_ERROR_STOP=1"` and the usual `PG*` variables it connects directly. That direct mode is what the GitHub Actions workflow [`practica9-12.yml`](../../.github/workflows/practica9-12.yml) uses on every Pull Request.

## Use of generative AI

We used Claude (Anthropic) through Claude Code as a writing and coding assistant in these practices: it drafted the SQL scripts, the tests, the documents, the compose file and the workflow, ran them and checked their output. We reviewed every change before committing it, and the design decisions (what to archive, which permissions to take away, what the tests must check) are ours.

## Verification on a clean clone

| Date | Commit | Who | Result |
| :-- | :-- | :-- | :-- |
| 2026-12-11 | [`60d346d`](https://github.com/Actronix09/BD-Sistema-de-Comandas/commit/60d346d) | Hernandez Barrios Samuel Rodrigo | Passed (exit 0): clean clone; all six tests passed. [Docker Desktop screenshot](../../evidencias/practica9-12/5-clon-limpio.png) · [full output](../../evidencias/practica9-12/5-clon-limpio.txt). |
