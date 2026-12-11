#!/usr/bin/env bash
# =====================================================================
#  correr.sh — Corre en orden las consultas de la Parte 1 sobre la muestra
#  Prácticas 9, 10, 11 y 12 · Ejercicios 1.1 y 1.3 · Bases de Datos (3CV4)
#
#      sql/practica9-12/calculo/correr.sh
#
#  De cada consulta muestra la pregunta, la expresión en cálculo de
#  tuplas y el resultado que devuelve PostgreSQL. Necesita el esquema
#  relax, que deja sql/practica6-8/relax/exportar-grupo.sh. La conexión
#  es la de libpq (PGHOST, PGPORT, PGUSER, PGDATABASE…) o el comando
#  completo en PSQL, por ejemplo:
#
#      PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_p68" \
#          sql/practica9-12/calculo/correr.sh
# =====================================================================
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PSQL="${PSQL:-psql}"

for consulta in "$DIR"/[0-9][0-9]-*.sql; do
    # shellcheck disable=SC2086
    $PSQL -X -q -v ON_ERROR_STOP=1 -P footer=on -P null='(nulo)' < "$consulta"
done
