# Sistema de Comandas · Prácticas de Bases de Datos

**Sitio del proyecto:** <https://actronix09.github.io/BD-Sistema-de-Comandas/>

**Aplicación del sistema de comandas:** <https://github.com/Actronix09/Sistema-de-Comandas>

**Demo en línea:** <https://actronix09.github.io/Sistema-de-Comandas/>

---

|Alumnos|Boleta|@GitHub|
|---|---|---|
|Damas Garnica Adrian|2023630785|[@Actronix09](<https://github.com/Actronix09>)|
|Hernandez Barrios Samuel Rodrigo|2026630008|[@Samuel-Hdzx07](<https://github.com/Samuel-Hdzx07>)|

**Grupo:** 3CV4

**Carrera:** Ingenieria en Sistemas Computacionales

**Proyecto:** Sistema de Comandas Profesional

**Proyecto Asignado:** 

- **Fuentes alternas para tres data warehouses** (Visualizador de sismos · Agua de la CDMX · Obras públicas)

- **Repositorio del proyecto asignado:** [Actronix09/fuentes-alternas](https://github.com/Actronix09/fuentes-alternas)
- **Versión publicada:** <https://actronix09.github.io/fuentes-alternas/>
- **Repositorios originales:** [Seismic-Data-Visualization-System](https://github.com/gabrielhuav/Seismic-Data-Visualization-System), [data_warehouse_cdmx](https://github.com/gabrielhuav/data_warehouse_cdmx), [Data_Warehouse_static](https://github.com/gabrielhuav/Data_Warehouse_static) y [PublicMunicipalWorks_DWH](https://github.com/gabrielhuav/PublicMunicipalWorks_DWH)

**Cambios en el equipo:**

- **Práctica 2 (4-Octubre-2026):** cada integrante analizó un proyecto por su cuenta. Adrian trabajó el de obra pública y registró sus tres propuestas en los issues [#12](https://github.com/Actronix09/BD-Sistema-de-Comandas/issues/12), [#13](https://github.com/Actronix09/BD-Sistema-de-Comandas/issues/13) y [#14](https://github.com/Actronix09/BD-Sistema-de-Comandas/issues/14).
- **14-Octubre-2026:** se integraron al equipo Esparza Ramón Fernando Adán y Ramos Padrón Jesús Emmanuel, y el equipo tomó como proyecto asignado *Visualización de Impacto de Sismos*. Con el visto bueno del profesor, Adrian dejó obra pública y pasó a Sismos, tanto en el proyecto asignado como en las [fuentes alternas](#trabajo-extra-fuentes-alternas).
- **3-Noviembre-2026:** Fernando y Jesús dejaron el equipo. Desde las Prácticas 4 y 5 el equipo son Adrian y Samuel.
- **9-Diciembre-2026:** el proyecto asignado pasó del fork de Sismos a [fuentes alternas](https://github.com/Actronix09/fuentes-alternas), un repositorio que hicimos los dos a partir de los tres proyectos que se dieron al inicio del semestre: sismos, consumo de agua en la Ciudad de México y obra pública municipal. A cada uno le conservamos el modelo original de su artículo y le agregamos un hecho nuevo cargado desde una fuente oficial (USGS ComCat, SACMEX y SHCP), con su ETL, su API y su tablero. Lo cambiamos porque ahí ya estábamos haciendo el trabajo de las Prácticas 6 a 12, y el profesor nos dio el visto bueno siempre que cumpla con lo que pide cada práctica. El fork anterior ([Samuel-Hdzx07/Proyecto-Asig-Sismos](https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos)) se queda como registro del primer parcial. La versión publicada está en <https://actronix09.github.io/fuentes-alternas/>.

---

En este repositorio están las prácticas de *Bases de Datos*. A lo largo de ellas diseñamos la base de un **sistema de comandas para un salón de eventos**: los meseros levantan los pedidos de cada mesa, la cocina y el bar los preparan, y el cajero cobra cada cuenta, incluidos los paquetes contratados con anticipación. Empezamos con una entrevista al cliente, pasamos por el modelo entidad-relación extendido y el modelo relacional, y terminamos con una base en PostgreSQL poblada, normalizada y consultada en álgebra relacional.

Cada práctica tiene su sección abajo, con una tabla que enlaza a sus documentos, scripts y evidencias. Todo está ordenado por tipo y luego por práctica:

- `docs/practicaN/`: los documentos que se califican.
- `sql/practicaN/`: los scripts. El esquema y las migraciones están en `sql/esquema.sql` y `sql/migraciones/`.
- `evidencias/practicaN/`: las salidas y capturas que devolvió la base.
- `modelo/`: los diagramas.

## Índice

- [Práctica 1. Investigación, caso de estudio y entorno](#práctica-1-investigación-caso-de-estudio-y-entorno)
- [Práctica 2. Artículos y modelo entidad-relación extendido](#práctica-2-artículos-y-modelo-entidad-relación-extendido)
  - [Trabajo extra: fuentes alternas](#trabajo-extra-fuentes-alternas)
- [Práctica 3. Transformación al modelo relacional](#práctica-3-transformación-al-modelo-relacional)
- [Prácticas 4 y 5. Dominios, carga, permisos e integridad referencial](#prácticas-4-y-5-dominios-carga-permisos-e-integridad-referencial)
- [Prácticas 6, 7 y 8. Normalización, álgebra relacional y contenedor](#prácticas-6-7-y-8-normalización-álgebra-relacional-y-contenedor)
- [Prácticas 9, 10, 11 y 12. Cálculo, vistas, consultas, pruebas y flujo de integración](#prácticas-9-10-11-y-12-cálculo-vistas-consultas-pruebas-y-flujo-de-integración)
- [Documento de desarrollo](#documento-de-desarrollo)
- [Exposiciones](#exposiciones)
- [Evidencias de la entrega final](#evidencias-de-la-entrega-final)
- [Enunciados](#enunciados)
- [Diagramas](#diagramas)
- [Datos](#datos)

---

## Práctica 1. Investigación, caso de estudio y entorno

**Documentos de investigación en PDF:** [Investigación sobre bases de datos](<docs/practica1/investigación-bases-de-datos.pdf>) (introducción y marco teórico) · [Estado del arte](<docs/practica1/estado-del-arte.pdf>) · [Caso de estudio](<docs/practica1/caso-de-estudio.pdf>) (con la entrevista al cliente). Se generan desde los documentos de abajo con [`docs/LaTeX/Practica1/construir.sh`](<docs/LaTeX/Practica1/construir.sh>).

Los mismos documentos en Markdown, por sección:

- [Introducción](<docs/practica1/Introduccion.md>)
  - [Planteamiento del problema](<docs/practica1/Introduccion.md#planteamiento-del-problema>)
  - [Justificación](<docs/practica1/Introduccion.md#justificación>)
  - [Objetivo general](<docs/practica1/Introduccion.md#objetivo-general>)
  - [Objetivos específicos](<docs/practica1/Introduccion.md#objetivos-específicos>)
  - [Estado del arte](<docs/practica1/Introduccion.md#estado-del-arte>)
  - [Productos esperados](<docs/practica1/Introduccion.md#productos-esperados>)
  - [Referencias](<docs/practica1/Introduccion.md#referencias>)
- [Marco Teórico](<docs/practica1/MarcoTeorico.md>)
  - [Dato, información y bases de datos](<docs/practica1/MarcoTeorico.md#dato-información-y-bases-de-datos>)
  - [Características de una base de datos](<docs/practica1/MarcoTeorico.md#características-de-una-base-de-datos>)
  - [Archivos contra bases de datos](<docs/practica1/MarcoTeorico.md#archivos-contra-bases-de-datos>)
  - [Usuarios de una base de datos](<docs/practica1/MarcoTeorico.md#usuarios-de-una-base-de-datos>)
  - [Ciclo de vida de una base de datos](<docs/practica1/MarcoTeorico.md#ciclo-de-vida-de-una-base-de-datos>)
  - [Sistema gestor de bases de datos](<docs/practica1/MarcoTeorico.md#sistema-gestor-de-bases-de-datos>)
  - [Sistema de bases de datos](<docs/practica1/MarcoTeorico.md#sistema-de-bases-de-datos>)
  - [Modelos de datos](<docs/practica1/MarcoTeorico.md#modelos-de-datos>)
  - [Referencias](<docs/practica1/MarcoTeorico.md#referencias>)
- [Caso de Estudio](<docs/practica1/CasoDeEstudio.md>)
  - [Entrevista con el Cliente](<docs/practica1/CasoDeEstudio.md#entrevista-con-el-cliente>)
  - [Requerimientos de la base de datos](<docs/practica1/CasoDeEstudio.md#requerimientos-de-la-base-de-datos>)
  - [Requerimientos del sistema en general](<docs/practica1/CasoDeEstudio.md#requerimientos-del-sistema-en-general>)
  - [Diagrama Entidad-Relación](<docs/practica1/CasoDeEstudio.md#diagrama-entidad-relación>)
  - [Justificación del modelo](<docs/practica1/CasoDeEstudio.md#justificación-del-modelo>)
- [Control de Versiones (Git)](<docs/practica1/Control de Versiones.md>)
  - [Sistema Gestor de Versiones](<docs/practica1/Control de Versiones.md#sistema-gestor-de-versiones>)
  - [Definiciones](<docs/practica1/Control de Versiones.md#definiciones>)
  - [Flujo de Trabajo Basado en Ramas](<docs/practica1/Control de Versiones.md#flujo-de-trabajo-basado-en-ramas>)
  - [Referencias](<docs/practica1/Control de Versiones.md#referencias>)
- [Evidencias del Flujo de Git y Pull Request](<docs/practica1/Control de Versiones GIT y Pull Request.md>)
  - [Estructura de ramas del repositorio](<docs/practica1/Control de Versiones GIT y Pull Request.md#estructura-de-ramas-del-repositorio>)
  - [Pull Requests realizados](<docs/practica1/Control de Versiones GIT y Pull Request.md#pull-requests-realizados>)
  - [Historial completo del repositorio](<docs/practica1/Control de Versiones GIT y Pull Request.md#historial-completo-del-repositorio>)
- [Contenedores en Docker](<docs/practica1/Contenedores.md>)
  - [Diferencias entre contenedor y maquina virtual](<docs/practica1/Contenedores.md#diferencias-entre-contenedor-y-maquina-virtual>)
  - [Imagen](<docs/practica1/Contenedores.md#imagen>)
  - [Contenedor](<docs/practica1/Contenedores.md#contenedor>)
  - [Volumen](<docs/practica1/Contenedores.md#volumen>)
  - [Puerto publicado](<docs/practica1/Contenedores.md#puerto-publicado>)
  - [Respecto a un volumen](<docs/practica1/Contenedores.md#respecto-a-un-volumen>)
    - [¿Por qué es indispensable?](<docs/practica1/Contenedores.md#por-qué-es-indispensable>)
    - [¿Qué ocurre si no se declara?](<docs/practica1/Contenedores.md#qué-ocurre-si-no-se-declara>)
  - [Referencias](<docs/practica1/Contenedores.md#referencias>)
- [Persistencia del Volumen de Docker](<docs/practica1/Persistencia del Volumen de Docker.md>)
  - [Configuración del entorno](<docs/practica1/Persistencia del Volumen de Docker.md#configuración-del-entorno>)
  - [Creación del contenedor y la base de datos](<docs/practica1/Persistencia del Volumen de Docker.md#creación-del-contenedor-y-la-base-de-datos>)
  - [Eliminación del contenedor](<docs/practica1/Persistencia del Volumen de Docker.md#eliminación-del-contenedor>)
  - [Verificación de la persistencia](<docs/practica1/Persistencia del Volumen de Docker.md#verificación-de-la-persistencia>)
- [Entrevista con el Cliente](<docs/practica1/Entrevista.md>)
  - [Eventos y mesas](<docs/practica1/Entrevista.md#eventos-y-mesas>)
  - [Menu y productos](<docs/practica1/Entrevista.md#menu-y-productos>)
  - [Flujo de comandas](<docs/practica1/Entrevista.md#flujo-de-comandas>)
  - [Cobros y pagos](<docs/practica1/Entrevista.md#cobros-y-pagos>)
  - [Roles y permisos](<docs/practica1/Entrevista.md#roles-y-permisos>)
  - [Reportes](<docs/practica1/Entrevista.md#reportes>)
  - [Operacion y escalabilidad](<docs/practica1/Entrevista.md#operacion-y-escalabilidad>)

**Evidencias:** [contenedor y volumen de Docker](<evidencias/docker>) y [ramas y pull requests](<evidencias/git>). **Diagrama:** [entidad-relación](<modelo/diagrama-er.png>).

## Práctica 2. Artículos y modelo entidad-relación extendido

- [Análisis de los Tres Artículos de los Proyectos](<docs/practica2/InvestigaciónDeArticulos.md>)
  - [Artículo 1: "Cuando México tiembla: la historia contada por los datos"](<docs/practica2/InvestigaciónDeArticulos.md#articulo-1-cuando-méxico-tiembla-la-historia-contada-por-los-datos-villa-vargas-et-al-2026>)
  - [Artículo 2: "Territorial Information Retrieval from Heterogeneous Open Data..."](<docs/practica2/InvestigaciónDeArticulos.md#articulo-2-territorial-information-retrieval-from-heterogeneous-open-data-through-the-construction-of-a-data-warehouse-for-water-management-in-mexico-city-velázquez-arrieta-et-al-en-prensa>)
  - [Artículo 3: "A Dimensional Data Warehouse for Geospatial Monitoring of Municipal Public Works..."](<docs/practica2/InvestigaciónDeArticulos.md#articulo-3-a-dimensional-data-warehouse-for-geospatial-monitoring-of-municipal-public-works-with-an-evolution-path-toward-a-lakehouse-architecture-gonzález-casiano-et-al-en-prensa>)
  - [Referencias](<docs/practica2/InvestigaciónDeArticulos.md#referencias>)
- [Modelo Entidad-Relación Extendido del Sistema de Comandas](<docs/practica2/ModeloEntidadRelaciónExtendido.md>)
  - [El problema](<docs/practica2/ModeloEntidadRelaciónExtendido.md#el-problema>)
  - [Reconsideración de requisitos](<docs/practica2/ModeloEntidadRelaciónExtendido.md#reconsideración-de-requisitos>)
  - [Relaciones](<docs/practica2/ModeloEntidadRelaciónExtendido.md#relaciones>)
  - [Restricciones](<docs/practica2/ModeloEntidadRelaciónExtendido.md#restricciones>)
  - [Modelo en notación de Peter Chen](<docs/practica2/ModeloEntidadRelaciónExtendido.md#modelo-en-notación-de-peter-chen>)
  - [Justificación](<docs/practica2/ModeloEntidadRelaciónExtendido.md#justificación>)

**Diagramas:** [EER en notación de Peter Chen](<modelo/diagrama-eer-chen.png>) y [EER en notación Crow's Foot](<modelo/diagrama-eer-crowsfeet.png>).

### Trabajo extra: fuentes alternas

Repositorio: [Actronix09/fuentes-alternas](https://github.com/Actronix09/fuentes-alternas) (22 al 27-Octubre-2026).

Se ampliaron los almacenes de datos de los tres artículos con fuentes oficiales y citables. Cada sistema conserva el modelo original y suma un hecho nuevo, cargado con un ETL que se puede repetir y verificar. No se generaron registros ficticios.

| Sistema | Fuente agregada | Quién lo hizo |
| :-- | :-- | :-- |
| Sismos | USGS ANSS ComCat, cruzado con el catálogo del SSN | **Adrian:** esquema, ETL, cruce con ComCat, hallazgo de las fechas recorridas e integración con la interfaz original (22 y 23-Octubre) |
| Sismos: población y Norteamérica | Census Bureau, Statistics Canada y eventos de ComCat en EE. UU. y Canadá | **Samuel** (27-Octubre) |
| Agua CDMX | SACMEX, reportes ciudadanos de agua | **Samuel:** ETL, integración y grafo RDF (23-Octubre) |
| Obra pública | SHCP, gasto federalizado (SRFT) 2025 | **Samuel:** ETL y expedientes (23-Octubre) |

Adrian armó la base del repositorio (22-Octubre) y el 27-Octubre separó los tres sistemas en un script por fuente.

Cómo se ejecuta y qué se demuestra: [`README.md`](https://github.com/Actronix09/fuentes-alternas/blob/main/README.md) y [`ENTREGA.md`](https://github.com/Actronix09/fuentes-alternas/blob/main/ENTREGA.md) del repositorio.

## Práctica 3. Transformación al modelo relacional

- [Entorno de Trabajo de la Práctica 3](<docs/practica3/EntornoPractica3.md>)
  - [Rama de trabajo](<docs/practica3/EntornoPractica3.md#rama-de-trabajo>)
  - [Levantamiento del gestor](<docs/practica3/EntornoPractica3.md#levantamiento-del-gestor>)
  - [Base de datos vacía](<docs/practica3/EntornoPractica3.md#base-de-datos-vacía>)
- [Inventario del Modelo Entidad-Relación Extendido](<docs/practica3/InventarioModeloEER.md>)
  - [Entidades fuertes](<docs/practica3/InventarioModeloEER.md#entidades-fuertes>)
  - [Entidades débiles](<docs/practica3/InventarioModeloEER.md#entidades-débiles>)
  - [Relaciones](<docs/practica3/InventarioModeloEER.md#relaciones>)
  - [Jerarquías de generalización y especialización](<docs/practica3/InventarioModeloEER.md#jerarquías-de-generalización-y-especialización>)
  - [Atributos multivaluados, compuestos y derivados](<docs/practica3/InventarioModeloEER.md#atributos-multivaluados-compuestos-y-derivados>)
  - [Relaciones ternarias o de orden superior](<docs/practica3/InventarioModeloEER.md#relaciones-ternarias-o-de-orden-superior>)
  - [Preguntas previas a la transformación](<docs/practica3/InventarioModeloEER.md#preguntas-previas-a-la-transformación>)
  - [Resumen del inventario](<docs/practica3/InventarioModeloEER.md#resumen-del-inventario>)
- [Reglas de Transformación del Modelo EER al Modelo Relacional](<docs/practica3/ReglasDeTransformacion.md>)
  - [Notación](<docs/practica3/ReglasDeTransformacion.md#notación>)
  - [Decisiones de tipos de dato](<docs/practica3/ReglasDeTransformacion.md#decisiones-de-tipos-de-dato>)
  - [Parte 3 — Reglas de transformación básicas](<docs/practica3/ReglasDeTransformacion.md#parte-3--reglas-de-transformación-básicas>)
    - [Regla 1: entidades fuertes](<docs/practica3/ReglasDeTransformacion.md#regla-1-entidades-fuertes>)
    - [Regla 2: atributos compuestos](<docs/practica3/ReglasDeTransformacion.md#regla-2-atributos-compuestos>)
    - [Regla 3: atributos multivaluados](<docs/practica3/ReglasDeTransformacion.md#regla-3-atributos-multivaluados>)
    - [Atributos derivados](<docs/practica3/ReglasDeTransformacion.md#atributos-derivados>)
  - [Parte 4 — Transformación de relaciones](<docs/practica3/ReglasDeTransformacion.md#parte-4--transformación-de-relaciones>)
    - [Regla 4: relaciones uno a muchos](<docs/practica3/ReglasDeTransformacion.md#regla-4-relaciones-uno-a-muchos>)
    - [Regla 5: relaciones muchos a muchos](<docs/practica3/ReglasDeTransformacion.md#regla-5-relaciones-muchos-a-muchos>)
    - [Regla 6: relaciones uno a uno](<docs/practica3/ReglasDeTransformacion.md#regla-6-relaciones-uno-a-uno>)
    - [Regla 7: relaciones de orden superior](<docs/practica3/ReglasDeTransformacion.md#regla-7-relaciones-de-orden-superior>)
    - [Resumen de relaciones y regla aplicada](<docs/practica3/ReglasDeTransformacion.md#resumen-de-relaciones-y-regla-aplicada>)
    - [Acciones referenciales](<docs/practica3/ReglasDeTransformacion.md#acciones-referenciales>)
  - [Parte 5 — Entidades débiles y jerarquías](<docs/practica3/ReglasDeTransformacion.md#parte-5--entidades-débiles-y-jerarquías>)
    - [Regla 8: entidades débiles](<docs/practica3/ReglasDeTransformacion.md#regla-8-entidades-débiles>)
    - [Regla 9: jerarquías](<docs/practica3/ReglasDeTransformacion.md#regla-9-jerarquías>)
    - [Jerarquía de Usuario](<docs/practica3/ReglasDeTransformacion.md#jerarquía-de-usuario>)
    - [Lo que el esquema no puede garantizar](<docs/practica3/ReglasDeTransformacion.md#lo-que-el-esquema-no-puede-garantizar>)
    - [Tablas resultantes](<docs/practica3/ReglasDeTransformacion.md#tablas-resultantes>)
- [Esquema Relacional, DDL Ejecutado y Diccionario](<docs/practica3/ModeloRelacional.md>)
  - [6.1 Esquema completo](<docs/practica3/ModeloRelacional.md#61-esquema-completo>)
  - [6.2 Script de definición de datos](<docs/practica3/ModeloRelacional.md#62-script-de-definición-de-datos>)
  - [6.3 Diagrama relacional](<docs/practica3/ModeloRelacional.md#63-diagrama-relacional>)
  - [6.4 Diccionario de datos](<docs/practica3/ModeloRelacional.md#64-diccionario-de-datos>)
  - [6.5 Preservación del significado](<docs/practica3/ModeloRelacional.md#65-preservación-del-significado>)
- [Diccionario de Datos del Sistema de Comandas](<docs/practica3/DiccionarioDeDatos.md>)
  - [Convenciones](<docs/practica3/DiccionarioDeDatos.md#convenciones>)
  - [evento](<docs/practica3/DiccionarioDeDatos.md#evento>)
  - [evento_organizador](<docs/practica3/DiccionarioDeDatos.md#evento_organizador>)
  - [usuario](<docs/practica3/DiccionarioDeDatos.md#usuario>)
  - [mesero](<docs/practica3/DiccionarioDeDatos.md#mesero>)
  - [bar_cocina](<docs/practica3/DiccionarioDeDatos.md#bar_cocina>)
  - [cajero_admin](<docs/practica3/DiccionarioDeDatos.md#cajero_admin>)
  - [mesa](<docs/practica3/DiccionarioDeDatos.md#mesa>)
  - [cuenta](<docs/practica3/DiccionarioDeDatos.md#cuenta>)
  - [producto](<docs/practica3/DiccionarioDeDatos.md#producto>)
  - [ingrediente](<docs/practica3/DiccionarioDeDatos.md#ingrediente>)
  - [receta](<docs/practica3/DiccionarioDeDatos.md#receta>)
  - [paquete](<docs/practica3/DiccionarioDeDatos.md#paquete>)
  - [paquete_producto](<docs/practica3/DiccionarioDeDatos.md#paquete_producto>)
  - [acuerdo](<docs/practica3/DiccionarioDeDatos.md#acuerdo>)
  - [comanda](<docs/practica3/DiccionarioDeDatos.md#comanda>)
  - [pago](<docs/practica3/DiccionarioDeDatos.md#pago>)
  - [anticipo](<docs/practica3/DiccionarioDeDatos.md#anticipo>)
  - [Vistas de atributos derivados](<docs/practica3/DiccionarioDeDatos.md#vistas-de-atributos-derivados>)

**Scripts:** [`esquema.sql`](<sql/esquema.sql>), [`pruebas-validas.sql`](<sql/pruebas-validas.sql>), [`inserts-rechazados.sql`](<sql/inserts-rechazados.sql>) y [`datos-ejemplo.sql`](<sql/datos-ejemplo.sql>). **Evidencias:** [levantamiento y base vacía](<evidencias/practica3/parte1>) y [ejecución del esquema y rechazos](<evidencias/practica3/parte6>). **Diagrama:** [relacional](<modelo/diagrama-relacional.png>).

## Prácticas 4 y 5. Dominios, carga, permisos e integridad referencial

- [Entorno de Trabajo de las Prácticas 4 y 5](<docs/practica4/EntornoPractica4y5.md>)
  - [Rama de trabajo](<docs/practica4/EntornoPractica4y5.md#rama-de-trabajo>)
  - [Estructura de carpetas](<docs/practica4/EntornoPractica4y5.md#estructura-de-carpetas>)
  - [Levantamiento del gestor](<docs/practica4/EntornoPractica4y5.md#levantamiento-del-gestor>)
- Práctica 4
  - [Tipos de dato y dominios](<docs/practica4/dominios.md>)
    - [Dominios reutilizables](<docs/practica4/dominios.md#dominios-reutilizables>)
    - [Tipos por columna](<docs/practica4/dominios.md#tipos-por-columna>)
    - [Restricciones y reglas del dominio](<docs/practica4/dominios.md#restricciones-y-reglas-del-dominio>)
  - [Fuente de Datos](<docs/practica4/fuente.md>)
    - [Dónde se buscó](<docs/practica4/fuente.md#dónde-se-buscó>)
    - [Decisión](<docs/practica4/fuente.md#decisión>)
    - [Catálogo del salón de eventos](<docs/practica4/fuente.md#catálogo-del-salón-de-eventos>)
    - [Datos sintéticos](<docs/practica4/fuente.md#datos-sintéticos>)
  - [Script de Carga](<docs/practica4/carga.md>)
    - [Cómo cumple cada requisito](<docs/practica4/carga.md#cómo-cumple-cada-requisito>)
    - [Salida de las dos ejecuciones](<docs/practica4/carga.md#salida-de-las-dos-ejecuciones>)
    - [Comparación de tiempos](<docs/practica4/carga.md#comparación-de-tiempos>)
    - [Registro de rechazos](<docs/practica4/carga.md#registro-de-rechazos>)
  - [Pruebas de restricciones de dominio](<docs/practica4/pruebas-dominio.md>)
  - [Usuarios y Permisos](<docs/practica4/permisos.md>)
    - [Roles y usuarios](<docs/practica4/permisos.md#roles-y-usuarios>)
    - [Pruebas](<docs/practica4/permisos.md#pruebas>)
    - [`REVOKE`](<docs/practica4/permisos.md#revoke>)
    - [Matriz de permisos](<docs/practica4/permisos.md#matriz-de-permisos>)
- Práctica 5
  - [Claves foráneas y acciones referenciales](<docs/practica5/referencias.md>)
    - [Inventario y justificación por clave](<docs/practica5/referencias.md#inventario-y-justificación-por-clave>)
  - [Pruebas de integridad referencial](<docs/practica5/pruebas-referenciales.md>)
    - [Pruebas de las acciones referenciales](<docs/practica5/pruebas-referenciales.md#pruebas-de-las-acciones-referenciales>)
    - [Clave foránea inexistente y orden de carga](<docs/practica5/pruebas-referenciales.md#clave-foránea-inexistente-y-orden-de-carga>)
    - [Auditorías que deben devolver cero filas](<docs/practica5/pruebas-referenciales.md#auditorías-que-deben-devolver-cero-filas>)
  - [Edición de Valores y Transacciones](<docs/practica5/edicion-de-valores.md>)
    - [Inserciones](<docs/practica5/edicion-de-valores.md#1-inserciones>)
    - [Actualizaciones](<docs/practica5/edicion-de-valores.md#2-actualizaciones>)
    - [Borrados](<docs/practica5/edicion-de-valores.md#3-borrados>)
    - [Transacción con punto de recuperación](<docs/practica5/edicion-de-valores.md#4-transacción-con-punto-de-recuperación>)
    - [Transacción que falla a la mitad](<docs/practica5/edicion-de-valores.md#5-transacción-que-falla-a-la-mitad>)
  - Trabajo por integrante
    - [Damas Garnica Adrian](<docs/practica5/integrantes/Damas_Garnica_Adrian.md>)
    - [Hernandez Barrios Samuel Rodrigo](<docs/practica5/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md>)

### Ejercicios, scripts y evidencias

| Ejercicio | Documento | Archivos ejecutables | Evidencia |
| :-- | :-- | :-- | :-- |
| 1.1 y 1.2. Dominios y restricciones | [`dominios.md`](<docs/practica4/dominios.md>) | [`sql/migraciones/`](<sql/migraciones>) | Mensajes en [`pruebas-dominio.md`](<docs/practica4/pruebas-dominio.md>) |
| 1.3. Fuente de datos | [`fuente.md`](<docs/practica4/fuente.md>) | [`generar_datos.py`](<sql/carga/generar_datos.py>) | [`sql/datos/`](<sql/datos>) |
| 1.4. Script de carga | [`carga.md`](<docs/practica4/carga.md>) | [`poblar.sh`](<sql/carga/poblar.sh>), [`probar_rechazos.sh`](<sql/carga/probar_rechazos.sh>) y [`comparar_tiempos.sh`](<sql/carga/comparar_tiempos.sh>) | [`evidencias/practica4/`](<evidencias/practica4>) |
| 1.5. Pruebas de dominio | [`pruebas-dominio.md`](<docs/practica4/pruebas-dominio.md>) | [`inserts-rechazados.sql`](<sql/inserts-rechazados.sql>) y [`pruebas-validas.sql`](<sql/pruebas-validas.sql>) | Mensajes en el documento |
| 1.6. Usuarios y permisos | [`permisos.md`](<docs/practica4/permisos.md>) | [`099-permisos.sql`](<sql/migraciones/099-permisos.sql>) y [`probar_permisos.sh`](<sql/carga/probar_permisos.sh>) | [`permisos.txt`](<evidencias/practica4/permisos.txt>) |
| 2.1 y 2.2. Claves foráneas y acciones | [`referencias.md`](<docs/practica5/referencias.md>) | [`esquema.sql`](<sql/esquema.sql>) | Tabla del documento |
| 2.3. Pruebas de integridad | [`pruebas-referenciales.md`](<docs/practica5/pruebas-referenciales.md>) | [`pruebas-referenciales.sql`](<sql/practica5/pruebas-referenciales.sql>) | [`pruebas-referenciales.txt`](<evidencias/practica5/pruebas-referenciales.txt>) |
| 2.4. Edición de valores y transacciones | [`edicion-de-valores.md`](<docs/practica5/edicion-de-valores.md>) | [`edicion-de-valores.sql`](<sql/practica5/edicion-de-valores.sql>) y [`edicion-de-valores.sh`](<sql/practica5/edicion-de-valores.sh>) | [`edicion-de-valores.txt`](<evidencias/practica5/edicion-de-valores.txt>) |
| 2.6. Damas Garnica Adrian | [`Damas_Garnica_Adrian.md`](<docs/practica5/integrantes/Damas_Garnica_Adrian.md>) | [`experimento-2.6-adrian.sql`](<sql/practica5/experimento-2.6-adrian.sql>) y [`experimento-2.6-adrian.sh`](<sql/practica5/experimento-2.6-adrian.sh>) | [`experimento-2.6-adrian.txt`](<evidencias/practica5/experimento-2.6-adrian.txt>) |
| 2.6. Hernandez Barrios Samuel Rodrigo | [`Hernandez_Barrios_Samuel_Rodrigo.md`](<docs/practica5/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md>) | [`experimento-2.6-samy.sql`](<sql/practica5/experimento-2.6-samy.sql>) | [`experimento-2.6-samy.txt`](<evidencias/practica5/experimento-2.6-samy.txt>) |

El proyecto asignado (los ejercicios 1.7 y 2.5, y las comprobaciones de 2.3 sobre su base) se trabaja y se documenta por separado.

### Migración 003: cobro de los paquetes

La migración [`003-cobro-paquetes.sql`](<sql/migraciones/003-cobro-paquetes.sql>) hace que lo incluido en el paquete de un evento cueste 0 hasta la cantidad acordada; al acabarse, cada producto se cobra, se bloquea o se carga a la cuenta del anfitrión. Agrega las columnas `acuerdo.modo_cobro`, `comanda.tipo_cobro` y `evento.secuencial_anfitrion` y la clave foránea 26. Se prueba con la prueba válida 16 y los rechazos 37 a 39 (`make -C sql pruebas`), y está documentada en el [Diccionario de Datos](<docs/practica3/DiccionarioDeDatos.md>), el [Modelo Relacional](<docs/practica3/ModeloRelacional.md>), [`dominios.md`](<docs/practica4/dominios.md>) y [`referencias.md`](<docs/practica5/referencias.md>).

### Cómo se reproduce

Con el contenedor levantado (`make -C sql levantar`) y `sql/carga/.env` ya lleno:

```bash
# Esquema, migraciones y pruebas de dominio y de integridad, sobre comandas_pruebas
make -C sql pruebas

# Carga de la base y pruebas de sus usuarios
sql/carga/poblar.sh
sql/carga/probar_permisos.sh

# Edición de valores y experimentos individuales, sobre copias de la base
sql/practica5/edicion-de-valores.sh
sql/practica5/experimento-2.6-adrian.sh
make -C sql experimento-samy
```

## Prácticas 6, 7 y 8. Normalización, álgebra relacional y contenedor

> **En desarrollo** en la rama `practica6-8`.

| Parte | Entregable | Estado |
| :-- | :-- | :-- |
| Normalización | [`normalizacion.md`](<docs/practica6-8/normalizacion.md>): pautas de diseño, dependencias funcionales con su regla del negocio, claves candidatas, conjunto mínimo y formas normales | Listo, con la [comparación de $F$ con otro equipo](<docs/practica6-8/normalizacion.md#5-comparación-con-otro-equipo>) |
| Migración de normalización | [`004-estacion.sql`](<sql/migraciones/004-estacion.sql>): saca el estado de la estación de `bar_cocina` a la tabla `estacion` ([evidencia](<evidencias/practica6-8/1.3-migracion-004.txt>)) | Lista, con el [diagrama](<modelo/diagrama-relacional.svg>) actualizado |
| Almacén y formas normales | [`normalizacion.md`](https://github.com/Actronix09/fuentes-alternas/blob/practica6-8/sismos-usgs/practicas-6-8/normalizacion.md) en fuentes alternas: formas normales de las dimensiones de Sismos y cuándo conviene desnormalizar | Listo; falta aterrizar la desnormalización en el sistema de comandas |
| Datos en RelaX | [`exportar-grupo.sh`](<sql/practica6-8/relax/exportar-grupo.sh>) genera [`grupo.txt`](<sql/practica6-8/relax/grupo.txt>) desde la base ([2.1](<docs/practica6-8/algebra.md#21-los-datos-en-relax>)) | Listo |
| Consultas en álgebra | [`algebra.md`](<docs/practica6-8/algebra.md#22-consultas-en-álgebra>) y [`consultas/`](<sql/practica6-8/consultas/>): 13 consultas con su árbol de RelaX y su SQL, que devuelven las mismas filas ([evidencia](<evidencias/practica6-8/2.2-comprobacion.txt>)) | Listo |
| Álgebra del proyecto asignado | [`consultas-sistema.md`](https://github.com/Actronix09/fuentes-alternas/blob/practica6-8/sismos-usgs/practicas-6-8/consultas-sistema.md) en fuentes alternas: tres consultas de Sismos con su expresión, su árbol y su SQL ([resultados](https://github.com/Actronix09/fuentes-alternas/blob/practica6-8/sismos-usgs/practicas-6-8/evidencia/resultados-sistema.txt)) | Listo |
| Contenedor | [`entorno/practica6-8/`](<entorno/practica6-8/README.md>): `docker compose -f entorno/practica6-8/compose.yaml up --exit-code-from consultas` arma la base normalizada (la 004 al final, sobre la base poblada), regenera el grupo de RelaX y corre las 13 consultas ([salida](<evidencias/practica6-8/4-contenedor.txt>)) | Listo; [prueba limpia de Samy](<entorno/practica6-8/README.md#verification-on-a-clean-clone>) |
| Trabajo por integrante | [Damas Garnica Adrian](<docs/practica6-8/integrantes/Damas_Garnica_Adrian.md>): consultas I1–I3 de Comandas (reunión externa, división y agrupación) con su captura de RelaX y su SQL ([evidencia](<evidencias/practica6-8/integrantes/adrian-consultas.txt>)) y la descomposición de `bar_cocina`. [Hernandez Barrios Samuel Rodrigo](<docs/practica6-8/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md>): consultas I1–I3 del DW de Sismos, descomposición de `bar_cocina` y enlaces al trabajo en fuentes alternas | Listo |

## Prácticas 9, 10, 11 y 12. Cálculo, vistas, consultas, pruebas y flujo de integración

![CI](https://github.com/Actronix09/BD-Sistema-de-Comandas/actions/workflows/practica9-12.yml/badge.svg)

Un solo comando, desde la raíz del repositorio, arma la base con sus vistas, el histórico, la auditoría y los procedimientos, corre cada consulta mostrando su pregunta y su resultado, y termina con las pruebas (sale con error si alguna falla):

```bash
docker compose -f entorno/practica9-12/compose.yaml up --exit-code-from consultas
```

Los detalles están en el [README del contenedor](<entorno/practica9-12/README.md>). En cada Pull Request, el flujo [`practica9-12.yml`](<.github/workflows/practica9-12.yml>) reconstruye la base desde los scripts, carga los datos, corre las consultas y las pruebas.

| Parte | Documento | Scripts | Evidencia |
| :-- | :-- | :-- | :-- |
| 1. Cálculo relacional | [`calculo.md`](<docs/practica9-12/calculo.md>) | [`calculo/`](<sql/practica9-12/calculo/>) | [`1-calculo.txt`](<evidencias/practica9-12/1-calculo.txt>), [comprobación en RelaX](<evidencias/practica9-12/1-relax-comprobacion.txt>) y [capturas](<evidencias/practica9-12/relax/>) |
| 2.1 La base desde cero | [`base-desde-cero.md`](<docs/practica9-12/base-desde-cero.md>) | [`2.1-base-desde-cero.sh`](<sql/practica9-12/2.1-base-desde-cero.sh>) | [`2.1-segunda-corrida.txt`](<evidencias/practica9-12/2.1-segunda-corrida.txt>) |
| 2.2 Vistas | [`vistas.md`](<docs/practica9-12/vistas.md>) | [`005-vistas.sql`](<sql/migraciones/005-vistas.sql>) | [`2.2-vistas.txt`](<evidencias/practica9-12/2.2-vistas.txt>) |
| 2.3 Portabilidad (SQLite) | [`portabilidad.md`](<docs/practica9-12/portabilidad.md>) | [`portabilidad/`](<sql/practica9-12/portabilidad/>) | [`2.3-portabilidad.txt`](<evidencias/practica9-12/2.3-portabilidad.txt>) |
| 2.4 Edición en lote | [`edicion-en-lote.md`](<docs/practica9-12/edicion-en-lote.md>) | [`006-historico.sql`](<sql/migraciones/006-historico.sql>) y [`2.4-archivar.sql`](<sql/practica9-12/2.4-archivar.sql>) | [`2.4-archivar.txt`](<evidencias/practica9-12/2.4-archivar.txt>) y [`2.4-pruebas.txt`](<evidencias/practica9-12/2.4-pruebas.txt>) |
| 3.1 Consultas del proyecto | [`consultas.md`](<docs/practica9-12/consultas.md>) | [`consultas/`](<sql/practica9-12/consultas/>) | [`3.1-consultas.txt`](<evidencias/practica9-12/3.1-consultas.txt>) |
| 3.2 Cuestionario 21-40 | [`cuestionario-21-40.md`](<docs/practica9-12/cuestionario-21-40.md>) | [`cuestionario-21-40.sql`](<sql/practica9-12/cuestionario-21-40.sql>) | [`3.2-cuestionario.txt`](<evidencias/practica9-12/3.2-cuestionario.txt>) |
| 3.3 Rendimiento | [`rendimiento.md`](<docs/practica9-12/rendimiento.md>) | [`3.3-rendimiento.sql`](<sql/practica9-12/rendimiento/3.3-rendimiento.sql>) | [`3.3-rendimiento.txt`](<evidencias/practica9-12/3.3-rendimiento.txt>) |
| Trabajo individual de Samy | [`Hernandez_Barrios_Samuel_Rodrigo.md`](<docs/practica9-12/integrantes/Hernandez_Barrios_Samuel_Rodrigo.md>) | [`integrantes/samy/`](<sql/practica9-12/integrantes/samy/>) | Tres consultas propias, una correlacionada, explicación de `tg_producto_auditoria` y [resultados](<evidencias/practica9-12/integrantes/samy-consultas.txt>) |
| 4.1 y 4.2 Disparadores | [`disparadores.md`](<docs/practica9-12/disparadores.md>) | [`universidad/`](<sql/practica9-12/universidad/>), [`007-auditoria.sql`](<sql/migraciones/007-auditoria.sql>) y [`pruebas/`](<sql/practica9-12/pruebas/>) | [`4.1-inscritos.txt`](<evidencias/practica9-12/4.1-inscritos.txt>) y [`4.2-disparadores.txt`](<evidencias/practica9-12/4.2-disparadores.txt>) |
| 4.3 y 4.4 Procedimientos y permisos | [`procedimientos.md`](<docs/practica9-12/procedimientos.md>) | [`008-procedimientos.sql`](<sql/migraciones/008-procedimientos.sql>) y [`100-permisos-procedimientos.sql`](<sql/migraciones/100-permisos-procedimientos.sql>) | [`4.3-procedimientos.txt`](<evidencias/practica9-12/4.3-procedimientos.txt>) y [`4.4-permisos.txt`](<evidencias/practica9-12/4.4-permisos.txt>) |
| 5. Contenedor y GitHub Actions | [README del contenedor](<entorno/practica9-12/README.md>) | [`compose.yaml`](<entorno/practica9-12/compose.yaml>) y [`practica9-12.yml`](<.github/workflows/practica9-12.yml>) | [#49](https://github.com/Actronix09/BD-Sistema-de-Comandas/pull/49) pasa; [#50](https://github.com/Actronix09/BD-Sistema-de-Comandas/pull/50) falla a propósito en «Pruebas de la Parte 4» ([corrida](https://github.com/Actronix09/BD-Sistema-de-Comandas/actions/runs/48750307809)). Capturas: [pasa](<evidencias/practica9-12/5-pasa-pr49.png>), [falla](<evidencias/practica9-12/5-falla-pr50.png>) y [#50 cerrado sin fusionar](<evidencias/practica9-12/5-pr50-cerrado.png>). Prueba del clon limpio: [captura de Docker](<evidencias/practica9-12/5-clon-limpio.png>) y [salida completa](<evidencias/practica9-12/5-clon-limpio.txt>). |

### Uso de IA generativa

Usamos Claude (Anthropic), a través de Claude Code, como asistente de redacción y de programación en las Prácticas 6 a 12: redactó borradores de scripts, pruebas y documentos, los ejecutó y revisó su salida. Revisamos cada cambio antes de confirmarlo y las decisiones de diseño son nuestras. El detalle de cada contenedor está en su README ([6, 7 y 8](<entorno/practica6-8/README.md#use-of-generative-ai>) y [9 a 12](<entorno/practica9-12/README.md#use-of-generative-ai>)).

## Documento de desarrollo

El reporte del proyecto se encuentra en:

**[Proyecto BD.pdf](<docs/LaTeX/Proyecto BD.pdf>)** (fuente LaTeX en [docs/LaTeX](<docs/LaTeX>))

Reúne todo el desarrollo, de la Práctica 1 a la 12, más el sistema y su demo publicada, con los esquemas, las capturas y las evidencias de cada práctica. Los documentos de la Práctica 1 están en Markdown: [Introducción](<docs/practica1/Introduccion.md>), [Marco Teórico](<docs/practica1/MarcoTeorico.md>) y [Caso de Estudio](<docs/practica1/CasoDeEstudio.md>), y la entrevista completa en [Entrevista con el Cliente](<docs/practica1/Entrevista.md>). El PDF original de la Práctica 1 se conserva en el [historial del repositorio](https://github.com/Actronix09/BD-Sistema-de-Comandas/blob/676a8ce75e86d5d341c4220d39607c6e51b79997/docs/LaTeX/Practica%201.pdf).

1. Introducción
2. Marco teórico
3. Metodología y entorno de trabajo
4. Caso de estudio y requerimientos
5. Diseño conceptual
6. Diseño lógico
7. Implementación
8. Población de la base de datos
9. Integridad referencial y manipulación de datos
10. Normalización (Práctica 6)
11. Álgebra relacional y contenedor (Prácticas 7 y 8)
12. Cálculo relacional, vistas y consultas (Prácticas 9 y 10)
13. Disparadores, procedimientos y permisos (Práctica 11)
14. Pruebas e integración continua (Práctica 12)
15. El sistema y la demo publicada
16. Resultados y conclusiones, con las conclusiones personales de cada integrante
- Referencias
- Anexo 1. Diccionario de datos
- Anexo 2. Matriz de permisos

## Exposiciones

La presentación del primer parcial está en **[Exposicion-primer-parcial.pdf](<docs/exposicion/Exposicion-primer-parcial.pdf>)**. Son 18 diapositivas: el problema y la entrevista, la propuesta, los tres diagramas, la landing y el prototipo, el proyecto asignado de entonces (*Seismic Data Visualization System for Mexico*, con lo que nos costó levantarlo), su modelo ER, los tres artículos y un anexo con una consulta.

La presentación de la exposición final (12 de diciembre) está en **[Exposicion-final.pdf](<docs/exposicion/Exposicion-final.pdf>)**. Son 16 diapositivas: el problema y la entrevista, la propuesta, los diagramas ER, EER y relacional, la normalización de `bar_cocina`, la landing, la arquitectura, la demo en línea, el proyecto asignado (fuentes alternas) y los artículos de cada integrante.

## Evidencias de la entrega final

Las capturas del proyecto propio para el portafolio están en **[`evidencias/entrega-final/`](<evidencias/entrega-final/README.md>)**, en una galería por parcial con lo que comprueba cada una: los diagramas y la landing del primero, el registro desde la página pública con su `SELECT` y el diagrama de arquitectura del segundo, y la versión final funcionando del tercero.

## Enunciados

Los enunciados de las prácticas y de los proyectos parciales, tal como los publicó el profesor, están en [`docs/enunciados/`](<docs/enunciados>):

- [Prácticas 4 y 5](<docs/enunciados/Prácticas 4 y 5.md>)
- [Prácticas 6, 7 y 8](<docs/enunciados/Prácticas 6, 7 y 8.md>)
- [Prácticas 9, 10, 11 y 12](<docs/enunciados/Prácticas 9, 10, 11 y 12.md>)
- [Proyecto del primer parcial](<docs/enunciados/Proyecto parcial 1.md>)
- [Proyecto del segundo parcial](<docs/enunciados/Proyecto parcial 2.md>)

## Diagramas

- [Diagrama entidad-relación](<modelo/diagrama-er.png>)
- [Diagrama entidad-relación extendido en notación de Peter Chen](<modelo/diagrama-eer-chen.png>)
- [Diagrama entidad-relación extendido en notación Crow's Foot](<modelo/diagrama-eer-crowsfeet.png>)
- [Diagrama relacional del sistema de comandas](<modelo/diagrama-relacional.png>), con las migraciones 001 a 008
- [Diagrama de arquitectura del despliegue](<modelo/diagrama-arquitectura.png>), hecho con Mermaid ([fuente](<modelo/diagrama-arquitectura.mmd>))

## Datos

La base se puebla con el menú real del salón de eventos, con recetas estimadas y con datos **sintéticos**: usuarios, eventos, mesas, cuentas, comandas, pagos y anticipos. Además, **92 de los 214 productos y 123 de los 208 ingredientes son inventados** y no existen en el salón. El detalle y las referencias están en [Fuente de Datos](<docs/practica4/fuente.md>).

Se puebla con un solo comando, después de copiar `sql/carga/.env.example` a `sql/carga/.env` y llenar sus valores:

```bash
sql/carga/poblar.sh
```

Los datos sintéticos se vuelven a generar con `python3 sql/carga/generar_datos.py`. Más detalles en [Script de Carga](<docs/practica4/carga.md>).

## Licencia

Este proyecto se distribuye bajo la [Licencia MIT](<LICENSE>).
