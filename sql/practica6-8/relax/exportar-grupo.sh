#!/usr/bin/env bash
# =====================================================================
#  exportar-grupo.sh — Regenera relax/grupo.txt desde la base normalizada
#  Prácticas 6, 7 y 8 · Ejercicio 2.1 · Bases de Datos (3CV4)
#
#      sql/practica6-8/relax/exportar-grupo.sh
#
#  La conexión sale de las variables de libpq (PGHOST, PGDATABASE, PGUSER…).
#  Para usar el psql de un contenedor, se pasa el comando completo en PSQL:
#
#      PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_normalizada" \
#          sql/practica6-8/relax/exportar-grupo.sh
#
#  Deja la muestra en el esquema `relax` de la base y el grupo en grupo.txt.
# =====================================================================
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PSQL="${PSQL:-psql}"

# El SQL entra por la entrada estándar para que funcione igual con un psql
# local que con uno dentro de un contenedor.
# shellcheck disable=SC2086
$PSQL -X -q -At -v ON_ERROR_STOP=1 < "$DIR/exportar-grupo.sql" > "$DIR/grupo.txt.tmp"
mv "$DIR/grupo.txt.tmp" "$DIR/grupo.txt"

echo "grupo.txt: $(grep -c ' = {' "$DIR/grupo.txt") relaciones"
