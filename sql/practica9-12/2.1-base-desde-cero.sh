#!/usr/bin/env bash
# =====================================================================
#  2.1-base-desde-cero.sh — Borra y vuelve a crear la base completa
#  Prácticas 9 a 12 · Ejercicio 2.1 · Bases de Datos (3CV4)
#
#  Un solo comando: DROP DATABASE, CREATE DATABASE, esquema, migraciones en
#  orden, carga de los datos y, al final, el conteo de renglones de cada
#  tabla. No pide nada, y se puede repetir las veces que se quiera.
#
#      sql/practica9-12/2.1-base-desde-cero.sh
#
#  Orden (el mismo del contenedor de las Prácticas 6, 7 y 8, más las
#  migraciones nuevas):
#    1. Esquema (sql/esquema.sql).
#    2. Migraciones 001 a 003, y 099 (los permisos).
#    3. Carga de los datos (sql/carga/poblar.sql).
#    4. Migración 004 (normaliza bar_cocina), sobre la base ya poblada.
#    5. Las migraciones desde la 005, en orden de nombre (la 099 ya corrió).
#
#  Variables (con su valor por omisión):
#    BASE         comandas_desde_cero  la base que se borra y se crea
#    MOTOR        docker               docker o podman; el psql corre dentro del contenedor
#    CONTENEDOR   practica1-postgres
#    ADMIN        pg-practica1         superusuario con que se conecta
#    PSQL         (vacío)              si se define, se usa este comando en lugar del
#                                      contenedor: conexión directa con las variables
#                                      PGHOST, PGPORT, PGUSER y PGPASSWORD. Ejemplo:
#                                      PSQL="psql -X -q -v ON_ERROR_STOP=1" PGHOST=localhost …
#    DATOS        sql/datos/generados  carpeta con los CSV
#
#  La salida de la segunda corrida está en evidencias/practica9-12/2.1-segunda-corrida.txt.
# =====================================================================

set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

BASE="${BASE:-comandas_desde_cero}"
MOTOR="${MOTOR:-docker}"
CONTENEDOR="${CONTENEDOR:-practica1-postgres}"
ADMIN="${ADMIN:-pg-practica1}"
DATOS="${DATOS:-$RAIZ/sql/datos/generados}"
PSQL="${PSQL:-}"

case "$BASE" in
    postgres|template0|template1|comandas|comandas_pruebas)
        echo "Este script no borra la base $BASE. Use otra en BASE." >&2
        exit 2
        ;;
esac
if ! [[ "$BASE" =~ ^[a-z_][a-z0-9_]*$ ]]; then
    echo "BASE no es un nombre válido: $BASE" >&2
    exit 2
fi

# Los tres modos de llegar al servidor comparten estas funciones:
#   psql_en BASE [args…]   corre psql contra esa base; el SQL entra por la entrada estándar
#   al_servidor …          corre un comando donde está el psql (el contenedor o esta máquina)
#   subir ORIGEN DESTINO   deja ORIGEN (de esta máquina) en DESTINO, donde está el psql
if [ -n "$PSQL" ]; then
    # shellcheck disable=SC2086
    psql_en() { local base="$1"; shift; $PSQL -d "$base" "$@"; }
    al_servidor() { "$@"; }
    subir() { cp -r "$1" "$2"; }
else
    psql_en() { local base="$1"; shift; "$MOTOR" exec -i "$CONTENEDOR" psql -X -q -v ON_ERROR_STOP=1 -U "$ADMIN" -d "$base" "$@"; }
    al_servidor() { "$MOTOR" exec "$CONTENEDOR" "$@"; }
    subir() { "$MOTOR" cp "$1" "$CONTENEDOR:$2" > /dev/null; }
    if ! "$MOTOR" exec "$CONTENEDOR" pg_isready -q > /dev/null 2>&1; then
        echo "El contenedor $CONTENEDOR no está listo." >&2
        exit 2
    fi
fi

aplicar() {
    echo "    $(basename "$1")"
    psql_en "$BASE" -f - < "$1"
}

echo "==> 1. Borrar y crear la base $BASE"
psql_en postgres -c "DROP DATABASE IF EXISTS \"$BASE\" WITH (FORCE);"
psql_en postgres -c "CREATE DATABASE \"$BASE\" ENCODING 'UTF8';"

echo "==> 2. Esquema y migraciones 001 a 003, y 099 (permisos)"
aplicar "$RAIZ/sql/esquema.sql"
permisos=""
posteriores=()
for migracion in "$RAIZ"/sql/migraciones/*.sql; do
    [ -e "$migracion" ] || continue
    numero=$((10#$(basename "$migracion" | cut -d- -f1)))
    if   [ "$numero" -le 3 ];  then aplicar "$migracion"
    elif [ "$numero" -eq 99 ]; then permisos="$migracion"
    elif [ "$numero" -ge 5 ];  then posteriores+=("$migracion")
    fi    # la 004 va después de la carga
done
[ -n "$permisos" ] && aplicar "$permisos"

echo "==> 3. Carga de los datos"
# poblar.sql lee los CSV de /tmp/poblar/datos, del lado del psql.
al_servidor rm -rf /tmp/poblar
al_servidor mkdir -p /tmp/poblar
subir "$DATOS" /tmp/poblar/datos
psql_en "$BASE" -f - < "$RAIZ/sql/carga/poblar.sql" > /dev/null
# poblar.sql revierte la carga si rechaza algo, pero termina bien: se revisa el archivo.
# Si hay rechazos, la carga se revirtió y nada de lo que sigue tiene sentido.
rechazos="$(al_servidor cat /tmp/poblar/rechazos.csv | wc -l)"
al_servidor rm -rf /tmp/poblar
if [ "$rechazos" -gt 1 ]; then
    echo "La carga rechazó renglones y se revirtió; nada se cargó." >&2
    exit 1
fi

echo "==> 4. Migración 004 (normalización) sobre la base poblada"
aplicar "$RAIZ/sql/migraciones/004-estacion.sql"

echo "==> 5. Migraciones desde la 005"
for migracion in "${posteriores[@]+"${posteriores[@]}"}"; do
    aplicar "$migracion"
done

echo "==> 6. Renglones por tabla (count(*) en este momento)"
psql_en "$BASE" -P footer=off -P pager=off <<'SQL'
WITH conteo AS (
    SELECT table_name AS tabla,
           (xpath('/row/n/text()',
                  query_to_xml(format('SELECT count(*) AS n FROM %I.%I', table_schema, table_name), false, true, '')
           ))[1]::text::BIGINT AS renglones
      FROM information_schema.tables
     WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
)
SELECT tabla, renglones
  FROM (SELECT tabla, renglones, 0 AS orden FROM conteo
        UNION ALL
        SELECT 'TOTAL', sum(renglones), 1 FROM conteo) t
 ORDER BY orden, tabla;
SQL

echo "==> Base $BASE lista"
