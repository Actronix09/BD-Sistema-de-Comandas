# Pendientes del proyecto

**Actualizado:** 11-Diciembre-2026

| | |
| :-- | :-- |
| **Equipo** | Adrian ([@Actronix09](https://github.com/Actronix09)) y Samy ([@Samuel-Hdzx07](https://github.com/Samuel-Hdzx07)) |
| **Proyecto propio** | Sistema de Comandas Profesional |
| **Proyecto asignado** | [`Actronix09/fuentes-alternas`](https://github.com/Actronix09/fuentes-alternas). El profesor aceptó que usemos este repositorio, que hicimos nosotros, siempre que cumpla con lo que piden las prácticas. Ya no usamos el fork viejo de Sismos ni el repositorio del artículo (`Seismic_Data_Geosciences`) |
| **Exposición** | No exponemos en el segundo parcial; pasamos a la **exposición 3 (final)**, después de los demás equipos |

**Estados:** ✔ listo · ◐ a medias · ✘ sin empezar

## Índice

1. [Resumen](#resumen)
2. [Pull Requests abiertos](#pull-requests-abiertos)
3. [Prácticas 1 a 5.1](#prácticas-1-a-51)
4. [Proyecto asignado: fuentes alternas](#proyecto-asignado-fuentes-alternas)
5. [Exposición](#exposición)
6. [Demo web](#demo-web)
7. [Qué se entrega al inicio del README](#qué-se-entrega-al-inicio-del-readme)

---

## Resumen

| Área | Estado | Quién | Lo que falta |
| :-- | :--: | :-- | :-- |
| Correcciones de las Prácticas 1 a 5.1 | ◐ | Adrian | Las capturas de la 5.1, el cambio individual de la 3 y el PDF de la exposición de la 2 |
| Prácticas 4 y 5 en el proyecto asignado | ◐ | Samy | Restricciones de dominio, auditorías y `integridad-almacen.md` |
| Prácticas 6, 7 y 8 · proyecto propio | ✔ | Adrian | Está en el PR #48; falta la revisión de Samy |
| Prácticas 6, 7 y 8 · proyecto asignado | ◐ | Samy | Prueba en un clon limpio y su trabajo individual |
| Prácticas 9 a 12 · proyecto propio | ✔ | Adrian | Está en el PR #49, que pasa GitHub Actions; el #50 falla a propósito. Falta la revisión de Samy |
| Prácticas 9 a 12 · proyecto asignado | ✘ | Samy | El ejercicio 3.4 |
| GitHub Pages de fuentes alternas | ✔ | Adrian | Publicado en <https://actronix09.github.io/fuentes-alternas/> |
| Presentación | ◐ | Los dos | Está en Canva; falta subirla al repositorio |
| Exposición (7 + 3 + 3 min) | ◐ | Los dos | Confirmar qué pide la final y ensayar |
| Demo web | ✔ | Adrian | Probar en celular y el plan B en la laptop |
| Inicio del README y landing | ◐ | Samy | Cambiar el fork viejo por fuentes alternas en `web/index.html` y el README (rama `correcciones-practicas`), el texto de «Cambios en el equipo» y qué hizo cada quien |

---

## Pull Requests abiertos

| PR | Rama → base | Qué trae | Estado |
| :-- | :-- | :-- | :-- |
| [#47](https://github.com/Actronix09/BD-Sistema-de-Comandas/pull/47) | `correcciones-practicas` → `main` | Correcciones de las prácticas anteriores | Sin revisión de Samy |
| [#48](https://github.com/Actronix09/BD-Sistema-de-Comandas/pull/48) | `practica6-8` → `main` | Normalización, álgebra relacional y contenedor | Sin revisión de Samy; tiene 0 commits suyos |
| [#49](https://github.com/Actronix09/BD-Sistema-de-Comandas/pull/49) | `practica9-12` → `practica6-8` | Cálculo, vistas, consultas, disparadores, procedimientos y CI | Pasa GitHub Actions; se fusiona después del #48 |
| [#50](https://github.com/Actronix09/BD-Sistema-de-Comandas/pull/50) | `practica9-12-pr-falla` → `practica9-12` | Una tolerancia de 50 pesos en la regla de pagos | Falla a propósito en las pruebas de la Parte 4; cerrado sin fusionar |

---

## Prácticas 1 a 5.1

| Práctica | Pendiente | Quién | Estado |
| :-- | :-- | :-- | :--: |
| 1 | Regenerar los PDF con `docs/LaTeX/Practica1/construir.sh` cuando se fusionen el #47 y el #48 | Adrian | ✘ |
| 2 | El PDF de la exposición | Adrian | ✘ |
| 2 | Comentar en el issue #14 que el cambio individual se hizo en el proyecto asignado; en el #12 y el #13 una línea que mande al #14 | Adrian | ✘ |
| 2 | Revisión de Samy en el PR #11 (*Integración de propuesta de mejora*) | Samy | ✘ |
| 3 | Cambio individual: correr `cambio-Actronix09.sql` sobre la copia `sismos_p3_adrian` y guardar la captura | Adrian | ◐ |
| 3 | La consulta que solo funciona después del cambio, con su resultado | Adrian | ✘ |
| 3 | Nota de media cuartilla: la regla de transformación, por qué esa estrategia y qué pasa con los datos que ya existen | Adrian | ✘ |
| 3 | Comentar todo en el issue [#6](https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos/issues/6) (se queda en el fork viejo porque ahí se abrió) | Adrian | ✘ |
| 3.1 | Cambiar los enlaces del proyecto asignado a `fuentes-alternas` en `web/index.html` y el `README.md`, y llamarlo «repositorio del proyecto asignado» (en GitHub no es un fork) | Samy | ✘ |
| 5.1 | Las preguntas 8, 9 y 10 del PDF traen la captura de la 7: tomar una captura de cada una con el prompt `\set PROMPT1 '2023630785 %/%R%# '` y reemplazar solo esas tres imágenes | Adrian | ✘ |

`universidad_avanzada` solo vive en el contenedor `practica51-postgres`; no hay que borrarlo. Ya hay un respaldo en `sql/practica9-12/universidad/` (PR #49).

---

## Proyecto asignado: fuentes alternas

El repositorio tiene tres data warehouses (sismos, agua de la CDMX y obra pública), cada uno con el modelo original del artículo y un hecho nuevo cargado desde una fuente pública. El trabajo de las prácticas está en la carpeta `sismos-usgs/`, en las ramas `practica6-8` y `practica9-12`. El último commit de Samy es del 7-Diciembre. Lo que importa es que cumpla con lo que pide cada práctica.

### Prácticas 4 y 5 (lo que pidió el profesor: carga, dominio e integridad del almacén)

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| 1.7.1 Carga repetible, todo o nada, con conteos y `COPY` | ◐ | La carga existe en `main` (dumps y ETL), pero no hay documento que la justifique |
| 1.7.2 Comparar lo cargado contra el artículo | ◐ | El README trae el hallazgo de las 74,927 fechas con un día de menos, pero no como entregable |
| 1.7.3 Tres restricciones de dominio nuevas, probadas en una copia | ✘ | |
| 2.3.4 Auditorías que deben salir vacías (huérfanas, duplicados, nulos) | ✘ | |
| 2.5.1 Hechos, dimensiones y granularidad | ◐ | El esquema `dw.*` dice el grano en comentarios; el DW original no tiene análisis |
| 2.5.2 y 2.5.3 Claves foráneas entre hechos y dimensiones, huérfanos y agregarlas en una copia | ✘ | El esquema `dw` nuevo sí las declara; el original no se revisó |
| `integridad-almacen.md` | ✘ | |

### Prácticas 6, 7 y 8 (rama `practica6-8`)

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| 1.4 Formas normales de cada dimensión y dependencias transitivas | ✔ | `normalizacion.md` |
| 1.4 Cuándo desnormalizar y qué vigilar **en el sistema de comandas** | ◐ | Habla de desnormalizar en general, sin aterrizarlo en Comandas |
| 2.3 Tres consultas en álgebra, con árbol y operador pesado | ✔ | `consultas-sistema.md` (S1 a S3): selección, proyección y reunión |
| Contenedor con un solo comando | ✔ | `docker compose up -d --build` en `sismos-usgs/` |
| Prueba en un clon limpio por el otro integrante, con fecha y commit en el README | ✘ | |
| Individual: tres consultas en RelaX, una con división o reunión externa | ◐ | `consultas-individuales.md` (la I3 con ⟕) y capturas; falta pasarlo a `integrantes/<Nombre>.md` firmado |
| Individual: explicar una descomposición de la Parte 2 | ✘ | |

### Prácticas 9 a 12 (rama `practica9-12`)

| Ejercicio | Estado | Nota |
| :-- | :--: | :-- |
| 3.4 Tres consultas analíticas sobre el almacén, agrupadas por dimensión y con una función de ventana, comparadas con el artículo o el tablero | ✘ | Es lo único de las 9 a 12 que se pide sobre el proyecto asignado |
| Cálculo de tuplas (`calculo.md`) | — | No cuenta para el 1.1, que se pide del proyecto propio. Preguntar si sirve para su trabajo individual |
| Disparadores y procedimientos planeados | — | Tampoco cuentan: la Parte 4 es del proyecto propio |

### Para hablar con Samy

| Tema | Qué hacer |
| :-- | :-- |
| Idioma | `README.md`, `consultas-sistema.md` y `consultas-individuales.md` están en inglés. Solo el README del contenedor va en inglés |
| Commits en el repo del equipo | Al 11-Diciembre tiene 0 commits en `BD-Sistema-de-Comandas`. El primero es el cambio de enlaces de la 3.1 en `correcciones-practicas`: la tarjeta y la liga del proyecto asignado en `web/index.html`, el bloque del proyecto asignado y «Cambios en el equipo» en el README. En `practica6-8`, ligar las filas «Almacén y formas normales» y «Álgebra del proyecto asignado» a su trabajo en fuentes alternas |
| Revisiones | Aprobar los PR #47, #48 y #49, y revisar el disparador `fijar_precio_cobrado` y la vista `v_cuenta` de la migración 003 |
| Artículos | Los tres de la presentación son suyos: hacer sus fichas y ensayar su minuto por artículo |

---

## Exposición

Antes de seguir:

- [ ] Confirmar con el docente si la exposición final pide lo mismo que la del primer parcial (13 minutos: 7 + 3 + 3) o si cambia.
- [ ] Ver las exposiciones de los demás equipos para saber qué pregunta y qué observa el docente.

Cada minuto de más descuenta un punto. Participan los dos.

### Parte 1 · Proyecto propio (7 min) → Adrian

| Qué se muestra | Estado | Dónde está o qué falta |
| :-- | :--: | :-- |
| La idea: problema, para quién y con quién hablamos | ✔ | `docs/practica1/CasoDeEstudio.md` y `Entrevista.md` (el nombre del salón no se dice) |
| Modelo entidad-relación | ✔ | `modelo/diagrama-er.svg` y diapositiva 5 |
| Modelo extendido y por qué hacía falta | ✔ | `modelo/diagrama-eer-chen.svg` y diapositiva 6 |
| Modelo relacional con PK y FK | ✔ | `modelo/diagrama-relacional.svg` (4-Diciembre) y diapositiva 7, ya actualizada |
| Landing en GitHub Pages, abierta en línea | ✔ | El título y el sello ya dicen «Proyecto final» |
| Demo: cualquiera cambia la base desde el navegador | ✔ | <https://actronix09.github.io/Sistema-de-Comandas/> → Tailscale Funnel → servidor en C → PostgreSQL |
| Registro de prueba y su `SELECT` en vivo | ✘ | Capturar el registro, buscar la fila y guardar la evidencia |
| Normalización: dependencias, 3FN y FNBC | ✔ | `docs/practica6-8/normalizacion.md` |
| Una consulta en RelaX con su SQL, mismas filas | ✔ | `docs/practica6-8/algebra.md` |

### Parte 2 · Proyecto asignado: fuentes alternas (3 min) → Samy

| Qué se muestra | Estado | Dónde está o qué falta |
| :-- | :--: | :-- |
| Qué hace el sistema y con qué datos | ✔ | El README de `fuentes-alternas`: tres DW con su hecho nuevo desde una fuente oficial |
| Versión estática publicada, desde su dirección | ✔ | <https://actronix09.github.io/fuentes-alternas/>: los tres tableros sin servidor |
| Versión con backend: servicio, app y una consulta con resultado | ◐ | `iniciar.sh` y `sismos-usgs/compose.yml`. Hoy solo está arriba `fa-sismos-db`; falta elegir la consulta |
| Un problema del montaje y cómo se resolvió | ✔ | El HTTP 500 de Statistics Canada |
| Tres consultas en álgebra con árbol y su SQL | ✔ | `sismos-usgs/practicas-6-8/consultas-sistema.md` |

### Parte 3 · Artículos (3 min) → Samy

Creemos que en la final ya no se presentan; hay que confirmarlo. Si los piden, ya están en la presentación.


| Qué falta | Estado | Nota |
| :-- | :--: | :-- |
| Los tres artículos en la presentación | ✔ | Kraska et al. (2018), Neo (2019) y Bao (2021), de la Práctica 1 de Samy, con cita en APA 7, DOI, problema, resultado y aporte (diapositivas 14 a 17) |
| Fichas de los tres artículos en el README | ✘ | |
| Ensayo: un minuto por artículo | ✘ | |

### Cómo exponer

| Pendiente | Estado |
| :-- | :--: |
| Todo abierto y probado antes de pasar: landing, demo, fuentes alternas levantado y diagramas | ✘ |
| Video corto de respaldo por si falla la red | ✘ |
| Ensayo con reloj, completo, por lo menos una vez | ✘ |
| Que cualquiera de los dos pueda contestar de cualquier parte | ✘ |

---

## Demo web

| Pendiente | Estado |
| :-- | :--: |
| Servidor en C con todas las operaciones y el rol `app_comandas` | ✔ |
| App completa en Pages en modo demo, con cuentas de prueba | ✔ |
| PC fija con Fedora CoreOS y Tailscale Funnel al puerto 9000 | ✔ |
| Base de demostración chica que se reinicia cada noche a las 3:30 | ✔ |
| Revisión del `Origin` | ✔ |
| Límite de peticiones | ✘ |
| Probar desde el celular con datos móviles | ✘ |
| Plan B: el mismo contenedor en la laptop | ✘ |
| Preguntarle al docente si le parece bien Tailscale Funnel | ✘ |

---

## Qué se entrega al inicio del README

| Punto | Estado | Qué hay o qué falta |
| :-- | :--: | :-- |
| Landing del proyecto propio | ✔ | Primera línea del README |
| Demo o instrucciones para ejecutarla | ✔ | Enlace a la demo en línea |
| Repositorio del proyecto asignado y su versión publicada | ✘ | Samy: el README todavía enlaza el fork viejo de Sismos; falta `fuentes-alternas` y su Pages |
| Presentación dentro del repositorio | ✘ | Exportar la de Canva (`EXPO_BD`) a PDF y subirla |
| Fichas de los tres artículos en APA 7 con DOI | ✘ | |
| Integrantes y qué hizo cada quien | ◐ | La tabla de alumnos está; falta qué hizo cada uno |
| Archivos de la práctica integrada: normalización, álgebra y grupo de RelaX | ◐ | Están en el PR #48 |
