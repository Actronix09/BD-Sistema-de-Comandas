# Pendientes del proyecto

**Actualizado:** 11-Diciembre-2026, después de fusionar el #52, verificar el contenedor 9–12 en un clon limpio y documentar el trabajo individual de Samy

| | |
| :-- | :-- |
| **Equipo** | Adrian ([@Actronix09](https://github.com/Actronix09)) y Samy ([@Samuel-Hdzx07](https://github.com/Samuel-Hdzx07)) |
| **Proyecto propio** | Sistema de Comandas Profesional · landing: <https://actronix09.github.io/BD-Sistema-de-Comandas/> · demo: <https://actronix09.github.io/Sistema-de-Comandas/> |
| **Proyecto asignado** | [`Actronix09/fuentes-alternas`](https://github.com/Actronix09/fuentes-alternas) · versión publicada: <https://actronix09.github.io/fuentes-alternas/>. El profesor lo aceptó siempre que cumpla con lo que pide cada práctica |
| **Exposición** | Exposición 3 (final), el 12-Diciembre |

**Estados:** ✔ listo · ◐ a medias · ✘ sin empezar

---

## Resumen

| Área | Estado | Quién | Lo que falta |
| :-- | :--: | :-- | :-- |
| Prácticas 6, 7 y 8 · proyecto propio | ✔ | Adrian | Fusionado en `main` (#48) |
| Prácticas 9 a 12 · proyecto propio | ✔ | Adrian | Fusionado en `main` (#49); el #50 es el PR que falla a propósito |
| Correcciones de las prácticas anteriores | ◐ | Adrian | Fusionado lo de #47; falta regenerar los PDF de la Práctica 1 (la 5.1 corregida queda fuera del repositorio: ya no se entrega) |
| Proyecto asignado en el README y la landing | ✔ | Samy | Ya apuntan a fuentes alternas y su versión publicada |
| GitHub Pages de fuentes alternas | ✔ | Adrian | Publicado |
| Prácticas 4 y 5 en el proyecto asignado | ◐ | Samy | Restricciones de dominio, auditorías y `integridad-almacen.md` |
| Prácticas 6, 7 y 8 · proyecto asignado | ✔ | Samy y Adrian | Trabajo individual, desnormalización en Comandas e `integridad-almacen.md` de Samy; prueba en un clon limpio de Adrian el 11-Diciembre (commit `06598a1`, pasó). Falta fusionar la rama en el `main` de fuentes alternas |
| Prácticas 9 a 12 · proyecto asignado | ✘ | Samy | El ejercicio 3.4 |
| Trabajo individual de las 9–12 · proyecto propio | ✔ | Samy | Tres consultas propias, una correlacionada, y explicación de `tg_producto_auditoria` en [`docs/practica9-12/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md`](<docs/practica9-12/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md>) |
| Prueba del contenedor 9–12 en clon limpio | ✔ | Samy | Commit `60d346d`, seis pruebas aprobadas; captura y salida en `evidencias/practica9-12/5-clon-limpio.*` |
| Trabajo por integrante de las 6–8 | ✔ | Los dos | Ambos archivos quedaron en `main` al fusionarse el PR #52 |
| PR de `practica6-8` | ✔ | Los dos | Fusionado en `main` como [#52](https://github.com/Actronix09/BD-Sistema-de-Comandas/pull/52) |
| Presentación | ✔ | Los dos | En [`docs/exposicion/Exposicion-final.pdf`](docs/exposicion/Exposicion-final.pdf) |
| Exposición | ◐ | Los dos | Confirmar qué pide la final y ensayar |

---

## Lo que ya quedó

| Qué | Dónde |
| :-- | :-- |
| PR #47, #48, #49 y #52 fusionados en `main` | [Pull Requests cerrados](https://github.com/Actronix09/BD-Sistema-de-Comandas/pulls?q=is%3Apr+is%3Aclosed) |
| PR que pasa (#49) y PR que falla (#50), con sus capturas | `evidencias/practica9-12/5-*.png` |
| Landing con el título «Proyecto final» y el proyecto asignado en fuentes alternas | `web/index.html` |
| Bloque del proyecto asignado y «Cambios en el equipo» en el README | `README.md` |
| Filas del proyecto asignado de las 6-8 ligadas al trabajo de Samy | `README.md`, tabla de las Prácticas 6, 7 y 8 |
| Trabajo individual de Adrian: tres consultas de Comandas comprobadas en RelaX y PostgreSQL, y la descomposición de `bar_cocina` | [`docs/practica6-8/integrantes/Damas_Garnica_Adrian.md`](<docs/practica6-8/integrantes/Damas_Garnica_Adrian.md>) |
| Trabajo individual de Samy y prueba limpia del contenedor de Comandas | [`docs/practica6-8/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md`](<docs/practica6-8/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md>) y [`entorno/practica6-8/README.md`](<entorno/practica6-8/README.md#verification-on-a-clean-clone>) |
| Trabajo individual 9–12 y clon limpio del contenedor 9–12 | [`docs/practica9-12/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md`](<docs/practica9-12/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md>), [`entorno/practica9-12/README.md`](<entorno/practica9-12/README.md#verification-on-a-clean-clone>) y `evidencias/practica9-12/5-clon-limpio.*` |
| Versión estática de los tres tableros, con su README y la sección de prácticas | [fuentes alternas](https://github.com/Actronix09/fuentes-alternas) |
| Presentación final: diagramas al día, normalización, arquitectura, demo, fuentes alternas y artículos | [`docs/exposicion/Exposicion-final.pdf`](docs/exposicion/Exposicion-final.pdf) y Canva, `EXPO_BD` |

---

## Correcciones de las prácticas anteriores → Adrian

| Práctica | Pendiente | Estado |
| :-- | :-- | :--: |
| 1 | Regenerar los PDF con `docs/LaTeX/Practica1/construir.sh`, ahora que ya se fusionaron el #47 y el #48 | ✘ |
| 2 | El PDF de la exposición: [`docs/exposicion/Exposicion-primer-parcial.pdf`](docs/exposicion/Exposicion-primer-parcial.pdf), enlazado en el README | ✔ |
| 2 | Comentar en el issue #14 que el cambio individual se hizo en el proyecto asignado; en el #12 y el #13 una línea que mande al #14 | ✔ |
| 3 | Cambio individual: `cambio-Actronix09.sql` ya corrió sobre la copia `sismos_p3_adrian` (11-Diciembre), con su consulta, sus capturas y la nota, en la rama [`cambio-actronix09`](https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos/tree/cambio-actronix09) del fork viejo | ✔ |
| 3 | Comentar todo en el issue [#6](https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos/issues/6) del fork viejo | ✔ |
| 5.1 | Las preguntas 8, 9 y 10 ya tienen su propia captura con el prompt `2023630785 %/%R%# ` (`Practica5.1_Respuestas-corregida.pdf`); falta entregarla | ◐ |

`universidad_avanzada` solo vive en el contenedor `practica51-postgres`; no hay que borrarlo. El respaldo está en `sql/practica9-12/universidad/`.

---

## Proyecto asignado: fuentes alternas → Samy

### Prácticas 4 y 5 (carga, dominio e integridad del almacén)

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| 1.7.1 Carga repetible, todo o nada, con conteos y `COPY` | ◐ | La carga existe (dumps y ETL), pero no hay documento que la justifique |
| 1.7.2 Comparar lo cargado contra el artículo | ◐ | El README trae el hallazgo de las 74,927 fechas con un día de menos, pero no como entregable |
| 1.7.3 Tres restricciones de dominio nuevas, probadas en una copia | ✘ | |
| 2.3.4 Auditorías que deben salir vacías (huérfanas, duplicados, nulos) | ✘ | |
| 2.5.1 Hechos, dimensiones y granularidad | ◐ | El esquema `dw.*` dice el grano en comentarios; el DW original no tiene análisis |
| 2.5.2 y 2.5.3 Claves foráneas entre hechos y dimensiones, huérfanos y agregarlas en una copia | ✘ | |
| `integridad-almacen.md` | ✘ | |

### Prácticas 6, 7 y 8 (rama `practica6-8` de fuentes alternas)

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| 1.4 Formas normales y dependencias transitivas | ✔ | `normalizacion.md` |
| 1.4 Cuándo desnormalizar y qué vigilar **en el sistema de comandas** | ◐ | Habla de desnormalizar en general |
| 2.3 Tres consultas en álgebra con árbol y SQL | ✔ | `consultas-sistema.md` |
| Contenedor con un solo comando | ✔ | `docker compose up -d --build` en `sismos-usgs/` |
| Prueba en un clon limpio por el otro integrante (Adrian), con fecha y commit | ✔ | 11-Diciembre, commit `06598a1`: pasó, registrada en el README de `practicas-6-8` |
| Individual: tres consultas en RelaX | ◐ | `consultas-individuales.md`; falta pasarlo a `integrantes/<Nombre>.md` firmado |
| Individual: explicar una descomposición | ✘ | |

### Prácticas 9 a 12 (rama `practica9-12` de fuentes alternas)

| Ejercicio | Estado | Nota |
| :-- | :--: | :-- |
| 3.4 Tres consultas analíticas sobre el almacén, agrupadas por dimensión y con una función de ventana | ✘ | Es lo único de las 9 a 12 que se pide sobre el proyecto asignado |

Las ramas `practica6-8` y `practica9-12` de fuentes alternas todavía no están fusionadas en su `main`.

---

## Exposición (12-Diciembre)

| Pendiente | Quién | Estado |
| :-- | :-- | :--: |
| Confirmar con el profesor qué pide la exposición final | Los dos | ✘ |
| Exportar la presentación de Canva a PDF y subirla al repositorio | Adrian | ✔ |
| Dejar abiertos la landing, la demo, el Pages de fuentes alternas y los diagramas | Los dos | ✘ |
| Si piden la versión con backend: `./iniciar.sh` en fuentes alternas antes de pasar | Samy | ✘ |
| Demo de lilyth al día hasta la Práctica 12: migraciones 001 a 100, servidor que cobra con `CALL registrar_pago` (Sistema-de-Comandas `98ea7b4`) y comandas de hoy desde las 18:30 | Adrian | ✔ |
| Registro de prueba en la demo y su `SELECT` en vivo | Adrian | ✘ |
| Artículos (Kraska, Neo y Bao): creemos que ya no se presentan; si los piden, están en las diapositivas 15 y 16 | Samy | — |
| Ensayo con reloj | Los dos | ✘ |

## Demo web

| Pendiente | Estado |
| :-- | :--: |
| Probar desde el celular con datos móviles | ✘ |
| Plan B: el mismo contenedor en la laptop | ✘ |
| Límite de peticiones | ✘ |
| Preguntarle al profesor si le parece bien Tailscale Funnel | ✘ |
