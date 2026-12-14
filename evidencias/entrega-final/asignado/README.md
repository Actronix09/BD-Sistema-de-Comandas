# Evidencias de la entrega final · Proyecto asignado

En el primer parcial nos asignaron **Sismos**: el *Seismic Data Visualization System for Mexico* y su artículo. Desde el segundo parcial lo ampliamos en **fuentes alternas**, un repositorio que hicimos los dos a partir de los tres almacenes del semestre (sismos, agua de la CDMX y obra pública). A cada uno le conservamos el modelo original de su artículo y le agregamos un hecho nuevo cargado desde una fuente oficial.

| | Dónde |
| :-- | :-- |
| **Repositorio** | [Actronix09/fuentes-alternas](https://github.com/Actronix09/fuentes-alternas), versión entregada [`55ba6ae`](https://github.com/Actronix09/fuentes-alternas/commit/55ba6ae) |
| **Versión publicada** | <https://actronix09.github.io/fuentes-alternas/> |
| **Cómo se reproduce** | `./iniciar.sh` levanta los tres almacenes en Docker (puertos 8091 a 8094) y `python verificar.py` corre las 42 pruebas |
| **Fork del primer parcial** | [Samuel-Hdzx07/Proyecto-Asig-Sismos](https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos) |

- [Primer parcial · repositorio y lectura](#primer-parcial--repositorio-y-lectura)
- [Segundo parcial · artículo actualizado, álgebra y propuestas](#segundo-parcial--artículo-actualizado-álgebra-y-propuestas)
- [Tercer parcial · mejoras implementadas](#tercer-parcial--mejoras-implementadas)

---

## Primer parcial · repositorio y lectura

**Artículo.** Villa Vargas, J. M., Hurtado Avilés, G. y Climent Hernández, J. A. (2026). *Cuando México tiembla: la historia contada por los datos*. AZCATL, 4(6), 28–33. [doi:10.24275/AZC2026E1004](https://doi.org/10.24275/AZC2026E1004).

**Versión revisada.** [gabrielhuav/Seismic-Data-Visualization-System @ `8569667`](https://github.com/gabrielhuav/Seismic-Data-Visualization-System/tree/8569667cf4f46fab640dba3f82a7b324ca7efaf7), del 8 de mayo de 2026.

**Qué problema aborda y con qué datos.** El catálogo del Servicio Sismológico Nacional tiene más de 300,000 sismos desde 1900, pero está en CSV y no es fácil de consultar para el público. El sistema lo carga en un data warehouse de PostgreSQL con cuatro dimensiones (sismos, tiempo, zonas y economía) y un hecho de impacto, lo cruza con el Censo 2020 y los Censos Económicos del INEGI y lo muestra en mapas desde una página en PHP. La lectura completa está en [`InvestigaciónDeArticulos.md`](<../../../docs/practica2/InvestigaciónDeArticulos.md>).

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial1/01-articulo-original.png"><img src="parcial1/01-articulo-original.png" alt="Artículo original"></a>
      <p><b>1 · El artículo original</b><br>
      <sub>Título, autores, revista y DOI. Los correos y los ORCID de los autores van difuminados.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial1/02-repositorio-original.png"><img src="parcial1/02-repositorio-original.png" alt="Repositorio original"></a>
      <p><b>2 · El repositorio original y su revisión</b><br>
      <sub>Abierto en GitHub en el commit <code>8569667</code>, el que revisamos: carpetas <code>sql/</code>, <code>src/</code> y el <code>docker-compose.yml</code>.</sub></p>
      <a href="parcial1/03-proyecto-descargado.png"><img src="parcial1/03-proyecto-descargado.png" alt="Proyecto descargado"></a>
      <p><b>3 · El proyecto descargado</b><br>
      <sub>El clon de Samuel levantado con <code>docker compose up -d</code> el 18 de octubre: la base y la página corriendo.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial1/04-datos-y-esquema.png"><img src="parcial1/04-datos-y-esquema.png" alt="Tablas del data warehouse"></a>
      <p><b>4 · Los datos que confirman la correspondencia con el artículo</b><br>
      <sub>Las cinco tablas del data warehouse con sus renglones (319,592 sismos y 196,576 hechos de impacto) y los cinco sismos más fuertes del catálogo: los mismos datos del SSN que describe el artículo.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial1/05-eer-sismos.png"><img src="parcial1/05-eer-sismos.png" alt="Modelo entidad-relación extendido de Sismos"></a>
      <p><b>5 · Modelo entidad-relación extendido de Sismos</b><br>
      <sub>En notación de Chen, el que hicimos en el primer parcial a partir del almacén del artículo (<a href="https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos/blob/3618348/eer.png"><code>eer.png</code></a> del fork). <code>SISMO</code> se localiza en una <code>ENTIDAD_FEDERATIVA</code>, la relación <code>IMPACTA</code> guarda la población afectada y el riesgo, y los dos censos son entidades débiles identificadas por la entidad y el año.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial1/06-correspondencia-eer-tablas.png"><img src="parcial1/06-correspondencia-eer-tablas.png" alt="Correspondencia del EER con las tablas"></a>
      <p><b>6 · Del modelo a las tablas</b><br>
      <sub>Sismos no tiene un diagrama relacional aparte. Esta tabla, de <a href="https://github.com/Samuel-Hdzx07/Proyecto-Asig-Sismos/blob/3618348/correspondencia-con-el-esquema.pdf"><code>correspondencia-con-el-esquema.pdf</code></a>, dice en qué tabla del esquema en estrella quedó cada elemento del EER y qué información se pierde en el camino, como el año de los censos o la clave territorial común.</sub></p>
    </td>
  </tr>
</table>

---

## Segundo parcial · artículo actualizado, álgebra y propuestas

### Manuscritos actualizados

Revisamos los tres manuscritos que publicó el profesor. El código de fuentes alternas se queda en su versión: los manuscritos los usamos para la lectura.

| Almacén | Manuscrito y versión | Qué cambió respecto a la lectura original |
| :-- | :-- | :-- |
| **Sismos** | *A browser-based seismic data observatory for detecting and comparing earthquake sequences across North American catalogues*, de Villa Vargas y Hurtado Avilés. Revisión R3 en [gabrielhuav/Seismic_Data_Geosciences @ `1bfc0e6`](https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/1bfc0e6/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf). Remite a ese mismo repositorio para reproducir los resultados | Deja el data warehouse en PostgreSQL y PHP y pasa a un observatorio que corre en el navegador con sql.js. Ya no usa el INEGI. Ahora compara familias de sismos (réplicas) entre el SSN y USGS ComCat, con México, Alaska y Canadá, y un índice KD-tree baja la mediana de 524 s a 5.9 s. Climent Hernández ya no aparece como autor |
| **Agua** | *Territorial Information Retrieval from Heterogeneous Open Data: Extending a Water Data Warehouse from Mexico City to its Metropolitan Area*, de Hurtado Avilés, Velázquez Arrieta y otros cuatro autores. Versión v3 con grafo en [gabrielhuav/Data_Warehouse_IJCOPI @ `535b3e3`](https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/535b3e3/paper/ijcopi/dw_agua_IJCOPI_v3_grafo.docx). Su código es la versión [`v1.5-icokg2026`](https://github.com/gabrielhuav/Data_Warehouse_static/releases/tag/v1.5-icokg2026) | Amplía el almacén a la zona metropolitana: 63 municipios, 45 tablas y 2.79 millones de filas. Agrega un grafo RDF de 91,230 triples, la evaluación de anomalías y el consumo por habitante. Los hechos originales de consumo y clima no cambian |
| **Obra pública** | *From Synthetic Seeds to Federal Records: An Extended Dimensional Data Warehouse for Municipal Public Works with a Measured Lakehouse Layer*, de Hurtado Avilés, González Casiano, Maldonado Mejía y Zagal Flores. Versión extendida en [gabrielhuav/PublicMunicipalWorks_IJCOPI @ `3f8789d`](https://github.com/gabrielhuav/PublicMunicipalWorks_IJCOPI/blob/3f8789d/paper/ijcopi/Paper37_IJCOPI_v1_extendida.docx). El código del congreso sigue en `v1.7.3-icokg2026` | Pasa de datos sintéticos a nueve archivos oficiales de SHCP, INEGI y CONEVAL de los 32 estados, con una capa lakehouse. Agrega tres tablas sin tocar las 34 originales y corrige tres cifras de la versión del congreso |

En dos casos los manuscritos llegaron a las mismas fuentes oficiales que nosotros integramos en fuentes alternas: el de agua cita los mismos 555,752 reportes de SACMEX y el de obras usa el mismo archivo de SHCP 2025. Ninguno usa nuestro código ni nuestros resultados: el modelo, las tablas y los análisis son distintos.

### Álgebra relacional y normalización

Las tres consultas son de Samuel, sobre el almacén de Sismos ampliado con el cruce de USGS. Se comprobaron en RelaX con muestras de filas reales y en SQL sobre toda la base. Todo está en [`consultas-individuales.md`](https://github.com/Actronix09/fuentes-alternas/blob/main/sismos-usgs/practicas-6-8/consultas-individuales.md).

| | Pregunta | Operador principal | Resultado en SQL |
| :-: | :-- | :-- | :-- |
| I1 | ¿Cómo varía por década y rango de magnitud la diferencia de profundidad entre los pares USGS/SSN? | Agrupación (γ) sobre una selección (σ) | 27 filas |
| I2 | ¿Qué redes y tipos de magnitud del USGS se alejan más del SSN? | Agrupación (γ) con proyección (π) | 11 filas |
| I3 | ¿Qué sismos del USGS de magnitud 6 o más tienen contraparte en el SSN y qué dice el cruce? | Reunión externa izquierda (⟕) con selección y proyección | 464 filas |

**Normalización.** El análisis está en [`normalizacion.md`](https://github.com/Actronix09/fuentes-alternas/blob/main/sismos-usgs/practicas-6-8/normalizacion.md). Las dimensiones cumplen 1FN y 2FN, pero no todas 3FN: en `dim_tiempo`, `fecha → anio, mes, dia, trimestre`, y en `dim_sismos`, `estado → nombre_estado`. Esa desnormalización es deliberada, porque el esquema en estrella guarda las etiquetas y las jerarquías del calendario en la dimensión para consultar con menos reuniones.

### Propuestas de mejora

| Mejora | Limitación | Cambio planteado | Prueba con la que se comprueba |
| :-- | :-- | :-- | :-- |
| **Sismos: cruce con USGS** | El almacén del artículo no se contrasta con ningún otro catálogo, y guarda la fecha local del SSN junto a la hora UTC: 74,927 sismos (23.7 %) quedan un día antes | Cruzar cada sismo con USGS ComCat en un hecho nuevo, `fact_cruce_usgs`, con dos variantes (la fecha del DW y la corregida a UTC), sin tocar las tablas originales | Que el original se conserve, que el cruce no se duplique, que Tehuantepec M8.2 aparezca con la fecha corregida y que la confirmación suba con la corrección |
| **Agua: reportes de SACMEX** | El artículo prioriza inspecciones con un puntaje de atipicidad, pero no tenía reportes reales para evaluarlo | Integrar los 555,752 reportes ciudadanos de SACMEX como un hecho nuevo, `fact_reporte_agua`, que comparte las dimensiones de tiempo y colonia, con un grafo RDF consultable con SPARQL | Que se conserven los 70,886 consumos y los 181 días de clima, y que entren los 555,752 reportes completos |
| **Obras: datos reales de SHCP** | El almacén original solo se probó con datos sintéticos | Cargar las obras de Temascaltepec del informe definitivo 2025 de SHCP, enlazadas a las dimensiones originales, con sus expedientes | Que folios y montos coincidan con el CSV oficial sin duplicar, y que una búsqueda sin resultados no devuelva datos de ejemplo |

<table>
  <tr>
    <td width="33%" valign="top">
      <a href="parcial2/01-manuscrito-sismos-r3.png"><img src="parcial2/01-manuscrito-sismos-r3.png" alt="Manuscrito R3 de Sismos"></a>
      <p><b>1 · Manuscrito R3 de Sismos</b><br>
      <sub>Portada con título y autores, tomada del commit <code>1bfc0e6</code>.</sub></p>
    </td>
    <td width="33%" valign="top">
      <a href="parcial2/02-manuscrito-agua-v3.png"><img src="parcial2/02-manuscrito-agua-v3.png" alt="Manuscrito v3 de agua"></a>
      <p><b>2 · Manuscrito v3 con grafo de agua</b><br>
      <sub>Del commit <code>535b3e3</code>. Correos difuminados.</sub></p>
    </td>
    <td width="33%" valign="top">
      <a href="parcial2/03-manuscrito-obras-extendido.png"><img src="parcial2/03-manuscrito-obras-extendido.png" alt="Manuscrito extendido de obras"></a>
      <p><b>3 · Manuscrito extendido de obras</b><br>
      <sub>Del commit <code>3f8789d</code>. Correos difuminados.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="3" valign="top">
      <table>
        <tr>
          <td width="50%" valign="top">
            <a href="parcial2/04-clon-adrian.png"><img src="parcial2/04-clon-adrian.png" alt="Clon de Adrian"></a>
            <p><b>4 · Clon de Damas Garnica Adrian</b><br>
            <sub>En su computadora: <code>git clone</code> limpio desde GitHub, la revisión <code>55ba6ae</code> y los tres almacenes.</sub></p>
          </td>
          <td width="50%" valign="top">
            <a href="parcial2/05-clon-samuel.png"><img src="parcial2/05-clon-samuel.png" alt="Clon de Samuel"></a>
            <p><b>5 · Clon de Hernandez Barrios Samuel Rodrigo</b><br>
            <sub>En su computadora con Windows: el repositorio abierto en VS Code, en la revisión <code>55ba6ae</code>, con los tres almacenes (13-Diciembre-2026).</sub></p>
          </td>
        </tr>
      </table>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <a href="parcial2/06-relax-i1.png"><img src="parcial2/06-relax-i1.png" alt="RelaX I1"></a>
      <p><b>6 · I1 en RelaX</b><br>
      <sub>Árbol con selección y agrupación, y su resultado sobre 20 pares reales.</sub></p>
    </td>
    <td width="33%" valign="top">
      <a href="parcial2/07-relax-i2.png"><img src="parcial2/07-relax-i2.png" alt="RelaX I2"></a>
      <p><b>7 · I2 en RelaX</b><br>
      <sub>Selección, proyección y agrupación por red y tipo de magnitud.</sub></p>
    </td>
    <td width="33%" valign="top">
      <a href="parcial2/08-relax-i3.png"><img src="parcial2/08-relax-i3.png" alt="RelaX I3"></a>
      <p><b>8 · I3 en RelaX</b><br>
      <sub>La reunión externa entre los sismos del USGS y el cruce, con su resultado.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="3" valign="top">
      <a href="parcial2/09-normalizacion.png"><img src="parcial2/09-normalizacion.png" alt="Análisis de normalización"></a>
      <p><b>9 · El análisis de normalización</b><br>
      <sub>Las dependencias funcionales de cada dimensión del almacén de Sismos, publicadas en el repositorio.</sub></p>
    </td>
  </tr>
</table>

### Diagrama del sistema y restricciones

El diagrama junta los cuatro diagramas de flujo que ya trae fuentes alternas en sus README (el general y uno por almacén), sin cambiarles nada, solo dibujados con el mismo estilo que la arquitectura del proyecto propio. Sus fuentes Mermaid están en [`parcial2/10-diagrama-sistema/`](<parcial2/10-diagrama-sistema/>). Las restricciones se consultaron en `pg_constraint` el 14-Diciembre-2026, con los tres almacenes levantados desde un clon limpio de [`55ba6ae`](https://github.com/Actronix09/fuentes-alternas/commit/55ba6ae).

<table>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial2/10-diagrama-sistema.png"><img src="parcial2/10-diagrama-sistema.png" alt="Diagrama del sistema de fuentes alternas"></a>
      <p><b>10 · Diagrama del sistema</b><br>
      <sub>Los tres almacenes siguen el mismo patrón: la fuente oficial pasa por un ETL en Python a <code>staging</code>, de ahí a un hecho nuevo que se une con el almacén original del artículo, y ese hecho lo leen la API con su tablero y la interfaz original. Abajo, el recorrido de sismos (SSN ↔ USGS ComCat), agua (reportes de SACMEX) y obra pública (registros de la SHCP).</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial2/11-restricciones-sismos.png"><img src="parcial2/11-restricciones-sismos.png" alt="Restricciones del almacén de Sismos"></a>
      <p><b>11 · Restricciones del almacén de Sismos</b> · <a href="parcial2/11-restricciones-sismos.txt">texto</a><br>
      <sub>Las tablas del almacén original (<code>public</code>) y las del cruce (<code>dw</code>) con sus claves primarias, foráneas, <code>UNIQUE</code> y <code>CHECK</code>. El hecho original <code>fact_impacto_sismos_imputed</code> tiene sus cuatro claves foráneas pero ninguna clave primaria; el hecho nuevo <code>fact_cruce_usgs</code> sí la tiene, apunta a <code>dim_sismos</code> y <code>dim_tiempo</code> del artículo y sus <code>CHECK</code> obligan a que un sismo confirmado tenga su evento de USGS.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial2/12-restricciones-agua-obras.png"><img src="parcial2/12-restricciones-agua-obras.png" alt="Restricciones de agua y obras"></a>
      <p><b>12 · Restricciones de agua y obra pública</b> · <a href="parcial2/12-restricciones-agua-obras.txt">texto</a><br>
      <sub>En agua, el hecho nuevo de reportes no repite un folio de SACMEX (<code>UNIQUE (recurso, folio)</code>) y comparte el tiempo y la colonia con el almacén original. En obras, los <code>CHECK</code> de origen exigen folio y URL de la fuente a las obras importadas de la SHCP, y los expedientes apuntan a <code>warehouse.fact_srft</code>.</sub></p>
    </td>
  </tr>
</table>

---

## Tercer parcial · mejoras implementadas

Las tres mejoras están en `main` de fuentes alternas. Se ejecutan con `./iniciar.sh`, que corre el ETL de cada almacén, y se comprueban con `python verificar.py`. Las capturas se tomaron en Zen el 13-Diciembre-2026, con el sistema levantado desde un clon limpio.

| Mejora | Dónde está el cambio | Commit | Antes | Después |
| :-- | :-- | :-- | :-- | :-- |
| **Sismos: cruce con USGS y fechas corregidas** | `sismos-usgs/app/etl.py`, `sismos-usgs/db/01_esquema.sql` y `03_vistas.sql` | [`be9f43e`](https://github.com/Actronix09/fuentes-alternas/commit/be9f43e) | Con la fecha del DW, ComCat confirma el 64.2 % de los sismos M ≥ 4.5 | Con la fecha corregida, el 83.5 %. La prueba de `verificar.py`, que consulta la API de diagnóstico con M ≥ 4.5, da 61.3 % y 81.7 % |
| **Agua: reportes de SACMEX** | `agua-reportes-sacmex/app/etl.py`, `app/sql/20_hechos.sql` y `app/grafo.py` | [`69d898d`](https://github.com/Actronix09/fuentes-alternas/commit/69d898d) y [`8e740b1`](https://github.com/Actronix09/fuentes-alternas/commit/8e740b1) | Solo consumo y clima: 70,886 consumos y 181 días | Los mismos consumos más 555,752 reportes, y el puntaje del artículo evaluado contra ellos (AUC 0.526) |
| **Obras: datos reales de SHCP** | `obra-publica-srft/app/etl.py`, `db/04_srft.sql` y `db/05_expedientes.sql` | [`69d898d`](https://github.com/Actronix09/fuentes-alternas/commit/69d898d) | Datos de ejemplo | 59 obras reales, $58,834,555 aprobados y $58,803,711 pagados, con sus expedientes |

<table>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial3/01-sismos-fechas-antes-despues.png"><img src="parcial3/01-sismos-fechas-antes-despues.png" alt="Fechas antes y después"></a>
      <p><b>1 · Sismos: antes y después de corregir la fecha</b><br>
      <sub>Con M ≥ 4.5 y todas las soluciones, la confirmación con ComCat pasa de 64.2 % con la fecha del DW a 83.5 % con la corregida. La gráfica por hora muestra que el error está en los sismos nocturnos.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial3/02-sismos-cruce-usgs.png"><img src="parcial3/02-sismos-cruce-usgs.png" alt="Cruce con USGS"></a>
      <p><b>2 · Sismos: el cruce con USGS</b><br>
      <sub>Sismos en ambas fuentes, solo en una u otra, distancia mediana y diferencia de magnitud, consultados en el hecho nuevo.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial3/08-verificacion.png"><img src="parcial3/08-verificacion.png" alt="Verificación"></a>
      <p><b>8 · Las 42 pruebas de <code>verificar.py</code></b> · <a href="parcial3/08-verificacion.txt">texto</a><br>
      <sub>Contra los tres almacenes levantados desde el clon limpio: todas aprobadas.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial3/03-agua-antes.png"><img src="parcial3/03-agua-antes.png" alt="Agua antes"></a>
      <p><b>3 · Agua antes</b><br>
      <sub>La interfaz original del artículo, ahora conectada a PostgreSQL: solo consumo y clima.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial3/04-agua-despues.png"><img src="parcial3/04-agua-despues.png" alt="Agua después"></a>
      <p><b>4 · Agua después</b><br>
      <sub>Los 555,752 reportes integrados y el puntaje de atipicidad evaluado contra los 39,685 reportes de falta de agua del primer semestre de 2019.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial3/05-obras-antes.png"><img src="parcial3/05-obras-antes.png" alt="Obras antes"></a>
      <p><b>5 · Obras antes</b><br>
      <sub>La interfaz original del sistema de obras públicas de Temascaltepec, que se probó con datos de ejemplo.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial3/06-obras-despues.png"><img src="parcial3/06-obras-despues.png" alt="Obras después"></a>
      <p><b>6 · Obras después</b><br>
      <sub>Las 59 obras reales del informe definitivo 2025 de SHCP, con su presupuesto aprobado y pagado.</sub></p>
      <a href="parcial3/07-obras-expedientes.png"><img src="parcial3/07-obras-expedientes.png" alt="Expedientes"></a>
      <p><b>7 · Obras: los expedientes</b><br>
      <sub>Cada folio oficial con su obra, estatus y contratos.</sub></p>
    </td>
  </tr>
</table>

### Las tablas del sistema

Cada almacén con sus tablas por esquema, sus columnas y sus renglones contados con `count(*)`. Se tomaron el 14-Diciembre-2026, con los tres almacenes levantados desde un clon limpio de `55ba6ae` y su ETL completo.

<table>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial3/09-tablas-sismos.png"><img src="parcial3/09-tablas-sismos.png" alt="Tablas del almacén de Sismos"></a>
      <p><b>9 · Sismos</b> · <a href="parcial3/09-tablas-sismos.txt">texto</a><br>
      <sub>16 tablas. En <code>public</code> siguen las cinco del artículo con sus 319,592 sismos y 196,576 hechos de impacto, junto al hecho nuevo <code>fact_cruce_usgs</code> (97,431 renglones). En <code>dw</code> está el cruce con los 340,547 sismos de las dos fuentes, y en <code>staging</code> y <code>etl</code> lo que se descargó y la bitácora.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial3/10-tablas-agua.png"><img src="parcial3/10-tablas-agua.png" alt="Tablas del almacén de agua"></a>
      <p><b>10 · Agua</b> · <a href="parcial3/10-tablas-agua.txt">texto</a><br>
      <sub>20 tablas. Los 70,886 consumos y los 181 días de clima originales, más los 555,752 reportes de SACMEX en <code>dw</code> y en el almacén original.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial3/11-tablas-obras.png"><img src="parcial3/11-tablas-obras.png" alt="Tablas del almacén de obras"></a>
      <p><b>11 · Obra pública</b> · <a href="parcial3/11-tablas-obras.txt">texto</a><br>
      <sub>39 tablas (las particiones por año de la auditoría se cuentan dentro de su tabla). Las 59 obras de la SHCP en las tablas originales y en <code>warehouse.fact_srft</code>; las tablas que solo llena la operación del municipio, como informes o personal, siguen vacías.</sub></p>
    </td>
  </tr>
</table>
