-- =====================================================================
--  04-meseros-con-propina-mayor-a-50.sql — Cálculo de tuplas con ∃ y una comparación
--  Prácticas 9, 10, 11 y 12 · Ejercicio 1.1 · Bases de Datos (3CV4)
--
--  Corre sobre la muestra del esquema relax, la misma de
--  sql/practica6-8/relax/grupo.txt (la deja relax/exportar-grupo.sh).
--  Las líneas con sangría del \echo son la expresión que se pega tal
--  cual en la pestaña TRC de RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 04. ¿Qué meseros recibieron una propina de más de 50 pesos en algún pago?'
\echo
\echo '   { u.id_usuario, u.nombre | usuario(u) and u.rol = ''mesero'' and exists p (pago(p) and p.id_mesero_propina = u.id_usuario and p.monto_propina > 50) }'
\echo

SELECT u.id_usuario, u.nombre
  FROM usuario u
 WHERE u.rol = 'mesero'
   AND EXISTS (SELECT 1
                 FROM pago p
                WHERE p.id_mesero_propina = u.id_usuario
                  AND p.monto_propina > 50)
 ORDER BY u.id_usuario;
