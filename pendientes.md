---
tags:
  - bases-de-datos
  - proyecto
  - exposicion
---
# Proyecto Parcial 2

> [!info]+ Desarrollo del proyecto
> **Materia:** [[Bases de Datos]]
> **Proyecto:** Segundo parcial: registro desde la web, proyecto asignado montado con álgebra relacional, y artículo con mejoras
> **Fecha de exposición:** ~~la asigna el docente; hay que estar listos desde la primera sesión~~ **No exponemos en el segundo parcial.** Exponemos en la **exposición 3 (final)**, después de que hayan pasado todos los demás equipos.
> **Contenido:** Lo que falta de las prácticas (correcciones de la 1 a la 5.1, lo de las 6 a 8 y lo del proyecto asignado en las 9 a 12), lo que falta de la exposición del primer parcial, qué se muestra en cada parte de los 13 minutos, qué falta construir para poder mostrarlo y qué debe quedar al inicio del README.
> **Relacionadas:** [[Desarrollo Prácticas 6, 7 y 8]], [[Proyecto Parcial 1]], [[Análisis Técnico de los Tres Papers]], [[Propuestas de Mejora del Proyecto Asignado]]

> [!warning] Cambio de fecha (23-Noviembre-2026)
> Por cambios en el calendario, el equipo no presenta la exposición 2: pasamos hasta la **exposición 3 y final**, cuando todos los demás compañeros ya hayan expuesto. Esta nota se queda como guía de lo que hay que mostrar, pero:
> - [ ] Confirmar con el docente si la exposición final pide **lo mismo** que esta (13 minutos, las tres partes) o si cambia el contenido o el tiempo.
> - [ ] Ver las exposiciones de los demás equipos para saber qué pregunta el docente y qué observa.
> - El tiempo extra se usa para tener la **demo web funcionando de verdad** (ver Parte 1), no para dejarla al final.

---

## Enlaces

> [!abstract]+ Proyecto propio
> - **Sitio del proyecto (GitHub Pages):** <https://actronix09.github.io/BD-Sistema-de-Comandas/>
> - **Repositorio de la base:** <https://github.com/Actronix09/BD-Sistema-de-Comandas>
> - **Aplicación del sistema de comandas (interfaz Qt, servidor y contenedores):** <https://github.com/Actronix09/Sistema-de-Comandas>

> [!abstract]+ Proyecto asignado: Sismos
> - **Repositorio original del primer parcial:** <https://github.com/gabrielhuav/Seismic-Data-Visualization-System>
> - **Fork del equipo:** <https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos>
> - **Repositorio de la versión actual del artículo:** <https://github.com/gabrielhuav/Seismic_Data_Geosciences>
> - **Sistema publicado:** <https://gabrielhuav.github.io/Seismic_Data_Geosciences/>
> - **Manuscrito R3 (el que cita el enunciado):** [Word](https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.docx) · [PDF](https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf) · [iThenticate](https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/ITHENTICATE_R3_05.pdf)
> - **Archivo de datos y código (DOI):** <https://doi.org/10.5281/zenodo.24361244>

> [!warning] Ojo con el proyecto asignado
> - El enunciado pide usar **el repositorio de la versión actual del artículo**, que es `Seismic_Data_Geosciences`. Nuestro fork es del repositorio **viejo**, `Seismic-Data-Visualization-System`. Hay que hacer un **fork nuevo** de `Seismic_Data_Geosciences` o justificar por qué seguimos con el viejo.
> - Al 20-Noviembre, el README del repositorio dice que el manuscrito vigente ya es el **R4**, no el R3 que cita el enunciado. Hay que leer el R4, mencionarlo y preguntarle al docente cuál se expone.
> - El título cambió desde el primer parcial: antes era *«Cuando México tiembla: la historia contada por los datos»* y ahora es *«A browser-based seismic data observatory for detecting and comparing earthquake sequences across North American catalogues»*.

> [!success]- Revisión de los sitios publicados (20-Noviembre-2026, Chromium headless)
> - **Landing** (`actronix09.github.io/BD-Sistema-de-Comandas`): carga sin errores de JavaScript y todos sus enlaces responden. Pendiente: el título y la etiqueta siguen diciendo «Prácticas 4 y 5», y **no tiene formulario de registro**.
> - **Fork viejo** (`samuel-hdzx07.github.io/Proyecto-Asig-Sismos`): las tres vistas (Sismos, Población y Economía) abren con su mapa y sus filtros, sin errores. Es el sistema **del primer parcial**, no el del artículo actual.
> - **Observatorio actual** (`gabrielhuav.github.io/Seismic_Data_Geosciences`): carga los 4 catálogos (287,936 registros). En **SQL explorer → Advanced SQL editor** se ejecutan consultas propias (solo `SELECT` o `WITH`) en SQLite dentro del navegador, sin servidor ni Docker.
> 	- Tablas: `records`, `catalogs` y `exact_membership`. La **reunión** para la consulta 2.3 puede ser `records ⋈ catalogs` por el catálogo. `records` usa `catalogue_id`; el nombre de la columna en `catalogs` hay que verificarlo en «Explore the data schema».
> 	- El editor respeta los filtros activos del mapa, así que antes de comparar resultados con RelaX hay que fijar la misma selección.
> - El único 404 en los tres sitios es el `favicon.ico`, que no afecta en nada.

---

## Pendientes de las prácticas

> [!info] Estado al 10-Diciembre-2026
> Antes estaban en la Parte 0 de [[Desarrollo Prácticas 6, 7 y 8]]. Desde el 10-Diciembre, el proyecto asignado se trabaja en [`Actronix09/fuentes-alternas`](https://github.com/Actronix09/fuentes-alternas), carpeta `sismos-usgs/`, y ya no en `Samuel-Hdzx07/Proyecto-Asig-Sismos`. En GitHub no es un fork: conserva el modelo original del artículo (`sismos-usgs/original`) y le agrega la fuente del USGS.

> [!todo]+ Práctica 1 · PDF de investigación → Adrian
> - [x] Los tres PDF en `docs/practica1/` y enlazados en el índice del README (PR #47).
> - [ ] Regenerarlos con `docs/LaTeX/Practica1/construir.sh` cuando se fusionen los PR #47 y #48.

> [!todo]+ Práctica 2 · Obra pública (individual) → Adrian
> - [ ] El **PDF de la exposición**.
> - [x] Asignarte los issues #12, #13 y #14.
> - [ ] Comentar en el #14 que el cambio individual se hizo en Sismos, con el enlace al issue de la P04. En el #12 y el #13 basta una línea que mande al #14.
> - [ ] Revisión o aprobación de Samy en el PR #11 (*Integración de propuesta de mejora*). Hoy no tiene ninguna.

> [!todo]+ Práctica 3 · Cambio de esquema individual (P04 de Sismos) → Adrian
> - [x] Issue publicado y asignado: [Samuel-Hdzx07/Proyecto-Asig-Sismos#6](https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos/issues/6), *Identidad territorial consistente*. Se queda en el fork viejo.
> - [x] Copia de la base: `sismos_p3_adrian` en `fa-sismos-db` (`docker exec -it fa-sismos-db psql -U sismos -d sismos_p3_adrian`, o `localhost:5441`). La original no se toca.
> - [x] Borrador de `cambio-Actronix09.sql` (sin versionar, en `Proyecto-Asig-Sismos/cambios/`).
> - [ ] Correrlo sobre la copia y guardar la captura de la ejecución.
> - [ ] La consulta que solo funciona después del cambio, con su resultado.
> - [ ] La nota de media cuartilla: la regla de transformación, por qué esa estrategia y qué pasa con los datos que ya existen.
> - [ ] Comentar todo en el #6, igual que Samy en su issue #1.

> [!todo]+ Práctica 3.1 · Enlace al repositorio asignado → Samy
> - [x] `web/index.html` ya enlaza el proyecto asignado (PR #47), pero al fork viejo.
> - [ ] Cambiar los enlaces a `fuentes-alternas` en `web/index.html` (líneas 277, 280 y 384), `README.md` (línea 26) y la sección **Enlaces** de esta nota. Llamarlo «repositorio del proyecto asignado», porque en GitHub no es un fork. Serían los primeros commits de Samy en el repo del equipo.

> [!todo]+ Prácticas 4 y 5 · Sismos → Samy
> El profesor pidió completar en Sismos **la carga, las pruebas de dominio y la revisión de integridad del almacén**.
>
> | Ejercicio | Estado | Qué hay en `fuentes-alternas` |
> | :-- | :--: | :-- |
> | 1.7.1 Cargar el catálogo del SSN con un script repetible, todo o nada, con conteos y `COPY` | ◐ | La carga existe en `main` (los dumps de `datos/ssn/` y el ETL), pero no hay documento que la justifique contra el 1.4 |
> | 1.7.2 Comparar lo cargado contra el artículo | ◐ | El README trae el hallazgo de las 74,927 fechas con un día de menos, pero no está escrito como entregable |
> | 1.7.3 Tres restricciones de dominio nuevas, probadas en una copia | ✘ | |
> | 2.3.4 Auditorías que deben salir vacías (huérfanas, duplicados, nulos) | ✘ | |
> | 2.5.1 Hechos, dimensiones y granularidad | ◐ | El esquema extendido (`dw.*`) dice el grano en comentarios; el DW original no tiene análisis |
> | 2.5.2 y 2.5.3 Claves foráneas entre hechos y dimensiones, búsqueda de huérfanos y agregarlas en una copia | ✘ | El esquema `dw` nuevo sí las declara; el original no se revisó |
> | `integridad-almacen.md` | ✘ | |

> [!todo]+ Práctica 5.1 (laboratorio, individual) → Adrian · Calificación 90/100
> **Nota del profesor:** «Demostraste con conteos cómo RESTRICT bloquea el borrado de CS301 y cuándo se aplica CASCADE. En el PDF se repite la captura del estudiante en las preguntas sobre tutorías, colaboradores y autorías. Sustitúyela por la consulta y el resultado de cada caso.»
> - [ ] Las preguntas **8, 9 y 10** (páginas 6, 7 y 8 de `Practica5.1_Respuestas.pdf`) traen la captura de la 7. Hay que tomar una captura propia de cada una con sus comandos, con el prompt `\set PROMPT1 '2023630785 %/%R%# '`, y reemplazar solo esas tres imágenes en el PDF. El LaTeX original se perdió.
> - La base `universidad_avanzada` solo vive en el contenedor `practica51-postgres`; ya hay un dump en `sql/practica9-12/universidad/` (rama `practica9-12`). No borrar ese contenedor.

> [!todo]+ Prácticas 6, 7 y 8 · Antes de fusionar los PR #47 y #48
> - [ ] Commits de Samy **en días distintos** en `BD-Sistema-de-Comandas`. Hoy tiene 0 de los 46 del #48 y 0 de los 4 del #47. Sus commits del 6 y el 7 de diciembre están en `fuentes-alternas`.
> - [ ] Aprobación de Samy en el #47 y el #48. Hoy no tienen ninguna revisión.

> [!todo]+ Prácticas 6, 7 y 8 · Proyecto asignado → Samy (rama `practica6-8` de `fuentes-alternas`)
> | Ejercicio | Estado | Qué hay |
> | :-- | :--: | :-- |
> | 1.4 Formas normales de cada dimensión y dependencias transitivas | ✔ | `normalizacion.md` |
> | 1.4 Párrafo de cuándo desnormalizar y qué vigilar **en el sistema de comandas** | ◐ | Habla de desnormalizar en general, sin aterrizarlo en Comandas |
> | 2.3 Tres consultas del sistema en álgebra, con árbol y operador pesado | ✔ | `consultas-sistema.md` (S1 a S3, con 4, 6 y 15 filas): selección, proyección y reunión |
> | Contenedor de Sismos con un solo comando | ✔ | `docker compose up -d --build` en `sismos-usgs/` |
> | Prueba en un clon limpio hecha por el otro integrante, con fecha y commit en el README | ✘ | |
> | Individual: tres consultas, una con división o reunión externa, con RelaX | ◐ | `consultas-individuales.md` (I1 a I3, la I3 con ⟕) y sus capturas. Falta pasarlo a `integrantes/<Nombre>.md` firmado |
> | Individual: explicar una descomposición de la Parte 2 | ✘ | |

> [!todo]+ Prácticas 9 a 12 · Proyecto asignado → Samy (rama `practica9-12` de `fuentes-alternas`)
> - [ ] **3.4** Tres consultas analíticas sobre el almacén de Sismos, agrupadas por dimensión y con al menos una función de ventana (un acumulado o una clasificación), comparadas con lo que reporta el artículo o el tablero. Es **lo único de las 9 a 12 que se pide sobre el proyecto asignado**.
> - ⚠️ Las cinco consultas en cálculo de tuplas que ya escribió sobre Sismos **no cuentan para el 1.1**, que las pide del proyecto propio (Comandas). Podría aprovecharlas en su trabajo individual, pero hay que confirmar si se aceptan consultas de otro dominio.
> - ⚠️ Los disparadores y procedimientos de Sismos que tiene planeados **tampoco cuentan para la Parte 4**, que también se pide sobre el proyecto propio. Lo único de esa parte con otra base es el 4.1 (`universidad_avanzada`).
> - El proyecto propio de las 9 a 12 va en la rama `practica9-12` de este repo (Adrian).

> [!warning] Para hablar con Samy
> - **El idioma.** `README.md`, `consultas-sistema.md` y `consultas-individuales.md` están en inglés («Practice 7», «Expected high-cost operator»). Solo el README del contenedor tiene que ir en inglés; lo demás del equipo va en español.
> - **Sus commits siguen fuera del repo del equipo.** Sus primeros commits en `BD-Sistema-de-Comandas` pueden ser el cambio de enlaces de la 3.1 y una sección que enlace su trabajo de Sismos.
> - **El artículo.** En `fuentes-alternas`, Sismos sigue siendo el modelo del artículo viejo (*Cuando México tiembla*), y el enunciado pide el repositorio de la versión actual (`Seismic_Data_Geosciences`). Hay que preguntarle al docente si así está bien.

---

## Proyecto del primer parcial

> [!info] Exposición del proyecto propio y del proyecto asignado (revisado el 10-Diciembre-2026)
> Las instrucciones completas están en [[Proyecto Parcial 1]]. Son 13 minutos: **7** para el proyecto propio (idea, ER, EER, relacional y landing), **3** para el asignado (versión estática y versión con backend) y **3** para los artículos de la Práctica 1, uno por minuto y cada uno presentado por quien lo leyó. Varias cosas se comparten con la exposición final de abajo: el inicio del README, la presentación en el repo y el video de respaldo.

> [!todo]+ Parte 1 · Proyecto propio (7 min)
> | Qué se muestra | Estado | Dónde está |
> | :-- | :--: | :-- |
> | 1. La idea: problema, para quién, de dónde salió y con quién hablamos | ✔ | `docs/practica1/CasoDeEstudio.md` y `Entrevista.md` (entrevista con el salón; su nombre no se dice) |
> | 2. Modelo entidad-relación con cardinalidades | ✔ | `modelo/diagrama-er.svg` |
> | 3. Modelo extendido y por qué hacía falta cada concepto | ✔ | `modelo/diagrama-eer-chen.svg`, `diagrama-eer-crowsfeet.svg` y `docs/practica2/ModeloEntidadRelaciónExtendido.md` |
> | 4. Modelo relacional con PK y FK, tal como corre en el gestor | ✔ | `modelo/diagrama-relacional.svg` (regenerado el 4-Diciembre) y `sql/esquema.sql` |
> | 5. Landing en GitHub Pages, abierta en línea | ◐ | <https://actronix09.github.io/BD-Sistema-de-Comandas/> responde (200), pero el `<title>` y el sello siguen diciendo «Prácticas 4 y 5» |
> - [ ] Cambiar el título y el sello de `web/index.html` para que no digan solo «Prácticas 4 y 5».
> - [ ] Que los diagramas se lean desde el fondo del salón: abrir los `.svg` con zoom en lugar de una diapositiva.

> [!todo]+ Parte 2 · Proyecto asignado (3 min)
> | Qué se muestra | Estado | Dónde está |
> | :-- | :--: | :-- |
> | 1. Qué hace el sistema y con qué datos, en dos frases | ✔ | El texto de la Parte 2 de abajo sirve tal cual |
> | 2. Versión estática publicada, desde su dirección | ◐ | La del fork viejo sí está publicada (<https://samuel-hdzx07.github.io/Proyecto-Asig-Sismos/>, 200). `fuentes-alternas` **no tiene Pages** (404) |
> | 3. Versión con backend en nuestra máquina: servicio, app y una consulta con resultado | ◐ | `fuentes-alternas/sismos-usgs/compose.yml`. Hoy solo está arriba `fa-sismos-db`; `fa-sismos-web` y `fa-sismos-original` están detenidos desde hace 6 semanas. Falta elegir la consulta que se enseña |
> | 4. Un problema del montaje y cómo se resolvió | ✔ | `Proyecto-Asig-Sismos/levantamiento.md` (el fallo del 16-Octubre y la ejecución del 18). En `fuentes-alternas` también está el HTTP 500 de Statistics Canada |
> - [ ] Decidir qué versión estática se enseña: la del fork viejo o publicar Pages en `fuentes-alternas`. Si el fork del equipo ya es `fuentes-alternas`, lo coherente es publicarlo ahí → Samy.
> - [ ] Levantar `sismos-usgs` completo y probarlo antes del turno (puertos 8091 y 8094), con una consulta lista en `psql`.

> [!todo]+ Parte 3 · Artículos de la Práctica 1 (3 min)
> Los de Adrian están en `docs/practica1/Introduccion.md`, con DOI y en APA:
> - Aguilar Vera, Naal Jácome, Díaz Mendoza y Gómez Gómez (2023), *NoSQL database modeling and management*, Revista Facultad de Ingeniería. DOI 10.19053/01211129.v32.n65.2023.16519
> - Machuca y Braul (2022), *Metodologías más usadas en la seguridad de bases de datos*, Campus. DOI 10.24265/campus.2022.v27n33.08
> - Taipalus (2024), *Database management system performance comparisons*, Journal of Systems and Software. DOI 10.1016/j.jss.2023.111872
>
> | Por artículo | Estado |
> | :-- | :--: |
> | La cita: autores, año y dónde se publicó | ✔ |
> | Qué problema aborda y qué proponen | ◐ (está en el estado del arte, pero en conjunto, no por artículo) |
> | El resultado principal | ◐ (solo el de Taipalus está claro) |
> | Qué le aportó al proyecto | ◐ (un párrafo general, «Eso orienta nuestras decisiones») |
> - [ ] **Los artículos de Samy.** El repo no tiene los suyos de la Práctica 1. Si no los tiene, Adrian presenta los tres; si los tiene, se eligen entre los seis y cada quien presenta los que leyó.
> - [ ] Una ficha por artículo con los cuatro puntos, para tenerla en el README y como guion de un minuto.

> [!todo]+ Qué se entrega: visible al inicio del README
> | Punto | Estado | Qué hay |
> | :-- | :--: | :-- |
> | 1. Landing del proyecto propio | ✔ | Primera línea del README |
> | 2. Fork del proyecto asignado y su versión publicada | ◐ | Enlaza el fork viejo y su commit; **no enlaza la versión publicada**. Va a cambiar a `fuentes-alternas` (tarea de Samy de la 3.1) |
> | 3. La presentación, dentro del repo | ✘ | No hay ninguna. La de `Proyecto-Asig-Sismos/exposicion/` es solo de Sismos y la hizo el equipo anterior |
> | 4. Fichas de los tres artículos en APA 7 con DOI | ✘ | Las citas viven en `Introduccion.md`, no como fichas al inicio |
> | 5. Integrantes y qué hizo cada quien | ◐ | La tabla de alumnos ya está; falta qué hizo cada uno |

> [!todo]+ Cómo exponer
> - [ ] Todo abierto y probado antes de pasar: landing, `sismos-usgs` levantado y los diagramas a la mano.
> - [ ] Video corto de respaldo de la landing y de Sismos funcionando.
> - [ ] Ensayo con reloj: 7 + 3 + 3 minutos.

---

## Reparto del tiempo: 13 minutos

> [!warning] Cada minuto de más descuenta un punto
> Participan **todos**. Hay que ensayar con reloj y recortar antes, no durante la exposición.
>
> | Parte | Qué se muestra | Tiempo | Quién (propuesta) |
> | :-- | :-- | :--: | :-- |
> | **Proyecto propio** | Registro desde la web, verificación en la BD y práctica integrada | 6 min | Adrian |
> | **Proyecto asignado** | Sistema montado y consultas en álgebra relacional y SQL | 5 min | Samy |
> | **Artículo** | Resultados del manuscrito y mejoras propuestas | 2 min | Los dos |

---

## Parte 1 - El proyecto propio (6 min)

> [!danger] Lo que falta construir: el registro desde la web
> **Estado (24-Noviembre-2026): la demo ya funciona de punta a punta.** La app completa (cliente QML compilado a WebAssembly) está en <https://actronix09.github.io/Sistema-de-Comandas/>. Se conecta por `wss://lilyth.tail2ed638.ts.net` al servidor en C de la PC de casa (Fedora CoreOS), que tiene 39 operaciones, avisos en vivo y modo demo. La base de la demo se reinicia cada noche a las 3:30 con `db/demo/datos-demo.sql`.
>
> **Plan decidido (23-Noviembre-2026):** el docente pide que **cualquiera** (nosotros, el profe o un compañero) haga un cambio en la base desde el salón **sin instalar nada**, y que el cambio se vea. El sistema final funciona solo en red local, pero la demo es otra cosa:
>
> ```
> Navegador en clase → página de la demo en GitHub Pages (HTTPS)
>   → wss://<pc-fija>.ts.net  (Tailscale Funnel, TLS automático, sin abrir puertos del router)
>   → servidor-c en la PC fija de casa (contenedor, puerto 9000)
>   → PostgreSQL de demostración (contenedor, nunca expuesto)
> ```
>
> - [x] **1.** Servidor en C: todas las operaciones del cliente, con el rol de la aplicación (`app_comandas`).
> - [x] **2.** Página de la demo en Pages: no un formulario, sino la app completa en modo demo (letrero, botones de acceso rápido, admin limitado).
> - [x] **3.** PC fija: reinstalada con Fedora CoreOS (repo privado `servidor-lilyth`), con Tailscale en contenedor.
> - [x] **4.** Base de demostración que se reinicia cada noche y revisión del `Origin` (solo `https://actronix09.github.io`). Falta el límite de peticiones.
> - [x] La demo carga **los datos de la Práctica 4** y desde el 4-Diciembre los recorta a algo que se pueda recorrer: 12 eventos (6 finalizados, el en curso y 5 programados) y solo las 6 cuentas de prueba como personal. Desde el 6-Diciembre cada evento queda chico: 4 mesas, hasta 2 cuentas por mesa y hasta 4 comandas por cuenta (181 comandas en total, 23 del evento de hoy), con un menú de 43 productos y 4 paquetes. Todas las fechas se recorren para que el evento en curso (la posada) sea hoy, con los paquetes Básico y Oro incluidos. La base completa de la Práctica 4 (más de 200 filas por tabla) sigue en el contenedor de la Parte 4 (`entorno/practica6-8/`).
> - [x] **5.** Funnel abierto al puerto 9000; probado desde internet (17 de 17).
> - [x] La landing (`web/`) termina con la sección **Demo en línea**: 8 capturas de la app de escritorio contra la demo (inicio, mesero, cocina, caja y administración, en `web/imagenes/demo/`) y el botón **Abrir la demo** con las cuentas de prueba (24-Noviembre-2026).
> - [ ] Probar desde el celular con datos móviles y revisar las pantallas en tamaño teléfono.
> - [x] Desactivar la expiración de la llave de `lilyth` en la consola de Tailscale.
> - [ ] **Plan B:** el mismo contenedor en la laptop, por si se va la luz o el internet en casa.
> - [ ] Preguntarle al docente si le parece bien Tailscale Funnel.

> [!todo]+ 1. Registro
> - [ ] Capturar y enviar un registro de prueba desde el formulario de la aplicación web.
> - [ ] En el gestor, encontrar la fila con un `SELECT` por su clave o por un valor identificable.
> - [ ] Comprobar en vivo que los datos coinciden con los capturados.
> - [ ] Guardar la **evidencia del registro**: capturas del formulario y de la consulta.

> [!todo]+ 2. Conexión con la base de datos
> - [ ] Explicar el camino del dato: formulario en Pages → `wss://` por Tailscale Funnel con JSON `{id, op, datos}` → servidor en C (civetweb, cJSON, libpq) en la PC fija → PostgreSQL → respuesta `{id, ok, datos|error}`.
> - [ ] Mostrar que las credenciales están en el servidor (`.env`), no en el navegador.

> [!todo]+ 3. Esquema y reglas de integridad
> - [ ] Mostrar el **modelo relacional actualizado** ya normalizado y las tablas del registro. El diagrama (`modelo/diagrama-relacional.*`) ya está regenerado (4-Diciembre), con la tabla `estacion`, la clave 27 y la especialización de Usuario.
> - [ ] Explicar las **claves** y las restricciones de **dominio** e **integridad referencial** de esas tablas.
> - [ ] Señalar dónde están los scripts: `sql/esquema.sql`, `sql/migraciones/`, `sql/carga/poblar.sh` y la migración de normalización.
> - [ ] Justificar los **permisos** (rol de la aplicación con mínimo privilegio, de la Práctica 4), las **acciones referenciales** y las **transacciones**, si el registro toca más de una tabla.

> [!todo]+ 4. Práctica integrada 6, 7 y 8 (como una sola)
> - [ ] Una **decisión de normalización** con sus dependencias funcionales y claves candidatas, el paso a 3FN y la comprobación de FNBC.
> - [ ] Una **consulta representativa en RelaX** con su SQL equivalente, comparando que salgan las mismas filas.
> - [x] Que en el repositorio quede el conjunto completo: selección, proyección, conjuntos, producto, reuniones, agrupación y división (ver [[Desarrollo Prácticas 6, 7 y 8#Parte 3 - Álgebra relacional (ISC 7 y 8 · IIA 6)|Parte 3]]).

---

## Parte 2 - El proyecto asignado (5 min)

> [!todo]+ 1. Sistema en funcionamiento
> - [ ] Abrir la **versión estática publicada** y mostrar el sistema desde **nuestro propio entorno**, desde el fork.
> - [ ] Identificar la base y los datos cargados.
> - [ ] Si tiene backend, levantarlo localmente. En Sismos se puede usar el **entorno SQL de SQLite** integrado en la aplicación.

> [!todo]+ 2. Qué hace el sistema y una incidencia del montaje
> - [ ] Explicar qué hace el sistema: explorar catálogos sísmicos, trazar los registros de origen y comparar familias de sismos.
> - [ ] Contar **cómo se resolvió una incidencia** del montaje. En el fork viejo está documentado el fallo del 16-Octubre y la ejecución del 18 (`levantamiento.md`).
> - [ ] Si algo quedó pendiente: qué se intentó, en qué punto falló y el mensaje exacto.

> [!todo]+ 3. Las tres consultas de la práctica integrada (ejercicio 2.3)
> Para cada una:
> - [ ] La pregunta.
> - [ ] La expresión en álgebra relacional.
> - [ ] El **árbol de operadores**.
> - [ ] El **operador principal**.
> - [ ] Entre las tres: **selección, proyección y al menos una reunión**.

> [!todo]+ 4. SQL equivalente
> - [ ] Ejecutar el SQL de cada consulta sobre la base montada y mostrar los resultados.
> - [ ] Explicar cómo corresponde cada resultado a la expresión algebraica.
> - [ ] Mostrarlo en **RelaX** cuando los operadores y los datos lo permitan.

---

## Parte 3 - El artículo y las mejoras (2 min)

> [!todo]+ 1. Resumen
> - [ ] El **problema**.
> - [ ] Los **datos** y el **método**.
> - [ ] El **resultado principal**.
> - [ ] El **avance respecto al primer parcial**. Por ejemplo: pasó de un visualizador de México a un observatorio de catálogos de Norteamérica con cuatro catálogos, comparación de secuencias, auditoría de revisiones de productos de origen (piloto de 36 eventos y 236 versiones) y SQL en el navegador.

> [!todo]+ 2. Dos propuestas de mejora
> Para cada una:
> - [ ] Qué **limitación** se observó en el manuscrito o en el sistema.
> - [ ] Qué se **cambiaría**.
> - [ ] Cómo se **comprobaría** que la mejora funciona (métrica o prueba concreta).
> - Como punto de partida: [[Propuestas de Mejora del Proyecto Asignado]] (del primer parcial; hay que revisar si siguen aplicando al R3/R4).

> [!example]- Borrador de la referencia en APA 7 (verificar autores, año y versión antes de usarla)
> Villa Vargas, J. M., & Hurtado Avilés, G. (2026). *A browser-based seismic data observatory for detecting and comparing earthquake sequences across North American catalogues* [Manuscrito R3, en revisión]. GitHub. https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf

---

## Qué se entrega: inicio del README

> [!todo]+ Antes del turno, visibles **al inicio** del README del repositorio
> **1. Proyecto propio**
> - [ ] Enlace a la aplicación web o instrucciones para ejecutarla localmente.
> - [ ] Esquema, scripts y **evidencia del registro**.
> - [ ] Archivos de la práctica integrada: `normalizacion.md`, `algebra.md` y el grupo de RelaX.
>
> **2. Proyecto asignado**
> - [ ] Enlace al **fork** y a su **versión publicada**.
> - [ ] Instrucciones de montaje.
> - [ ] Archivo con las tres consultas, sus árboles, el SQL y los resultados.
>
> **3. Artículo y exposición**
> - [ ] Referencia en **APA 7** con enlace directo al manuscrito y DOI si está disponible.
> - [ ] Las dos propuestas de mejora.
> - [ ] La **presentación** utilizada.
> - [ ] Las **aportaciones de cada integrante**.

> [!note] El README actual (25-Noviembre-2026)
> El README es lo que el profesor revisa para calificar las prácticas, así que ya está ordenado **por práctica** (1, 2, 3, 4 y 5), cada una con sus documentos, scripts, evidencias y diagramas. También tiene la sección de las **Prácticas 6, 7 y 8** con sus entregables en «Pendiente».
> - [ ] Decidir cómo quedan los tres bloques de la exposición «al inicio del README» sin tapar la documentación de las prácticas. Se agregan cuando se acerque la exposición final.

---

## Cómo exponer

> [!todo]+ Antes del turno
> - [ ] Dejar **abiertos y probados** los sitios, los gestores y las consultas (los contenedores ya levantados).
> - [ ] Grabar un **video corto de respaldo** por si falla la red del laboratorio: el registro web, el `SELECT`, RelaX y el sistema de Sismos.
> - [ ] Mostrar los sitios **desde su dirección publicada** y explicar los resultados en vivo.
> - [ ] Preparar la presentación (diapositivas) y subirla al repositorio.
> - [ ] **Ensayo cronometrado** completo, por lo menos una vez.
> - [ ] Cualquiera de los dos debe poder contestar preguntas de cualquier parte.

---

[[Bases de Datos|← Índice]] | [[Desarrollo Prácticas 6, 7 y 8|← Prácticas 6, 7 y 8]]

> [!todo]+ Migración 003: cobro de los paquetes (24-Noviembre-2026)
> Lo que incluye el paquete de un evento cuesta 0 hasta la cantidad acordada. Al acabarse, cada producto hace lo que decidió el organizador:
> - `cobrar`: se cobra en su cuenta.
> - `bloquear`: ya no se vende.
> - `anfitrion`: se carga a la cuenta del anfitrión.
>
> Los acuerdos que ya existían quedan en `aparte` y no cambian. Están en `sql/migraciones/003-cobro-paquetes.sql`, con la prueba válida 16 y los rechazos 37 a 39. Ya se documentaron en `docs/practica3/DiccionarioDeDatos.md`, `ModeloRelacional.md`, `docs/practica4/dominios.md` y `docs/practica5/referencias.md`.
> - [x] Correr `make -C sql pruebas` con la migración (39 rechazos y 16 válidas).
> - [x] Regenerar `modelo/diagrama-relacional.svg` y `.png` con las columnas nuevas: `evento.secuencial_anfitrion`, `acuerdo.modo_cobro` y `comanda.tipo_cobro` (24-Noviembre-2026; también muestra los dominios `dinero` y `cantidad` de la migración 001).
> - [ ] Que Samy revise el disparador `fijar_precio_cobrado` y la vista `v_cuenta`.
