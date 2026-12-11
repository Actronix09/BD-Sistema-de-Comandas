#!/bin/bash
# =====================================================================
#  20-universidad.sh — Crea universidad_avanzada y carga su volcado
#  Prácticas 9, 10, 11 y 12 · Parte 5 · Bases de Datos (3CV4)
#
#  La usan el cuestionario 21-40 (3.2) y las pruebas de inscritos (4.1).
# =====================================================================
set -euo pipefail

echo "==> Base universidad_avanzada"
psql -X -q -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
     -c "CREATE DATABASE universidad_avanzada ENCODING 'UTF8'"
psql -X -q -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname universidad_avanzada \
     -f /comandas/sql/practica9-12/universidad/universidad_avanzada.sql > /dev/null
echo "==> universidad_avanzada lista"
