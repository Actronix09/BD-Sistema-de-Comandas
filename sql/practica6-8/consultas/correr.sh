#!/usr/bin/env bash
# =====================================================================
#  correr.sh — Corre en orden las consultas del 2.2 sobre la muestra
#  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
#
#      sql/practica6-8/consultas/correr.sh
#
#  De cada consulta muestra la pregunta, la expresión en álgebra y el
#  resultado que devuelve PostgreSQL. Necesita el esquema relax, que deja
#  relax/exportar-grupo.sh. La conexión es la misma que la del
#  exportador: variables de libpq o el comando completo en PSQL.
# =====================================================================
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PSQL="${PSQL:-psql}"

for consulta in "$DIR"/[0-9][0-9]-*.sql; do
    # shellcheck disable=SC2086
    $PSQL -X -q -v ON_ERROR_STOP=1 -P footer=on -P null='(nulo)' < "$consulta"
done
