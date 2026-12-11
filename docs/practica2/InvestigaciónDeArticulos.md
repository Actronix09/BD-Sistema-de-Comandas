# Análisis de los Tres Artículos de los Proyectos

Investigamos los artículos de _Datos sísmicos_, _Consumo del agua en la Ciudad de México_ y _Obra pública municipal_. Los analizamos para tener un panorama más amplio de cómo se diseña un Data Warehouse, y usarlo en esta práctica, en las siguientes y en nuestro proyecto final.

---

## Articulo 1: "Cuando México tiembla: la historia contada por los datos" [(Villa Vargas et al., 2026)](#ref-1)

### Problema Abordado

México es muy susceptible a los sismos por su cercanía al Cinturón de Fuego, donde se juntan la Placa Norteamericana, la del Pacífico, la de Rivera, la de Cocos y la del Caribe. Los sismos, a diferencia de otros desastres naturales, no se pueden predecir. Lo único que se puede hacer para reducir el daño es estudiar muchos datos de sismos: profundidad de origen, intensidad, punto exacto de la superficie donde ocurrió y qué tanto se movió el suelo.

El *Sistema Sismológico Nacional* (SSN) recopila sismos desde 1900 y ya junta más de 300,000 registros. El problema es que los guarda en *archivos de valores separados por comas* (CSV), enormes y en crudo, que solo tienen sentido para un técnico. Además, para análisis más profundos, como saber qué poblaciones quedan expuestas a un sismo, hacen falta SQL, sistemas de información geográfica o scripts de análisis espacial que pocos usan. Por eso el análisis se queda en lecturas, coordenadas y marcas de tiempo.

### Manejo de datos del sistema

Un pipeline en Python digiere los CSV y los pasa a un Data Warehouse con SQL DDL y DML, en tres pasos:

1. **Extracción.** Obtiene los CSV del SSN y convierte la codificación de `latin1`/`ISO-8859-1` a `UTF-8`.
2. **Validación y limpieza.**
   - Descarta lo que no esté dentro del rectángulo $\text{Latitud} \in [14.0 ^\circ N,33.0 ^\circ N]$, $\text{Longitud} \in [-118.0 ^\circ W,-86.0 ^\circ W]$ o que caiga en océano abierto.
   - Descarta los registros con campos nulos o ambiguos (`"en revisión"`, `"null"`, `"no disponible"`), es decir, sin magnitud o sin profundidad numérica.
   - Convierte `Fecha` y `Hora` a `TIMESTAMP WITH TIME ZONE` o `ISO-8601`, y `Magnitud` y `Profundidad` a `FLOAT8`.
3. **Transformación y carga directa.** En vez de insertar fila por fila, el script genera un archivo SQL en bloques masivos, crea el DDL de las tablas relacionales y ejecuta el DML directo en el motor.

### Modelado de la Información

El Data Warehouse es un esquema en estrella dentro de PostgreSQL: los hechos van separados de las dimensiones y se conectan con llaves subrogadas, lo que acelera los JOIN. Hay un detalle de fondo: el catálogo del SSN cubre 125 años (1900-2025), pero los censos del INEGI son capturas estáticas y recientes, así que no se puede cruzar un sismo antiguo con el censo del año en que ocurrió. Por eso la tabla de hechos, `fact_impacto_sismos_imputed`, no guarda datos censales reales sino métricas **imputadas** de población y actividad económica expuesta, según qué tan cerca está el sismo de los centros de población actuales.

Se relaciona con cuatro dimensiones, y en total solo existen esas 5 tablas:

- El sismo (magnitud, profundidad, fecha, hora).
- La zona territorial, que ya trae la población y densidad del INEGI, en vez de tener una dimensión de población aparte, para no complicar los JOIN.
- El tiempo, desglosado en año, mes, día y trimestre.
- La actividad económica de la zona, según los Censos Económicos.

### Despliegue e Infraestructura

Todo corre en dos contenedores de Docker conectados por una red interna y manejados con Docker Compose: uno con PostgreSQL 17 y la base `datawarehouse`, y otro con Apache y PHP 8, que recibe las peticiones del frontend, consulta la base y regresa JSON. Se levanta con un solo comando (`docker-compose up -d`), que descarga las imágenes, crea la red, monta los volúmenes para no perder datos al reiniciar e inicializa el esquema, sin instalar PHP, Apache ni los drivers de PostgreSQL a mano.

### Interfaz Web y Visualización

El frontend usa PHP 8 sobre Apache, HTML5 y CSS3 con Bootstrap (para que se vea bien en computadora y celular) y JavaScript para pedir datos sin recargar. Los mapas son de Leaflet sobre OpenStreetMap. El usuario filtra por fecha, año y magnitud mínima y ve un mapa interactivo donde los sismos se colorean según su fuerza (verde los leves, naranja los moderados, rojo los más peligrosos) y las localidades de más de 50,000 habitantes van en azul. También hay mapas de calor que muestran qué tan lejos llega el impacto sobre zonas pobladas.

Un panel tiene cuatro gráficas: distribución de magnitudes, magnitud contra profundidad, sismos por mes y población afectada contra magnitud. Se probó con Jalisco en 2017, con 47 sismos y cerca de 5.5 millones de habitantes en zonas vulnerables. Un módulo de reportes combina fecha, magnitud, profundidad, localidad y datos demográficos o económicos para generar reportes exportables.

### Trabajo Futuro y Conclusiones

El sistema convierte un catálogo que antes solo servía para consultas técnicas en una plataforma accesible y gratuita que cruza más de un siglo de sismos con datos demográficos y económicos del INEGI. Como trabajo futuro plantean visualización 3D de los hipocentros, capas de infraestructura crítica (hospitales y escuelas) para medir la vulnerabilidad de una zona, y conexión con redes de alerta sísmica en tiempo real para que los mapas se actualicen solos después de un sismo fuerte.

---

## Articulo 2: "Territorial Information Retrieval from Heterogeneous Open Data through the Construction of a Data Warehouse for Water Management in Mexico City" [(Velázquez Arrieta et al., en prensa)](#ref-2)

### Problema Abordado

La Ciudad de México tiene problemas estructurales de agua: acuíferos sobreexplotados, muchas fugas en la red y una población que no deja de crecer. El SACMEX publica los datos de consumo, pero en archivos sueltos, sin esquema ni herramienta de consulta, y así es casi imposible usarlos para diagnosticar el territorio o tomar decisiones. La solución adapta la metodología del proyecto de sismos: un Data Warehouse en estrella más una capa de Grafo de Conocimiento RDF, pensada para ciudadanos, inspectores municipales e investigadores.

### Manejo de datos del sistema

Los datos vienen del CSV oficial de SACMEX (71,102 registros del primer semestre de 2019) y de observaciones climáticas diarias de Open-Meteo. El pipeline tiene cuatro fases, todas con scripts SQL propios y sin proceso externo:

1. Extracción del CSV.
2. Validación y limpieza: descarta los registros con colonia o alcaldía en `NA`, apenas 216 de 71,102.
3. Carga masiva a tablas temporales y llenado de las dimensiones.
4. Llenado de las tablas de hechos, cruzando las dimensiones con la información temporal.

### Modelado de la Información

El esquema en estrella tiene dos tablas de hechos, una de consumo (un registro por manzana urbana por bimestre, 70,886 en total) y una de clima, conectadas por la dimensión de tiempo. Hay además una dimensión de ubicación (par alcaldía-colonia) y una de nivel socioeconómico del predio. Los datos traen más de 22,000 coordenadas puntuales que se agrupan en solo 1,553 pares alcaldía-colonia, así que cualquier consulta a nivel de colonia ya es un resumen de manzanas individuales.

Sobre el mismo esquema se proyecta un Grafo de Conocimiento en RDF, útil para preguntas de vecindad territorial que el modelo relacional no resuelve bien. Como las colonias solo tienen un punto de coordenadas y no un polígono, en vez de la relación estándar de "colindancia" definen una propia, basada en qué tan cerca están sus centroides.

### Detección y preguntas que responde

Como no hay reportes reales de fugas, no entrenan un modelo de machine learning: calculan qué tan alejado está el consumo de una colonia respecto al promedio de su alcaldía, y con eso priorizan a cuáles mandar inspección. Rinde casi igual que algoritmos más complejos, con la ventaja de que un inspector entiende por qué se marcó una colonia. El sistema responde qué colonias consumen más de lo esperado, cómo se reparte el consumo entre uso doméstico y no doméstico (Cuauhtémoc y Miguel Hidalgo concentran el mayor consumo total de la ciudad) y cómo varía entre bimestres.

### Despliegue e Infraestructura

Todo se apoya en PostgreSQL, con dos despliegues: uno dinámico respaldado en la base de datos y una demostración estática, publicada en GitHub Pages, que exporta los datos a JSON y GeoJSON para que el navegador los lea con Leaflet y Plotly. Así el proyecto se puede revisar siempre, sin mantener un servidor corriendo.

### Trabajo Futuro y Conclusiones

Los autores reconocen tres límites: la fuente solo cubre medio año (2019), la detección de consumo atípico se probó con anomalías simuladas y no con fugas reales, y representar las colonias como punto y no como polígono limita las consultas espaciales. Como trabajo futuro proponen exponer el grafo RDF en un servicio público, usar los polígonos oficiales de las colonias, validar la detección con datos reales de campo y reutilizar el pipeline y el despliegue dual en otros dominios urbanos, como transporte o monitoreo ambiental.

---

## Articulo 3: "A Dimensional Data Warehouse for Geospatial Monitoring of Municipal Public Works, with an Evolution Path Toward a Lakehouse Architecture" [(González Casiano et al., en prensa)](#ref-3)

### Problema Abordado

Temascaltepec, en el Estado de México, tiene cerca de 65,000 habitantes en 55 comunidades muy dispersas. Su obra pública se gestionaba con hojas de cálculo y sistemas sueltos, sin poder seguir el ciclo de vida de una obra ni detectar a tiempo retrasos o desviaciones de presupuesto. Para no exponer datos reales sensibles, validaron el sistema con un volumen sintético a la escala del municipio: 1,247 obras, 127.4 millones de pesos de presupuesto, miles de eventos de auditoría, fotos de campo, propuestas y votos ciudadanos.

### Manejo de datos del sistema

En vez de una plataforma de Big Data cara de mantener, usan infraestructura sencilla: PostgreSQL (sobre Supabase) para lo transaccional y analítico, y Cloudflare R2 para fotos y PDFs de evidencia, sin pagar por sacarlos de ahí. La arquitectura tiene cuatro capas:

- Una aplicación web donde directores, supervisores y ciudadanos capturan la información.
- Una API en Flask con más de 50 rutas que valida y autoriza cada operación.
- El almacenamiento, dividido entre la base de datos y el repositorio de archivos.
- La capa de mapas con Leaflet.

A diferencia de los otros dos proyectos, aquí no hay un pipeline en Python aparte: triggers de SQL sincronizan el esquema operativo con el Data Warehouse en el momento en que se inserta o modifica un dato.

### Modelado de la Información

El esquema en estrella tiene dos tablas de hechos: una de eventos de auditoría (un registro por cada acción sobre una obra, dividida por año para no revisar toda la tabla en cada consulta) y una de fotos mensuales del avance de cada obra. Por diseño, los montos de esta última no se suman entre meses, porque son un acumulado y no transacciones nuevas.

Se conectan con diez dimensiones, que se manejan según qué tan seguido cambian:

| Tipo | Ejemplos | Manejo |
| :-- | :-- | :-- |
| Con historial | obra, región, contratista, personal, presupuesto | Guardan cada versión anterior |
| Solo estado actual | fuente de financiamiento, ciudadano, propuesta | Se sobrescriben; los datos de un ciudadano no se versionan para no acumular información personal de más |
| Catálogos fijos | tiempo | Nunca cambian |

Encima hay vistas armadas para las consultas más comunes: obras retrasadas, alertas de auditoría, historial de una obra, participación ciudadana y presupuesto ejecutado.

### Detección y preguntas que responde

Una obra se marca como sospechosa con tres reglas simples: su costo se aleja mucho del promedio, lleva más de 120 días de retraso, o el avance financiero es mucho mayor que el físico. Sirven para detectar contratistas improductivos u obras fantasma, pero les cuesta encontrar sobreprecios en obras pequeñas o pagos adelantados, porque comparan contra un promedio general y no contra el de ese tipo de obra. El sistema responde qué obras van retrasadas o con sobrecostos, cómo cambió el presupuesto o el contratista de una obra con el tiempo y qué tanto participa la ciudadanía con propuestas y votos.

### Despliegue e Interfaz

El visor en Leaflet colorea las obras según su estado (verde completada, ámbar en proceso, rojo retrasada). Al seleccionar una se abre una ficha que compara el avance físico contra el financiero y muestra las fotos guardadas en Cloudflare R2. El motor de base de datos responde en milisegundos, pero la API tiene un cuello de botella cuando manda el catálogo completo de obras sin paginar.

### Trabajo Futuro y Conclusiones

Los autores reconocen que probaron con datos sintéticos y que el control de acceso del personal municipal es simple, sin expiración de sesión, algo que hay que reforzar antes de producción. Como trabajo futuro plantean migrar a una arquitectura tipo Lakehouse para escalar a varios municipios, validar el avance físico con visión por computadora sobre las fotos, predecir retrasos con series de tiempo, adoptar el estándar de transparencia OC4IDS y ajustar el criterio de sobreprecio para comparar por tipo de obra.

---

## Referencias

<a id="ref-3"></a>
González Casiano, U., Maldonado Mejía, M. T., y Hurtado Avilés, G. (en prensa). A dimensional data warehouse for geospatial monitoring of municipal public works, with an evolution path toward a lakehouse architecture. En *Advances in Computer Science Applications and Research*. Springer.

<a id="ref-2"></a>
Velázquez Arrieta, E. U., Pulido Morales, O. F., García López, E., Hernández Martínez, C. A., y Hurtado Avilés, G. (en prensa). Territorial information retrieval from heterogeneous open data through the construction of a data warehouse for water management in Mexico City. En *Advances in Computer Science Applications and Research*. Springer.

<a id="ref-1"></a>
Villa Vargas, J. M., Hurtado Avilés, G., y Climent Hernández, J. A. (2026). Cuando México tiembla: la historia contada por los datos. *AZCATL Revista de Divulgación de la Ciencia, la Ingeniería y la Innovación*, *4*(6), 28–33. https://doi.org/10.24275/AZC2026E1004
