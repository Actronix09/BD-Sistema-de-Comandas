-- =====================================================================
--  21-meseros-del-evento-92.sql — Subconsulta en WHERE: IN con varias filas
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 21. ¿Cómo se llaman los meseros que tuvieron mesa en el evento 92?'
\echo

SELECT id_usuario, nombre
  FROM usuario
 WHERE id_usuario IN (SELECT id_mesero
                        FROM mesa
                       WHERE numero_evento = 92)
 ORDER BY id_usuario;
