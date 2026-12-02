-- =====================================================================
--  1.2-dependencias.sql — ¿La base poblada cumple las dependencias de F?
--  Prácticas 6, 7 y 8 · Ejercicio 1.2 · Bases de Datos (3CV4)
--
--  Las dependencias salen de las reglas del negocio, no de los datos. Este
--  script solo revisa que los datos no las contradigan, y muestra los casos
--  en que una regla NO es dependencia aunque los datos lo parezcan.
--
--  Para cada X → Y cuenta los valores de X que aparecen con más de un Y.
--  Si da 0, los datos cumplen la dependencia.
--
--  Solo lee: no modifica nada. Se corre sobre la base poblada de la
--  Práctica 4 (comandas_carga):
--      docker exec -i practica1-postgres psql -X -U pg-practica1 \
--          -d comandas_carga -f - < practica6-8/verificaciones/1.2-dependencias.sql
--
--  La salida se guarda en practica6-8/evidencias/1.2-dependencias.txt.
-- =====================================================================

\pset footer off

\echo '== Dependencias de F que no salen de la clave primaria'
\echo '-- violaciones = valores del lado izquierdo con más de un valor del lado derecho'
SELECT 'usuario: usuario → id_usuario' AS dependencia,
       (SELECT count(*) FROM (SELECT usuario FROM usuario
                               GROUP BY usuario HAVING count(DISTINCT id_usuario) > 1) t) AS violaciones
UNION ALL
SELECT 'usuario: fecha_nacimiento → día, mes, año',
       (SELECT count(*) FROM (SELECT fecha_nacimiento FROM usuario GROUP BY fecha_nacimiento
                               HAVING count(DISTINCT (fecha_nacimiento_dia, fecha_nacimiento_mes, fecha_nacimiento_anio)) > 1) t)
UNION ALL
SELECT 'evento: fecha → día, mes, año',
       (SELECT count(*) FROM (SELECT fecha FROM evento GROUP BY fecha
                               HAVING count(DISTINCT (fecha_dia, fecha_mes, fecha_anio)) > 1) t)
UNION ALL
SELECT 'cuenta: folio → numero_evento, numero_mesa, secuencial',
       (SELECT count(*) FROM (SELECT folio FROM cuenta GROUP BY folio
                               HAVING count(DISTINCT (numero_evento, numero_mesa, secuencial)) > 1) t)
UNION ALL
SELECT 'producto: nombre → id_producto',
       (SELECT count(*) FROM (SELECT nombre FROM producto
                               GROUP BY nombre HAVING count(DISTINCT id_producto) > 1) t)
UNION ALL
SELECT 'ingrediente: nombre → id_ingrediente',
       (SELECT count(*) FROM (SELECT nombre FROM ingrediente
                               GROUP BY nombre HAVING count(DISTINCT id_ingrediente) > 1) t)
UNION ALL
SELECT 'comanda: fecha_hora → día, mes, año, hora',
       (SELECT count(*) FROM (SELECT fecha_hora FROM comanda GROUP BY fecha_hora
                               HAVING count(DISTINCT (fecha_hora_dia, fecha_hora_mes, fecha_hora_anio, fecha_hora_hora)) > 1) t)
UNION ALL
SELECT 'pago: fecha_hora → día, mes, año, hora',
       (SELECT count(*) FROM (SELECT fecha_hora FROM pago GROUP BY fecha_hora
                               HAVING count(DISTINCT (fecha_hora_dia, fecha_hora_mes, fecha_hora_anio, fecha_hora_hora)) > 1) t)
UNION ALL
SELECT 'anticipo: fecha → día, mes, año',
       (SELECT count(*) FROM (SELECT fecha FROM anticipo GROUP BY fecha
                               HAVING count(DISTINCT (fecha_dia, fecha_mes, fecha_anio)) > 1) t);

\echo '== bar_cocina: estacion_asignada → estado (el diccionario dice que estado es de la estación)'
SELECT estacion_asignada, estado, count(*) AS personas
  FROM bar_cocina
 GROUP BY estacion_asignada, estado
 ORDER BY estacion_asignada, estado;

\echo '== Reglas que NO son dependencias, aunque los datos parezcan cumplirlas'
\echo '-- 1. fecha → numero_evento: "se suele atender un único evento a la vez" (suele, no siempre)'
SELECT count(*) AS fechas_con_mas_de_un_evento
  FROM (SELECT fecha FROM evento GROUP BY fecha HAVING count(*) > 1) t;

\echo '-- 2. cuenta → id_mesero de la comanda: "una mesa puede ser atendida por más de un mesero"'
SELECT count(*) AS cuentas_con_mas_de_un_mesero
  FROM (SELECT numero_evento, secuencial FROM comanda
         GROUP BY numero_evento, secuencial HAVING count(DISTINCT id_mesero) > 1) t;

\echo '-- 3. id_producto → precio_cobrado: los precios "cambian por temporada"'
SELECT count(*) AS productos_cobrados_a_mas_de_un_precio
  FROM (SELECT id_producto FROM comanda
         GROUP BY id_producto HAVING count(DISTINCT precio_cobrado) > 1) t;

\echo '-- 4. (numero_evento, id_producto) → cantidad_acordada en acuerdo: el mismo producto'
\echo '--    puede venir en dos paquetes del mismo evento, cada uno con su cantidad'
\echo '--    (comandas_carga no tiene la migración 003, así que modo_cobro no se puede revisar aquí)'
SELECT count(*) AS productos_en_dos_paquetes_del_mismo_evento,
       count(*) FILTER (WHERE cantidades > 1) AS con_cantidades_distintas
  FROM (SELECT numero_evento, id_producto, count(DISTINCT cantidad_acordada) AS cantidades FROM acuerdo
         GROUP BY numero_evento, id_producto HAVING count(*) > 1) t;

\echo '-- 5. (numero_evento, numero_mesa, nombre) → secuencial en cuenta: el nombre solo es único'
\echo '--    entre las cuentas ABIERTAS de la mesa (índice parcial ux_cuenta_nombre_abierta)'
SELECT count(*) AS nombres_repetidos_en_una_mesa
  FROM (SELECT numero_evento, numero_mesa, lower(nombre) FROM cuenta
         GROUP BY 1, 2, 3 HAVING count(*) > 1) t;
