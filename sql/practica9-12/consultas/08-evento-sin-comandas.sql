-- =====================================================================
--  08-evento-sin-comandas.sql — Funciones agregadas: el conjunto vacío
--  Prácticas 9, 10, 11 y 12 · Ejercicio 3.1 · Bases de Datos (3CV4)
-- =====================================================================
\echo '== 08. ¿Cuánto se ha vendido en el evento 232, que todavía no se celebra?'
\echo

SELECT count(*)              AS comandas,
       sum(precio_cobrado)   AS vendido,
       avg(precio_cobrado)   AS promedio,
       max(precio_cobrado)   AS la_mas_cara
  FROM comanda
 WHERE numero_evento = 232;
