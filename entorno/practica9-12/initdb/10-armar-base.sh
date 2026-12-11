#!/bin/bash
# =====================================================================
#  10-armar-base.sh — Arma la base de comandas al crear el volumen
#  Prácticas 9, 10, 11 y 12 · Parte 5 · Bases de Datos (3CV4)
#
#  Lo corre la imagen de PostgreSQL desde /docker-entrypoint-initdb.d, solo
#  cuando el volumen está vacío. La base ya existe y está vacía (la creó la
#  imagen). Es el mismo orden de sql/practica9-12/2.1-base-desde-cero.sh:
#    1. Esquema (sql/esquema.sql).
#    2. Migraciones 001 a 003 y 099 (los permisos).
#    3. Carga de los datos (sql/carga/poblar.sql).
#    4. Migración 004 (normaliza bar_cocina) sobre la base ya poblada.
#    5. Las migraciones desde la 005, en orden de nombre (005 a 008 y 100).
# =====================================================================
set -euo pipefail

SQL=/comandas/sql
psql_base() { psql -X -q -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" "$@"; }

echo "==> 1. Esquema"
psql_base -f "$SQL/esquema.sql"

echo "==> 2. Migraciones 001 a 003 y 099 (permisos)"
posteriores=()
permisos=""
for migracion in "$SQL"/migraciones/*.sql; do
    nombre="$(basename "$migracion")"
    numero=$((10#${nombre%%-*}))
    if   [ "$numero" -le 3 ];  then echo "    $nombre"; psql_base -f "$migracion"
    elif [ "$numero" -eq 99 ]; then permisos="$migracion"
    elif [ "$numero" -ge 5 ];  then posteriores+=("$migracion")
    fi    # la 004 va después de la carga
done
echo "    $(basename "$permisos")"
psql_base -f "$permisos"

echo "==> 3. Carga de los datos"
# poblar.sql lee los CSV de /tmp/poblar/datos
rm -rf /tmp/poblar && mkdir -p /tmp/poblar
cp -r "$SQL/datos/generados" /tmp/poblar/datos
psql_base -f "$SQL/carga/poblar.sql" > /dev/null
# poblar.sql revierte la carga si rechaza algo, pero termina bien: se revisa el archivo.
rechazos="$(wc -l < /tmp/poblar/rechazos.csv)"
rm -rf /tmp/poblar
if [ "$rechazos" -gt 1 ]; then
    echo "La carga rechazó renglones y se revirtió; nada se cargó." >&2
    exit 1
fi

echo "==> 4. Migración 004 (normalización) sobre la base poblada"
psql_base -f "$SQL/migraciones/004-estacion.sql"

echo "==> 5. Migraciones desde la 005"
for migracion in "${posteriores[@]}"; do
    echo "    $(basename "$migracion")"
    psql_base -f "$migracion"
done

echo "==> Base $POSTGRES_DB lista"
