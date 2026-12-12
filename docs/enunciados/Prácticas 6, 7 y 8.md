                Instituto Politécnico Nacional
               Escuela Superior de Cómputo
                                    Programa académico / Plan de estudios

                                Ingeniería en Sistemas Computacionales / 2020



                                             Unidad de aprendizaje

                                                Bases de Datos

Prácticas 6, 7 y 8: "Normalización de bases de datos", "Álgebra
relacional con los operadores de selección, proyección y de la teoría de
conjuntos", "Álgebra relacional con los operadores de reunión, funciones
agregadas, agrupación y división", "Operaciones del álgebra relacional",
"Dependencias funcionales" y "Normalización"

Objetivo: Que su equipo normalice el esquema de su proyecto propio a
partir de sus dependencias funcionales, que resuelva consultas con todos
los operadores del álgebra relacional sobre sus datos reales, y que
entregue ambas cosas en un contenedor que cualquiera pueda levantar con
un solo comando.

La relación de las prácticas conforme a los programas sintéticos de las
dos carreras es la siguiente. Ambas carreras realizan todo el
contenido: 1. Práctica 6. ISC: "Normalización de bases de datos". IIA:
"Operaciones del álgebra relacional". 2. Práctica 7. ISC: "Álgebra
relacional con los operadores de selección, proyección y de la teoría de
conjuntos". IIA: "Dependencias funcionales". 3. Práctica 8. ISC:
"Álgebra relacional con los operadores de reunión, funciones agregadas,
agrupación y división". IIA: "Normalización".

Los seis títulos cubren dos temas, y en conjunto las dos carreras ven
exactamente lo mismo. Por eso el documento se organiza por tema y no por
número: la primera parte trata dependencias funcionales y normalización,
la segunda trata el álgebra relacional, y la tercera es el contenedor
que reúne todo.

Por qué un contenedor. Normalizar y escribir álgebra son temas difíciles
por sí solos; lo que convierte el trabajo en algo verificable es que
funcione. Se calificará clonando el repositorio en una máquina limpia y
ejecutando un solo comando. Si el contenedor no levanta, la Parte 3 no
cuenta, por bueno que sea el resto.

                                     Continuidad del entorno de trabajo

    1.   Cree la rama practica6-8 a partir de la rama principal del repositorio del equipo y cierre con un Pull
         Request revisado por otro integrante y fusionado.
    2.   Parta de las dos bases ya pobladas de las Prácticas 4 y 5. Todo cambio al esquema sigue haciéndose
         con migraciones numeradas.
    3.   Cada integrante debe tener confirmaciones propias en días distintos.


                            Parte 1. Dependencias funcionales y normalización

Corresponde a ISC 6 · IIA 7 y 8. Material de apoyo: Unidad III, Parte 3,
y Unidad IV, Parte 1. Ejercicio 1.1. Pautas de diseño En
normalizacion.md, escriba para cada tabla de su proyecto propio la frase
que la describe ---«cada fila es...»--- y revísela contra las cuatro
pautas informales: semántica clara, sin anomalías, pocos nulos y sin
tuplas espurias. Señale qué tabla falla cuál y por qué.

Ejercicio 1.2. Las dependencias funcionales 1. Escriba el conjunto F de
dependencias funcionales de su esquema, obtenido de las reglas del
negocio y no de los datos de ejemplo. Cada dependencia con la regla que
la justifica. 2. Calcule el cierre de atributos necesario para encontrar
las claves candidatas de cada tabla, paso a paso. 3. Reduzca F a un
conjunto mínimo con los tres pasos ---lados derechos simples, sin
atributos sobrantes, sin dependencias redundantes--- y justifique cada
eliminación con un cierre. 4. Intercambie su conjunto F con el de otro
equipo que conozca su dominio y demuestre si su versión y la del otro
equipo son equivalentes.

Ejercicio 1.3. Las formas normales 1. Determine en qué forma normal está
cada tabla de su esquema actual: 1FN, 2FN, 3FN o BCNF. 2. Lleve a 3FN
las que no lo estén, indicando en cada paso qué dependencia se elimina,
y compruebe BCNF. Si decide quedarse en 3FN, justifique qué dependencia
se perdería. 3. Compruebe que cada descomposición tiene reunión sin
pérdida, con la prueba de los atributos comunes, y que preserva las
dependencias. 4. Implemente el esquema resultante como migración sobre
la base poblada, conservando los datos: mueva los renglones a las tablas
nuevas, no los vuelva a cargar a mano. Si su esquema ya estaba en 3FN,
demuéstrelo con las dependencias y el cierre, y normalice en su lugar
una tabla desnormalizada a propósito que construya con datos de su
dominio.

Ejercicio 1.4. El almacén asignado, frente a las formas normales El
almacén dimensional del proyecto asignado está desnormalizado a
propósito. Identifique en qué forma normal está cada dimensión, qué
dependencia transitiva conserva y qué gana el almacén al conservarla.
Cierre con un párrafo: cuándo conviene desnormalizar y qué tendría que
vigilar si lo hiciera en su proyecto propio.

                                          Parte 2. Álgebra relacional

Corresponde a ISC 7 y 8 · IIA 6. Material de apoyo: Unidad III, Parte 2.

Ejercicio 2.1. Sus datos en RelaX Escriba un script que exporte una
muestra de su base normalizada ---de diez a treinta renglones por tabla,
conservando la integridad referencial--- al formato de grupo de RelaX.
El grupo se versiona en el repositorio y se puede cargar en la pestaña
Editor de Grupo. Exportarlo a mano no cuenta: si la base cambia, el
grupo se regenera con el mismo comando.

Ejercicio 2.2. Consultas en álgebra Escriba sobre su proyecto propio
consultas que cubran todos los operadores, con al menos estas
cantidades:

                     Operador                    Al menos                   Qué debe demostrar
       Selección σ y proyección π                3              Filtrar filas y columnas, y componerlos
                                                                Compatibilidad de unión entre dos
       Unión, diferencia e intersección          3
                                                                relaciones
       Producto cartesiano ×                     1              Por qué casi nunca se usa solo
                                                                Qué filas se pierden y cuáles se
       Reunión natural, theta y externa          3
                                                                conservan
       Agregación y agrupación γ                 2              Un resumen por grupo
       División ÷                                1              Una pregunta con «todos»

De cada consulta entregue, en algebra.md: 1. La pregunta del dominio que
responde, en una línea. 2. La expresión en álgebra, escrita por pasos
con asignaciones cuando sea larga.  3. La captura de RelaX con el árbol
y el resultado. 4. La consulta SQL equivalente y la comprobación de que
devuelve las mismas filas en el gestor.

Ejercicio 2.3. El álgebra del proyecto asignado Tome tres de las
consultas que el sistema asignado ejecuta ---en su backend o en su
documentación--- y escríbalas en álgebra relacional. Dibuje su árbol y
diga qué operador hace el trabajo pesado en cada una.

                                            Parte 3. El contenedor

Es el entregable que reúne las dos partes. Con el repositorio recién
clonado, un solo comando debe: 1. Levantar el gestor con el esquema
normalizado y los datos ya migrados. 2. Ejecutar cada consulta de la
Parte 2 en su versión SQL y mostrar la pregunta, la expresión en álgebra
y el resultado, en orden. 3. Regenerar el grupo de RelaX desde la base.
4. Terminar sin errores y sin pedir nada al usuario: credenciales de
prueba en un archivo de ejemplo, nunca reales. Requisitos técnicos. Un
compose.yaml con al menos el servicio del gestor y un servicio que
ejecute las consultas; volúmenes para que los datos sobrevivan a un
reinicio; scripts de inicialización que se ejecuten solos; y un README
en inglés que diga, en las primeras líneas, el comando para levantarlo y
lo que se debe ver. La prueba. Antes de entregar, otro integrante clona
el repositorio en una carpeta nueva, ejecuta el comando y registra en el
README que funcionó, con la fecha y el identificador de la confirmación.

                                            Trabajo por integrante

Individual, en un archivo firmado con su nombre. Cada integrante escribe
tres consultas propias que no repitan las del equipo, al menos una con
división o con reunión externa, cada una con su pregunta, su expresión
en álgebra, su captura de RelaX y su SQL. Además, explica con sus
palabras una de las descomposiciones de la Parte 1. Se preguntará en
clase y se le pedirá modificar una consulta en el momento.

                                                   Entregable

Todo va en el repositorio del equipo, en Markdown, con las sentencias en
bloques de código y en archivos que el contenedor ejecute. Estructura
sugerida: practica6-8/ normalizacion.md algebra.md
almacen-y-formas-normales.md migraciones/ relax/ exportar-grupo.\*
grupo.txt consultas/ 01-seleccion.sql ... integrantes/ evidencias/
compose.yaml README.md (en inglés, con el comando en las primeras
líneas)

                                               Fecha de entrega

La fecha límite para la entrega de las tres prácticas es el miércoles 02
de diciembre de 2026. Se tomará como hora de entrega la de la última
confirmación en la rama principal del repositorio del equipo. Las
dependencias deben salir de las reglas del negocio: deducirlas mirando
cinco filas de ejemplo es el error más común y se revisará. Los
resultados que reporte deben ser los que devolvió su base. Declare en el
README el uso de herramientas de inteligencia artificial generativa, si
las emplea. 
