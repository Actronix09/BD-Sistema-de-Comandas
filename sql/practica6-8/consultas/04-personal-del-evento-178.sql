-- =====================================================================
--  04-personal-del-evento-178.sql — Unión
--  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 04. ¿Quién del personal atendió o cobró en el evento 178?'
\echo
\echo '   meseros = ρ id_usuario←id_mesero (π id_mesero (σ numero_evento = 178 (mesa)))'
\echo '   cajeros = ρ id_usuario←id_cajero (π id_cajero (σ numero_evento = 178 (pago)))'
\echo '   π id_usuario, nombre, rol ((meseros ∪ cajeros) ⋈ usuario)'
\echo

SELECT u.id_usuario, u.nombre, u.rol
  FROM (SELECT id_mesero AS id_usuario FROM mesa WHERE numero_evento = 178
        UNION
        SELECT id_cajero FROM pago WHERE numero_evento = 178) AS personal
  JOIN usuario u USING (id_usuario)
 ORDER BY u.rol DESC, u.id_usuario;
