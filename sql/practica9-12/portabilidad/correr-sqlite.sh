#!/usr/bin/env bash
# =====================================================================
#  correr-sqlite.sh — Arma la base en SQLite, carga los datos y corre las
#                     cinco consultas en SQLite y en PostgreSQL
#  Prácticas 9, 10, 11 y 12 · Ejercicio 2.3 · Bases de Datos (3CV4)
#
#  Uso:   ./correr-sqlite.sh
#  Variables opcionales:
#    PSQL  comando de psql que apunta a la base de comandas
#          (por omisión, el contenedor practica1-postgres)
#    DB    archivo SQLite (por omisión uno temporal que se borra al final)
#
#  1. Exporta de PostgreSQL con COPY ... TO STDOUT CSV.
#  2. Crea el esquema (esquema-sqlite.sql) y carga con .import.
#  3. Compara conteos por tabla y ejecuta Q1 a Q5 en los dos gestores.
# =====================================================================
set -euo pipefail
cd "$(dirname "$0")"

PSQL=${PSQL:-docker exec -i practica1-postgres psql -X -v ON_ERROR_STOP=1 -U pg-practica1 -d comandas_p912_c5}
TMP=$(mktemp -d)
DB=${DB:-$TMP/comandas.db}
trap 'rm -rf "$TMP"' EXIT

sqlite3 --version | sed 's/^/SQLite /'
$PSQL -Atc 'SELECT version()'

# ---------------------------------------------------------------------
#  1. Exportar. Se lista cada tabla con su SELECT: las columnas generadas
#     no se exportan (SQLite las recalcula) y las fechas con zona horaria
#     salen en UTC como texto.
# ---------------------------------------------------------------------
exportar() {  # exportar <tabla> <consulta>
    $PSQL -c "COPY ($2) TO STDOUT WITH CSV HEADER" > "$TMP/$1.csv"
}
exportar evento       "SELECT numero_evento, fecha, tipo_evento, numero_asistentes, estado FROM evento ORDER BY 1"
exportar usuario      "SELECT id_usuario, nombre, usuario, rol FROM usuario ORDER BY 1"
exportar mesero       "SELECT id_usuario, rol, turno_asignado FROM mesero ORDER BY 1"
exportar cajero_admin "SELECT id_usuario, rol, nivel_acceso, caja_asignada FROM cajero_admin ORDER BY 1"
exportar estacion     "SELECT estacion, estado FROM estacion ORDER BY 1"
exportar bar_cocina   "SELECT id_usuario, rol, estacion_asignada FROM bar_cocina ORDER BY 1"
exportar mesa         "SELECT numero_evento, numero_mesa, id_mesero FROM mesa ORDER BY 1, 2"
exportar cuenta       "SELECT numero_evento, secuencial, numero_mesa, nombre, estado FROM cuenta ORDER BY 1, 2"
exportar producto     "SELECT id_producto, nombre, descripcion, categoria, precio, id_producto_principal FROM producto ORDER BY 1"
exportar comanda      "SELECT id_comanda, to_char(fecha_hora AT TIME ZONE 'UTC', 'YYYY-MM-DD HH24:MI:SS') AS fecha_hora, precio_cobrado, estado, detalles, numero_evento, secuencial, id_mesero, id_producto, id_bar_cocina, id_cajero_cancela, tipo_cobro FROM comanda ORDER BY 1"
exportar pago         "SELECT numero_pago, monto, forma_pago, to_char(fecha_hora AT TIME ZONE 'UTC', 'YYYY-MM-DD HH24:MI:SS') AS fecha_hora, numero_evento, secuencial, id_cajero, id_mesero_propina, monto_propina FROM pago ORDER BY 1"

# ---------------------------------------------------------------------
#  2. Crear y cargar. .import mete todo como texto y trata el campo vacío
#     como '' (no como NULL), así que primero va a tablas de paso (stg_*)
#     y de ahí se copia con NULLIF(columna, '') para respetar los NULL.
#     Las columnas de cada INSERT salen de la cabecera del CSV.
# ---------------------------------------------------------------------
rm -f "$DB"
sqlite3 "$DB" < esquema-sqlite.sql

{
    echo "PRAGMA foreign_keys = ON;"
    echo ".bail on"
    echo ".mode csv"
    for t in evento usuario mesero cajero_admin estacion bar_cocina mesa cuenta producto comanda pago; do
        echo ".import --csv '$TMP/$t.csv' stg_$t"
    done
    for t in evento usuario mesero cajero_admin estacion bar_cocina mesa cuenta producto comanda pago; do
        cols=$(head -1 "$TMP/$t.csv")
        sel=$(echo "$cols" | awk -F, '{for(i=1;i<=NF;i++) printf "%sNULLIF(%s, '"''"')", (i>1?", ":""), $i}')
        echo "INSERT INTO $t ($cols) SELECT $sel FROM stg_$t;"
        echo "DROP TABLE stg_$t;"
    done
} | sqlite3 "$DB"

# ---------------------------------------------------------------------
#  3. Conteos por tabla en los dos gestores
# ---------------------------------------------------------------------
echo
echo "== Renglones por tabla (PostgreSQL | SQLite)"
printf '%-14s %10s %10s  %s\n' tabla postgres sqlite igual
for t in evento usuario mesero cajero_admin estacion bar_cocina mesa cuenta producto comanda pago; do
    p=$($PSQL -Atc "SELECT count(*) FROM $t")
    s=$(sqlite3 "$DB" "SELECT count(*) FROM $t")
    [ "$p" = "$s" ] && ok=sí || ok=NO
    printf '%-14s %10s %10s  %s\n' "$t" "$p" "$s" "$ok"
done

echo
echo "== Revisión de integridad en SQLite"
sqlite3 "$DB" "PRAGMA foreign_key_check;" | wc -l | sed 's/^/claves foráneas rotas: /'
sqlite3 "$DB" "PRAGMA integrity_check;"

# ---------------------------------------------------------------------
#  4. Las cinco consultas. Se parten por la línea «-- Q<n>» y se corren
#     en los dos gestores; después se normalizan los números a dos
#     decimales (PostgreSQL imprime 120.00 y SQLite 120), se quitan las
#     comillas y los fines de línea de Windows que pone el modo CSV de
#     SQLite, y se comparan.
# ---------------------------------------------------------------------
partir() {  # partir <archivo.sql> <prefijo>
    awk -v pre="$2" '/^-- Q[0-9]/ { f = pre $2 ".sql" } f && !/^--  *=/ { print > f }' "$1"
}
(cd "$TMP" && partir "$OLDPWD/consultas-postgres.sql" pg_ && partir "$OLDPWD/consultas-sqlite.sql" lite_)

normalizar() {
    tr -d '\r"' | awk -F, -v OFS=, '{ for (i = 1; i <= NF; i++) if ($i ~ /^-?[0-9]+(\.[0-9]+)?$/) $i = sprintf("%.2f", $i); print }'
}

iguales=0
for n in 1 2 3 4 5; do
    echo
    echo "================ Q$n: $(head -1 "$TMP/lite_Q$n.sql" | sed 's/^-- Q[0-9] //')"
    echo "-- SQLite"
    sqlite3 -header -csv "$DB" < "$TMP/lite_Q$n.sql" | tee "$TMP/lite_Q$n.out"
    echo "-- PostgreSQL"
    $PSQL --csv < "$TMP/pg_Q$n.sql" | tee "$TMP/pg_Q$n.out"
    if diff <(normalizar < "$TMP/pg_Q$n.out") <(normalizar < "$TMP/lite_Q$n.out") > "$TMP/diff_Q$n.txt"; then
        echo "== Q$n: los resultados COINCIDEN ($(($(wc -l < "$TMP/pg_Q$n.out") - 1)) renglones)"
        iguales=$((iguales + 1))
    else
        echo "== Q$n: los resultados DIFIEREN"
        cat "$TMP/diff_Q$n.txt"
    fi
done
echo
echo "Consultas que coinciden: $iguales de 5"

# ---------------------------------------------------------------------
#  5. Lo que no da error y no es lo mismo. Las cuatro pruebas se hacen en
#     una transacción que se deshace (en los dos gestores).
# ---------------------------------------------------------------------
echo
echo "================ Diferencias que no avisan"
echo "-- 5.1 ILIKE contra LIKE con acentos"
echo "SQLite    : 'Graduación' LIKE 'GRADUACIÓN'  ->  $(sqlite3 "$DB" "SELECT 'Graduación' LIKE 'GRADUACIÓN'")   (1 = verdadero, 0 = falso)"
echo "PostgreSQL: 'Graduación' ILIKE 'GRADUACIÓN' ->  $($PSQL -Atc "SELECT 'Graduación' ILIKE 'GRADUACIÓN'")   (t = verdadero, f = falso)"

echo "-- 5.2 Insertar un evento con asistentes = 'muchos' y fecha = '31 de febrero'"
echo "SQLite:"
sqlite3 -header -column "$DB" <<'SQL'
PRAGMA foreign_keys = ON;
BEGIN;
INSERT INTO evento (fecha, tipo_evento, numero_asistentes) VALUES ('31 de febrero', 'Prueba', 'muchos');
SELECT numero_evento, fecha, fecha_anio, numero_asistentes, typeof(numero_asistentes) AS tipo FROM evento WHERE tipo_evento = 'Prueba';
ROLLBACK;
SQL
echo "PostgreSQL:"
$PSQL -c "BEGIN; INSERT INTO evento (fecha, tipo_evento, numero_asistentes) VALUES ('31 de febrero', 'Prueba', 'muchos'); ROLLBACK;" 2>&1 | sed 's/^/  /' || true

echo "-- 5.3 La misma tabla declarada STRICT (SQLite 3.37 o posterior)"
sqlite3 :memory: <<'SQL' 2>&1 | sed 's/^/  /' || true
CREATE TABLE evento_estricta (numero_evento INTEGER PRIMARY KEY, numero_asistentes INTEGER NOT NULL CHECK (numero_asistentes > 0)) STRICT;
INSERT INTO evento_estricta (numero_asistentes) VALUES ('muchos');
SQL

echo "-- 5.4 Dividir enteros y sumar dinero con decimales"
echo "SQLite    : 5 / 2 = $(sqlite3 "$DB" 'SELECT 5 / 2'),  0.1 + 0.2 = $(sqlite3 "$DB" 'SELECT 0.1 + 0.2'),  (0.1 + 0.2) = 0.3 -> $(sqlite3 "$DB" 'SELECT (0.1 + 0.2) = 0.3')"
echo "PostgreSQL: 5 / 2 = $($PSQL -Atc 'SELECT 5 / 2'),  0.1 + 0.2 = $($PSQL -Atc 'SELECT 0.1 + 0.2'),  (0.1 + 0.2) = 0.3 -> $($PSQL -Atc 'SELECT (0.1 + 0.2) = 0.3')"
