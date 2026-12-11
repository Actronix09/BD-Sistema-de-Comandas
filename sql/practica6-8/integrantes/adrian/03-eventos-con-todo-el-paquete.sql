-- =====================================================================
--  03-eventos-con-todo-el-paquete.sql — División
--  Prácticas 6, 7 y 8 · Trabajo por integrante · Damas Garnica Adrian
--
--  Corre sobre la muestra del esquema relax, la misma de relax/grupo.txt
--  (la deja relax/exportar-grupo.sh). Las líneas con sangría del \echo
--  son la expresión que se pega tal cual en RelaX.
-- =====================================================================
SET search_path = relax;

\echo '== 3. ¿Qué eventos acordaron todos los productos que incluye el Paquete Plata (el paquete 2)?'
\echo
\echo '   plata = π id_producto (σ numero_paquete = 2 (paquete_producto))'
\echo '   π numero_evento, tipo_evento, numero_asistentes (evento ⋈ (π numero_evento, id_producto (acuerdo) ÷ plata))'
\echo

-- SQL no tiene división: un evento entra si no existe un producto del
-- paquete 2 que le falte en sus acuerdos (doble NOT EXISTS).
SELECT e.numero_evento, e.tipo_evento, e.numero_asistentes
  FROM evento e
 WHERE NOT EXISTS (
         SELECT 1
           FROM paquete_producto pp
          WHERE pp.numero_paquete = 2
            AND NOT EXISTS (
                  SELECT 1
                    FROM acuerdo a
                   WHERE a.numero_evento = e.numero_evento
                     AND a.id_producto = pp.id_producto))
 ORDER BY e.numero_evento;
