#!/bin/bash
# =====================================================================
#  10-armar-base.sh — Arma la base normalizada al crear el volumen
#  Prácticas 6, 7 y 8 · Parte 4 · Bases de Datos (3CV4)
#
#  Lo corre la imagen de PostgreSQL desde /docker-entrypoint-initdb.d, solo
#  cuando el volumen está vacío. Orden de la práctica:
#    1. Esquema de la Práctica 3.
#    2. Migraciones 001 a 003 y 099 (los permisos).
#    3. Carga de las Prácticas 4 y 5 (sql/carga/poblar.sql).
#    4. Al final, la migración de normalización 004, sobre la base ya poblada,
#       para que se vea que los renglones se movieron y no se volvieron a cargar.
# =====================================================================
set -euo pipefail

SQL=/comandas/sql
psql_base() { psql -X -q -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" "$@"; }

echo "==> 1. Esquema de la Práctica 3"
psql_base -f "$SQL/esquema.sql"

echo "==> 2. Migraciones"
for migracion in "$SQL"/migraciones/*.sql; do
    nombre="$(basename "$migracion")"
    numero=$((10#${nombre%%-*}))
    # La 004 es la de normalización: va después de la carga. Las 005 en adelante
    # son de las Prácticas 9 a 12 y no corren en este contenedor (la 099 sí).
    [ "$numero" -eq 4 ] && continue
    [ "$numero" -ge 5 ] && [ "$numero" -ne 99 ] && continue
    echo "    $nombre"
    psql_base -f "$migracion"
done

echo "==> 3. Carga de las Prácticas 4 y 5"
# poblar.sql lee los CSV de /tmp/poblar/datos
rm -rf /tmp/poblar && mkdir -p /tmp/poblar
cp -r "$SQL/datos/generados" /tmp/poblar/datos
psql_base -f "$SQL/carga/poblar.sql"
rm -rf /tmp/poblar

echo "==> 4. Migración de normalización (004) sobre la base poblada"
psql_base -f "$SQL/practica6-8/1.3-estacion.sql"
psql_base -f "$SQL/migraciones/004-estacion.sql"
psql_base -f "$SQL/practica6-8/1.3-estacion.sql"

echo "==> Base lista"
