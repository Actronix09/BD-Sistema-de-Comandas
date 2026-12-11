#!/bin/bash
# =====================================================================
#  consultas.sh — Lo que corre el servicio «consultas» del contenedor
#  Prácticas 6, 7 y 8 · Parte 4 · Bases de Datos (3CV4)
#
#  Espera a que la base esté lista (depends_on: service_healthy) y luego:
#    1. Regenera el grupo de RelaX desde la base. Deja la muestra en el
#       esquema relax, que es sobre el que corren las consultas.
#    2. Corre las 13 consultas del 2.2 en orden: pregunta, expresión en
#       álgebra y resultado.
#  La conexión sale de PGHOST, PGUSER, PGPASSWORD y PGDATABASE.
# =====================================================================
set -euo pipefail

P68=/comandas/sql/practica6-8

echo "==> Grupo de RelaX"
"$P68/relax/exportar-grupo.sh"

echo
echo "==> Consultas en álgebra relacional (ejercicio 2.2)"
echo
"$P68/consultas/correr.sh"

echo "==> Listo: 13 consultas sin errores y grupo de RelaX regenerado"
