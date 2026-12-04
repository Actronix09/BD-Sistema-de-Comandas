# Introducción

---

Este documento reúne la documentación inicial de una base de datos para un sistema de comandas. Viene del documento de la Práctica 1, escrito en LaTeX ([`docs/LaTeX/`](<../LaTeX>)). Aquí van la investigación previa, las bases del proyecto final de Bases de Datos y el producto que esperamos de esta práctica.

---

## Planteamiento del problema

Los salones de eventos con servicio de banquetes suelen llevar las comandas (los pedidos de alimentos y bebidas de cada mesa o invitado durante un evento) a mano: en papel, en hojas de cálculo o en aplicaciones genéricas que no se hicieron para este giro. Eso trae problemas concretos:

- La información de los pedidos se duplica o se pierde entre meseros, cocina y caja.
- No hay un historial confiable de qué se sirvió en cada evento, a quién y a qué costo.
- Las existencias de insumos se llevan de forma aproximada, así que hay faltantes o compras de más.
- La cuenta final es lenta y propensa a errores, porque hay que juntar a mano varias comandas de papel.

Este proyecto continúa uno de un semestre anterior, donde propusimos un primer sistema de comandas de uso general. Esa versión estaba hecha enteramente en C y guardaba la información solo en archivos ASCII, por lo que quedó con relaciones mal definidas, poca normalización y sin reglas de integridad. Así era difícil mantenerla y hacerla crecer. Por eso el problema de esta práctica no es solo digitalizar la toma de comandas: es rediseñar con un modelo entidad-relación la base de datos que la sostiene, para que represente bien eventos, clientes, mesas, menús, platillos, insumos, meseros y pagos, con consistencia, integridad y escalabilidad. Con eso queremos llegar a un sistema profesional y funcional para el proyecto final.

## Justificación

El sistema de comandas es el núcleo operativo de un salón de eventos: de él dependen la asignación de mesas, los pedidos por evento, la disponibilidad de insumos y, al final, la cuenta del cliente. Un modelo de datos mal estructurado no solo produce inconsistencias; también impide que el sistema crezca o se adapte a cosas como menús personalizados, distintos tipos de evento o reportes administrativos.

En lo académico, la práctica nos permite aplicar lo visto hasta ahora en la materia (definición e implementación de una base de datos, modelos entidad-relación, Docker y PostgreSQL) a un caso que ya conocemos. Eso facilita ver los errores de diseño que cometimos y corregirlos con un modelo entidad-relación formal, con entidades, atributos, relaciones y cardinalidades bien definidas.

En lo práctico, una base bien diseñada reduce el tiempo de atención porque hay menos errores al tomar comandas, permite saber con precisión el costo y las existencias de insumos por evento, y facilita reportes confiables para decidir. Además deja una base sólida para las siguientes etapas del proyecto.

## Objetivo general

Diseñar el modelo entidad-relación de una base de datos para un sistema de comandas de un salón de eventos, que permita gestionar de manera íntegra y consistente la información de clientes, eventos, mesas, menús, platillos, insumos, meseros y pagos, con el fin de sustentar una versión mejorada del sistema desarrollado previamente.

## Objetivos específicos

1.  Investigar y comparar la definición formal de dato, información y base de datos, así como las características fundamentales de un sistema gestor de bases de datos.

2.  Identificar y documentar, mediante una entrevista con el cliente, los requerimientos de información y las funciones que debe cumplir el sistema de comandas del salón de eventos.

3.  Analizar las deficiencias de diseño presentes en la base de datos del proyecto realizado en el semestre anterior, con el fin de evitarlas en la nueva propuesta.

4.  Construir el diagrama entidad-relación del sistema de comandas, incluyendo entidades, atributos, relaciones y cardinalidades.

5.  Justificar las decisiones de diseño del modelo propuesto, explicando cómo cada entidad y relación contribuye a resolver la problemática planteada.

## Estado del arte

*Tabla 1. Comparación de trabajos relacionados con el proyecto*

| **Referencia** | **Problema y metodología** | **Resultados principales** | **Relación con la Unidad Temática I** | **Relación con el proyecto** |
|:---|:---|:---|:---|:---|
| Aguilar Vera et al. (2023) | Los autores realizan una revisión sistemática de la literatura sobre el modelado y la gestión de bases de datos NoSQL. Analizan los procesos de modelado, los diferentes tipos de datos y las herramientas disponibles para su administración. | Se identifican cuatro modelos principales de bases de datos NoSQL: clave-valor, documentos, columnas y grafos. El modelo orientado a documentos destaca por su flexibilidad y uso frecuente. | El artículo se relaciona con la unidad temática 1.4, “Modelos de datos”, al ampliar la clasificación vista en clase. | Para el sistema de comandas, permite contrastar el uso de NoSQL con el modelo relacional requerido para manejar cuentas, pagos y comandas. |
| Taipalus (2024) | Presenta una revisión de 117 estudios que comparan el desempeño de 44 sistemas gestores de bases de datos. También analiza el rigor metodológico y la posibilidad de reproducir los resultados de dichas comparaciones. | El estudio señala que existen pocas comparaciones de alto rigor y reproducibilidad entre SGBD. En los estudios analizados, los sistemas NoSQL presentan, en general, un mejor desempeño que los sistemas NewSQL en operaciones de lectura y escritura. | El artículo se relaciona con la unidad temática 1.2, “Sistema gestor de base de datos”, especialmente con su clasificación. | En el proyecto, sirve como referencia para analizar la elección de PostgreSQL considerando no solo el desempeño, sino también las necesidades de transacciones e integridad de los datos. |
| Machuca y Braul (2022) | Los autores realizan una revisión de 14 artículos publicados entre 2016 y 2021 para identificar las metodologías más utilizadas en la seguridad de bases de datos. Las fuentes consultadas incluyen IEEE, arXiv, Hindawi y Dialnet, tras la revisión se seleccionaron 14 artículos para ser analizados. | El control de acceso es la estrategia de seguridad más utilizada en los trabajos revisados, seguido por técnicas de cifrado y mecanismos de protección para bases de datos en la nube. | Se relaciona con la unidad temática 1.1.1 “Características de una base de datos”, en concreto Seguridad e Integridad. | Se relaciona con las características de seguridad e integridad de las bases de datos. Para el sistema de comandas, respalda la implementación de diferentes roles y permisos para usuarios como meseros, personal de cocina, bar y cajeros o administradores. |

### Análisis del estado del arte

Lo primero que notamos es que ninguno de los tres trabajos propone un sistema nuevo: son revisiones sistemáticas de literatura, y su aporte es reunir y ordenar lo que otros ya publicaron. Tratan temas distintos, pero parten de la misma preocupación: las aplicaciones actuales manejan datos más variados, exigen mejor desempeño y deben proteger la información de accesos no autorizados. Son los mismos problemas que dan sentido a la Unidad Temática I.

Cada artículo mira un ángulo distinto. Aguilar Vera et al. (2023) se ocupan del modelado y la clasificación de las bases NoSQL (apartado 1.4, “Modelos de datos”). Taipalus (2024) compara el desempeño de distintos sistemas gestores (apartado 1.2, “Sistema gestor de base de datos”). Machuca y Braul (2022) revisan las estrategias de seguridad más usadas, como el control de acceso, el cifrado y la protección en la nube (apartado 1.1.1). Juntos muestran que diseñar una base de datos es más que elegir un modelo o un gestor: también hay que pensar en cómo responde el sistema a la carga y en quién puede consultar o modificar cada dato.

También coinciden en que ninguna de las tres áreas tiene criterios del todo estandarizados. En NoSQL conviven varios modelos y formas de modelar; Taipalus (2024) encuentra pocos estudios rigurosos y reproducibles, con metodologías muy distintas entre sí; y en seguridad no hay un enfoque único para todos los escenarios. De ahí concluimos que no existe una tecnología de base de datos superior en términos absolutos y que la elección debe partir de las necesidades de cada sistema.

Eso orienta nuestras decisiones. Taipalus (2024) reporta diferencias de desempeño importantes entre familias de gestores, con los sistemas NoSQL por encima de los NewSQL en lectura y escritura. Pero en un sistema de comandas la velocidad no es lo que más pesa: una comanda duplicada, un pago mal registrado o una cuenta que no cuadra al cierre de un evento afectan directamente la operación del salón y la confianza del cliente. Por eso priorizamos la integridad y la consistencia, y PostgreSQL, un gestor relacional con transacciones y restricciones de integridad, es la opción más adecuada. De igual forma, lo reportado por Machuca y Braul (2022) respalda definir roles y permisos diferenciados, para que meseros, personal de cocina y bar, cajeros y administradores vean solo lo que les corresponde.

## Productos esperados

De esta práctica esperamos obtener:

- Descripción del caso de estudio, con la entrevista con el cliente y la lista de requerimientos del sistema de comandas.
- Diagrama entidad-relación del sistema de comandas del salón de eventos, con entidades, atributos, relaciones y cardinalidades.
- Las bases de la implementación de la base de datos para el proyecto final.

## Referencias

- Aguilar Vera, R., Naal Jácome, A., Díaz Mendoza, J., & Gómez Gómez, O. (2023). NoSQL database modeling and management: A systematic literature review. *Revista Facultad de Ingeniería*, *32*(65). <https://doi.org/10.19053/01211129.v32.n65.2023.16519>
- Machuca, L., & Braul, R. (2022). Metodologías más usadas en la seguridad de bases de datos: Una revisión de la literatura científica, 2016–2021. *Campus*, *27*(33), 121–130. <https://doi.org/10.24265/campus.2022.v27n33.08>
- Taipalus, T. (2024). Database management system performance comparisons: A systematic literature review. *Journal of Systems and Software*, *208*. <https://doi.org/10.1016/j.jss.2023.111872>
