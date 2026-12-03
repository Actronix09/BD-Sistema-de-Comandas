-- =====================================================================
--  08-mesero-de-cada-cuenta.sql — Reunión natural
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 08. ¿Qué mesero atiende cada cuenta?'
\echo
\echo '   π numero_evento, numero_mesa, id_mesero, folio, nombre (mesa ⋈ cuenta)'
\echo

-- La reunión natural iguala todos los atributos con el mismo nombre:
-- aquí numero_evento y numero_mesa. Las mesas sin cuentas se pierden.
SELECT numero_evento, numero_mesa, id_mesero, folio, nombre
  FROM mesa NATURAL JOIN cuenta
 ORDER BY numero_evento, folio;
