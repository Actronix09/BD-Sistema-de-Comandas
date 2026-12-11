#!/usr/bin/env bash
# =====================================================================
#  correr.sh — Corre en orden las pruebas de la Parte 4
#  Prácticas 9, 10, 11 y 12 · Bases de Datos (3CV4)
#
#      sql/practica9-12/pruebas/correr.sh
#
#  Corre cada sql/practica9-12/pruebas/NN-*.sql, en orden de nombre, con
#  psql -X -v ON_ERROR_STOP=1. Cada prueba lanza un error si algo no sale como
#  debe; el script sigue con las demás y termina con código 1 si alguna falló
#  (0 si todas pasaron). Todas dejan los datos como estaban (BEGIN ... ROLLBACK),
#  así que se pueden repetir.
#
#  Convención de bases:
#    · Una prueba cuyo nombre contiene "inscritos" (41-inscritos.sql) va contra la
#      base de la universidad, que da la variable UNIVERSIDAD (por omisión
#      universidad_avanzada). Antes de correrla se aplican, en orden, los
#      archivos sql/practica9-12/universidad/4.1-*.sql (son idempotentes).
#    · Las demás (22-vistas, 24-archivar, 42-disparadores, 43-procedimientos,
#      44-permisos, ...) van contra la base del Sistema de Comandas, la que
#      indique la conexión.
#
#  Conexión: variables de libpq (PGHOST, PGPORT, PGUSER, PGDATABASE, PGPASSWORD),
#  o el comando completo en PSQL, por ejemplo:
#
#      PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas" \
#      UNIVERSIDAD=universidad_avanzada sql/practica9-12/pruebas/correr.sh
#
#  Las pruebas se leen por la entrada estándar para que funcionen también con
#  docker exec. Para la base de la universidad se agrega "-d $UNIVERSIDAD" al
#  final del comando, y psql se queda con el último -d.
# =====================================================================
set -uo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UNI="$(cd "$DIR/../universidad" && pwd)"
PSQL="${PSQL:-psql}"
UNIVERSIDAD="${UNIVERSIDAD:-universidad_avanzada}"

fallidas=()
total=0

ejecutar() {   # ejecutar ARCHIVO [-d BASE]
    local archivo="$1"; shift
    # shellcheck disable=SC2086
    $PSQL -X -v ON_ERROR_STOP=1 -P null='(nulo)' "$@" < "$archivo" 2>&1
}

for prueba in "$DIR"/[0-9][0-9]-*.sql; do
    [ -e "$prueba" ] || continue
    nombre="$(basename "$prueba")"
    total=$((total + 1))
    echo "################ $nombre"
    if [[ "$nombre" == *inscritos* ]]; then
        ok=0
        for preparacion in "$UNI"/4.1-*.sql; do
            ejecutar "$preparacion" -q -d "$UNIVERSIDAD" >/dev/null || ok=1
        done
        if [ "$ok" -eq 0 ]; then
            ejecutar "$prueba" -d "$UNIVERSIDAD" || fallidas+=("$nombre")
        else
            echo "ERROR: no se pudo preparar la base $UNIVERSIDAD"
            fallidas+=("$nombre")
        fi
    else
        ejecutar "$prueba" || fallidas+=("$nombre")
    fi
done

echo "################ Resumen"
if [ "${#fallidas[@]}" -gt 0 ]; then
    echo "FALLARON ${#fallidas[@]} de $total: ${fallidas[*]}"
    exit 1
fi
echo "Pasaron las $total pruebas."
