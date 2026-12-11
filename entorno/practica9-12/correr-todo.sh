#!/bin/bash
# =====================================================================
#  correr-todo.sh — Lo que corre el servicio «consultas» del contenedor
#  Prácticas 9, 10, 11 y 12 · Parte 5 · Bases de Datos (3CV4)
#
#  Espera a que las bases estén listas (depends_on: service_healthy) y luego:
#    1. Regenera el esquema relax (la muestra del cálculo relacional) sin tocar
#       el grupo.txt versionado.
#    2. Parte 1: las consultas en cálculo de tuplas, con su resultado.
#    3. Parte 3: las 30 consultas (3.1), el cuestionario 21-40 sobre
#       universidad_avanzada (3.2) y el 3.3 (rendimiento, unos 30 segundos).
#    4. Parte 4: las pruebas. Si alguna falla, el script termina con código 1.
#  No pide nada. El archivado del 2.4 solo corre como prueba (24-archivar.sql),
#  que se revierte: el contenedor no confirma el archivado.
#  La conexión sale de PGHOST, PGUSER, PGPASSWORD y PGDATABASE.
# =====================================================================
set -euo pipefail

P912=/comandas/sql/practica9-12
UNIVERSIDAD="${UNIVERSIDAD:-universidad_avanzada}"
export UNIVERSIDAD

echo "==> Esquema relax (muestra para el cálculo relacional)"
# exportar-grupo.sh siempre escribe grupo.txt junto a sí mismo: se corre una copia
# en una carpeta temporal para no cambiar el archivo versionado.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp /comandas/sql/practica6-8/relax/exportar-grupo.sh /comandas/sql/practica6-8/relax/exportar-grupo.sql "$tmp/"
bash "$tmp/exportar-grupo.sh"

echo
echo "==> Parte 1: consultas en cálculo relacional"
echo
"$P912/calculo/correr.sh"

echo
echo "==> Parte 3.1: las 30 consultas sobre la base de comandas"
echo
"$P912/consultas/correr.sh"

echo
echo "==> Parte 3.2: cuestionario 21-40 sobre $UNIVERSIDAD"
echo
psql -X -q -v ON_ERROR_STOP=1 -P null='(nulo)' -d "$UNIVERSIDAD" -f "$P912/cuestionario-21-40.sql"

echo
echo "==> Parte 3.3: rendimiento (300,000 comandas, con y sin índice)"
echo
psql -a -X -v ON_ERROR_STOP=1 -f "$P912/rendimiento/3.3-rendimiento.sql"

echo
echo "==> Parte 4: pruebas (si alguna falla, el contenedor termina con error)"
echo
"$P912/pruebas/correr.sh"

echo
echo "==> Listo: cálculo, consultas y pruebas sin errores"
