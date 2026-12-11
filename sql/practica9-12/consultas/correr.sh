#!/usr/bin/env bash
# =====================================================================
#  correr.sh — Corre en orden las consultas del Ejercicio 3.1
#  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
#
#      sql/practica9-12/consultas/correr.sh
#
#  De cada consulta muestra la pregunta y el resultado que devuelve
#  PostgreSQL. Corre sobre la base del proyecto (esquema public). La
#  conexión sale de las variables de libpq (PGHOST, PGUSER, PGDATABASE,
#  PGPASSWORD) o se puede sustituir el comando completo en PSQL:
#
#      PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas" \
#          sql/practica9-12/consultas/correr.sh
# =====================================================================
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PSQL="${PSQL:-psql}"

for consulta in "$DIR"/[0-9][0-9]-*.sql; do
    # shellcheck disable=SC2086
    $PSQL -X -q -v ON_ERROR_STOP=1 -P footer=on -P null='(nulo)' < "$consulta"
done
