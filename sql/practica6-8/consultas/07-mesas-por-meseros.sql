-- =====================================================================
--  07-mesas-por-meseros.sql — Producto cartesiano
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 07. ¿Qué sale de combinar cada mesa con cada mesero, sin condición?'
\echo
\echo '   mesa ⨯ mesero'
\echo

-- 10 mesas × 10 meseros = 100 filas; solo 10 tienen sentido (id_mesero = id_usuario).
SELECT *
  FROM mesa CROSS JOIN mesero
 ORDER BY numero_evento, numero_mesa, id_usuario;
