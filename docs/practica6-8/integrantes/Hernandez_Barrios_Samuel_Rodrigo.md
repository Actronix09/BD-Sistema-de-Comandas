# Trabajo por integrante · Prácticas 6, 7 y 8

**Integrante:** Hernandez Barrios Samuel Rodrigo  
**Boleta:** 2026630008  
**Proyecto:** Sistema de Comandas Profesional

Estas tres consultas son preguntas adicionales sobre el cruce del catálogo del SSN con USGS ComCat. Las preparé para el DW de Sismos y no repiten las consultas del equipo sobre Comandas. El SQL completo y la evidencia están en la sección [Trabajo de Sismos en fuentes alternas](#trabajo-de-sismos-en-fuentes-alternas).

## Consulta I1. Diferencia de profundidad por década y magnitud

**Pregunta.** Entre los pares independientes del SSN y el USGS, ¿cómo cambia por década y rango de magnitud la diferencia absoluta promedio de profundidad?

Primero selecciono los pares de la variante corregida cuya solución USGS es independiente del SSN. Después agrupo por década y rango de magnitud. El mínimo de 20 pares evita comparar grupos con muy pocos datos.

```text
P1 = σ variante='corregida' ∧ independiente=TRUE (dw.v_pares)
Q1 = γ (anio/10)*10 → decada, rango_magnitud;
       COUNT(*) → pares_independientes,
       AVG(ABS(delta_profundidad_km)) → dif_abs_prof_media_km (P1)
     con HAVING COUNT(*) ≥ 20
τ decada ASC, rango_magnitud ASC (Q1)
```

```sql
SELECT (anio / 10) * 10 AS decada,
       rango_magnitud,
       count(*) AS pares_independientes,
       round(avg(abs(delta_profundidad_km))::numeric, 1)
           AS dif_abs_prof_media_km
FROM dw.v_pares
WHERE variante = 'corregida'
  AND independiente IS TRUE
GROUP BY 1, 2
HAVING count(*) >= 20
ORDER BY decada, rango_magnitud;
```

La ejecución completa devuelve **27 grupos**. La salida permite comparar la discrepancia de profundidad entre décadas sin mezclar rangos de magnitud.

## Consulta I2. Diferencia de magnitud por red y tipo

**Pregunta.** ¿Cómo varía la diferencia absoluta promedio de magnitud por red que localizó el evento y tipo de magnitud del USGS?

Agrupo los mismos pares independientes por red de localización y tipo de magnitud. Los valores faltantes se muestran como categorías explícitas; también aquí exijo al menos 20 pares por grupo.

```text
P2 = σ variante='corregida' ∧ independiente=TRUE (dw.v_pares)
Q2 = γ COALESCE(red_localizacion,'(sin red)'),
       COALESCE(tipo_mag_usgs,'(sin tipo)');
       COUNT(*) → pares,
       AVG(ABS(delta_magnitud)) → delta_abs_mag_media (P2)
     con HAVING COUNT(*) ≥ 20
τ pares DESC, red_localizacion ASC, tipo_mag_usgs ASC (Q2)
```

```sql
SELECT coalesce(red_localizacion, '(sin red)') AS red_localizacion,
       coalesce(tipo_mag_usgs, '(sin tipo)') AS tipo_mag_usgs,
       count(*) AS pares,
       round(avg(abs(delta_magnitud))::numeric, 2)
           AS delta_abs_mag_media
FROM dw.v_pares
WHERE variante = 'corregida'
  AND independiente IS TRUE
GROUP BY 1, 2
HAVING count(*) >= 20
ORDER BY pares DESC, red_localizacion, tipo_mag_usgs;
```

La ejecución completa devuelve **11 grupos**. Ordenarlos por cantidad primero muestra cuánta evidencia respalda cada comparación y luego permite revisar las diferencias medias.

## Consulta I3. Sismos USGS de magnitud 6 o más

**Pregunta.** ¿Qué sismos USGS de magnitud 6 o mayor tienen contraparte en el almacén del SSN y cuál es el estado del cruce corregido?

Uso una reunión externa izquierda para conservar los sismos del USGS aunque falte una fila de cruce. Así puedo distinguir los que tienen contraparte, los que aparecen solo en USGS, los que están fuera de la cobertura SSN y los que no tienen fila de cruce.

```text
U3 = σ id_fuente=2 ∧ magnitud≥6.0 (dw.dim_sismo)
J3 = U3 ⟕ id_sismo=id_sismo_usgs ∧ variante='corregida'
       (dw.fact_cruce_sismo)
Q3 = π id_externo, fecha_hora_utc, magnitud, tipo_magnitud,
       lugar, resultado (J3)
τ magnitud DESC, fecha_hora_utc ASC (Q3)
```

```sql
SELECT u.id_externo AS id_usgs,
       u.fecha_hora_utc,
       u.magnitud,
       u.tipo_magnitud,
       u.lugar,
       CASE f.resultado
           WHEN 'ambas' THEN 'Con contraparte SSN'
           WHEN 'solo_usgs' THEN 'Solo USGS'
           WHEN 'fuera_de_cobertura' THEN 'Fuera de cobertura SSN'
           ELSE 'Sin fila de cruce'
       END AS estado_cruce
FROM dw.dim_sismo AS u
LEFT JOIN dw.fact_cruce_sismo AS f
       ON f.id_sismo_usgs = u.id_sismo
      AND f.variante = 'corregida'
WHERE u.id_fuente = 2
  AND u.magnitud >= 6.0
ORDER BY u.magnitud DESC, u.fecha_hora_utc;
```

El `CASE` del SQL traduce el resultado a etiquetas legibles. La ejecución completa devuelve **464 sismos**. La reunión externa conserva el catálogo consultado aunque un evento no tenga correspondencia en la tabla de cruces.

## Descomposición explicada: `bar_cocina` y `estacion`

Elegí la descomposición de `bar_cocina` que se desarrolla en [normalizacion.md](../normalizacion.md#la-descomposición-de-bar_cocina). La relación original tenía una fila por persona con preparación y guardaba `estado` junto a `id_usuario`, `rol` y `estacion_asignada`.

El problema es que `estado` describe la disponibilidad de la estación completa, no una característica individual de cada persona. Las dependencias son `id_usuario → estacion_asignada` y `estacion_asignada → estado`; por transitividad, el identificador de la persona determinaba un estado repetido para todas las personas de su estación. En los datos eso producía contradicciones: en la barra había 6 personas con estado ocupado y 14 desocupado; en la cocina, 12 ocupado y 13 desocupado. No se podía saber el estado único de la estación a partir de esas filas.

Se separó el determinante con el atributo que determina:

```text
R1 = bar_cocina (id_usuario, rol, estacion_asignada)
R2 = estacion   (estacion, estado)
```

La reunión de las tablas reconstruye la información de cada persona y su estación: el atributo compartido es `estacion_asignada` en `R1` y corresponde a la clave `estacion` de `R2`. Por eso la descomposición es sin pérdida. Las dependencias también quedan comprobables dentro de una sola tabla: `id_usuario → estacion_asignada` y `∅ → rol` en `R1`, y `estacion → estado` en `R2`.

La migración 004 aplicó la separación sobre los datos poblados. Para resumir los estados incompatibles por persona, la regla elegida marca una estación desocupada si al menos una persona está desocupada, porque aún puede recibir una comanda. Después del cambio siguieron las 45 personas y las 36,906 comandas preparadas; el estado quedó guardado una sola vez por estación.

## Trabajo de Sismos en fuentes alternas

El análisis de las tres consultas forma parte del DW de Sismos que cruza el catálogo del SSN con USGS ComCat. La documentación, los scripts y las evidencias originales están en la rama `practica6-8` del repositorio [Actronix09/fuentes-alternas](https://github.com/Actronix09/fuentes-alternas/tree/practica6-8/sismos-usgs/practicas-6-8):

- [Documento de las consultas I1–I3](https://github.com/Actronix09/fuentes-alternas/blob/practica6-8/sismos-usgs/practicas-6-8/consultas-individuales.md)
- [SQL completo](https://github.com/Actronix09/fuentes-alternas/blob/practica6-8/sismos-usgs/practicas-6-8/consultas-individuales.sql)
- [Resultados completos de PostgreSQL](https://github.com/Actronix09/fuentes-alternas/blob/practica6-8/sismos-usgs/practicas-6-8/evidencia/resultados-individuales.txt)
- [Resultados y capturas de RelaX](https://github.com/Actronix09/fuentes-alternas/tree/practica6-8/sismos-usgs/practicas-6-8/evidencia)

**Firma:** Hernandez Barrios Samuel Rodrigo · 11-Diciembre-2026
