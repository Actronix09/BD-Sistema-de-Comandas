-- =====================================================================
--  02-cajeros-de-todas-las-graduaciones.sql — División
--  Prácticas 6, 7 y 8 · Trabajo por integrante · Damas Garnica Adrian
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt.
--  Las líneas con sangría del \echo son la expresión que se pega tal cual
--  en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== I2. ¿Qué cajeros cobraron en todos los eventos de graduación?'
\echo
\echo '   graduaciones = π numero_evento (σ tipo_evento = ''Graduación'' (evento))'
\echo '   cobros = π id_cajero, numero_evento (pago)'
\echo '   π id_cajero, nombre ((cobros ÷ graduaciones) ⋈ id_cajero = id_usuario usuario)'
\echo

-- SQL no tiene división: un cajero entra si no existe una graduación en
-- la que no haya registrado ningún pago (doble NOT EXISTS).
SELECT u.id_usuario AS id_cajero, u.nombre
  FROM usuario u
 WHERE EXISTS (SELECT 1 FROM pago p WHERE p.id_cajero = u.id_usuario)
   AND NOT EXISTS (
         SELECT 1
           FROM evento e
          WHERE e.tipo_evento = 'Graduación'
            AND NOT EXISTS (
                  SELECT 1
                    FROM pago p
                   WHERE p.id_cajero = u.id_usuario
                     AND p.numero_evento = e.numero_evento))
 ORDER BY u.id_usuario;
