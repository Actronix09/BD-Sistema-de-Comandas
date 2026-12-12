                Instituto Politécnico Nacional
               Escuela Superior de Cómputo
                                    Programa académico / Plan de estudios

                                Ingeniería en Sistemas Computacionales / 2020



                                            Unidad de aprendizaje

                                                Bases de Datos

Prácticas 9, 10, 11 y 12: "Cálculo relacional", "Desarrollo de consultas
simples empleando SQL", "Desarrollo de subconsultas empleando SQL",
"Creación de disparadores y procedimientos almacenados para una base de
datos relacional", "Creación de bases de datos", "Operaciones insert,
delete y update", "Operación Select-from-where" y "Funciones agregadas y
agrupación"

Objetivo: Que su equipo exprese consultas en cálculo relacional y en SQL
sobre sus datos reales, que reconstruya su base con vistas e índices en
más de un gestor, que mida el efecto de un índice y que traslade reglas
del negocio a disparadores y procedimientos almacenados, comprobando
cada resultado en el gestor.

La relación de las prácticas conforme a los programas sintéticos de las
dos carreras es la siguiente. Ambas carreras realizan todo el
contenido: 1. Práctica 9. ISC: "Cálculo relacional". IIA: "Creación de
bases de datos". 2. Práctica 10. ISC: "Desarrollo de consultas simples
empleando SQL". IIA: "Operaciones insert, delete y update". 3. Práctica
11. ISC: "Desarrollo de subconsultas empleando SQL". IIA: "Operación
Select-from-where". 4. Práctica 12. ISC: "Creación de disparadores y
procedimientos almacenados para una base de datos relacional". IIA:
"Funciones agregadas y agrupación". Los ocho títulos forman un solo
recorrido: de la descripción formal de una consulta a la base que
trabaja sola. Por eso el documento se organiza por tema y no por número.
La primera parte trata el cálculo relacional, la segunda la creación y
edición de la base, la tercera las consultas y la cuarta los
disparadores y procedimientos. La quinta reúne todo en el contenedor.

Es el último bloque de prácticas del curso. Lo que construya aquí es lo
que presentará en el proyecto final, así que cada consulta debe
responder una pregunta real de su dominio.

                                     Continuidad del entorno de trabajo

    1.   Cree la rama practica9-12 a partir de la rama principal del repositorio del equipo y cierre con un Pull
         Request revisado por otro integrante y fusionado.
    2.   Parta de las bases normalizadas y pobladas de las Prácticas 6, 7 y 8. El contenedor de esas prácticas
         debe seguir levantando con un solo comando.
    3.   Todo cambio al esquema sigue haciéndose con migraciones numeradas, incluidas las vistas, los
         índices, los disparadores y los procedimientos.
    4.   Cada integrante debe tener confirmaciones propias en días distintos.


                                        Parte 1. Cálculo relacional
                  Corresponde a la Práctica 9 de ISC. Material de apoyo: Unidad IV, Parte 2.

Ejercicio 1.1. Consultas en cálculo de tuplas Escriba en calculo.md
cinco consultas de su proyecto propio en cálculo de tuplas antes de
escribirlas en SQL. De cada una entregue la pregunta del dominio, la
expresión, la captura de RelaX, la consulta SQL equivalente y la
comprobación de que devuelve las mismas filas en el gestor. 1. Al menos
una debe usar ∃ y traducirse a EXISTS. 2. Al menos una debe usar ∀ y
traducirse a NOT EXISTS: una pregunta con «todos». 3. Toda variable debe
quedar atada a su relación. { t \| t.carrera = 'ISC' } no es una
expresión segura. Cargue el grupo que genera su script de la Práctica
6-8 y use la pestaña TRC de RelaX. La versión probada para este
documento no acepta forall: escriba ∀ como ¬∃...¬, es decir, «no existe
uno que no». Este ejemplo se ejecutó en RelaX con la base escuela y
devuelve a Ana: { a.nombre \| alumno(a) and not exists r (requerida(r)
and not exists i (inscrito(i) and i.boleta = a.boleta and i.clave =
r.clave)) }

Ejercicio 1.2. Cálculo de dominios Escriba una de las cinco consultas en
cálculo de dominios y compárela con su versión de tuplas: qué variables
aparecen en cada una y cuál resulta más clara. RelaX no tiene pestaña
para este cálculo, así que se entrega escrita y razonada.

Ejercicio 1.3. Una pregunta en tres lenguajes Tome su consulta de
división de las Prácticas 6, 7 y 8 y escríbala en álgebra, en cálculo de
tuplas y en SQL. Explique qué lenguaje dice cómo obtener el resultado y
cuáles dicen solo qué se quiere, y compruebe que las tres devuelven lo
mismo.

                                      Parte 2. Crear y editar la base
              Corresponde a las Prácticas 9 y 10 de IIA. Material de apoyo: Unidad III, Parte 1.

Ejercicio 2.1. La base desde cero Un solo script debe borrar y volver a
crear la base completa, con DROP DATABASE y CREATE DATABASE, ejecutar
las migraciones en orden y cargar los datos. Ejecútelo dos veces
seguidas y entregue la salida de la terminal de la segunda corrida con
el conteo de renglones por tabla.

Ejercicio 2.2. Vistas Cree tres vistas con CREATE VIEW, cada una con un
propósito distinto: 1. Una de reporte, que oculte la complejidad de una
reunión de tres o más tablas. 2. Una de seguridad, que omita columnas
sensibles. Otorgue SELECT sobre ella al rol de consulta de la Práctica 4
y demuestre que ese rol no puede leer la tabla original. 3. Una que
intente admitir UPDATE. Documente si el gestor la acepta como
actualizable y por qué.

Ejercicio 2.3. Su esquema en un segundo gestor Lleve su esquema a un
gestor distinto del que usa y ejecute ahí cinco de sus consultas. El
laboratorio 09- comparacion-gestores del taller trae PostgreSQL, MySQL,
MariaDB, SQLite, SQL Server y Oracle. En portabilidad.md registre cada
cambio que tuvo que hacer, si la sintaxis era estándar o extensión, y si
los resultados coincidieron. Cuidado con lo que no da error: en MySQL y
MariaDB, \|\| devuelve 0 en lugar de concatenar.

Ejercicio 2.4. Edición de valores en lote Partiendo de lo que hizo en la
Práctica 5, resuelva una situación real de su dominio que requiera
varias operaciones dentro de una transacción: por ejemplo, archivar los
renglones de más de cierta antigüedad en una tabla histórica. Debe
combinar INSERT desde una consulta, UPDATE y DELETE con subconsulta.
Muestre los conteos antes y después, y compruebe que ningún renglón se
perdió ni se duplicó.  Parte 3. Consultas en SQL Corresponde a las
Prácticas 10 y 11 de ISC y 11 y 12 de IIA. Material de apoyo: Unidad
III, Parte 1, y las sesiones de la Unidad V.

Ejercicio 3.1. Consultas sobre el proyecto propio Escriba consultas que
respondan preguntas reales de su dominio, con al menos estas cantidades:

                                               Al
                   Tema                                              Qué debe demostrar
                                              menos
                                                       DISTINCT y ORDER BY con más de una
     Proyección, duplicados y orden       2
                                                       columna
                                                       LIKE, BETWEEN, IN y el manejo correcto de
     Condiciones                          3
                                                       NULL
                                                       COUNT, SUM, AVG, MIN y MAX, y qué hacen
     Funciones agregadas                  2
                                                       con los nulos
                                                       GROUP BY con HAVING: la diferencia con
     Agrupación                           3
                                                       WHERE
                                                       Interna, externa, de una tabla consigo misma y de
     Reunión                              4
                                                       tres o más tablas
     Operaciones de conjuntos             2            UNION, EXCEPT o INTERSECT
     Subconsultas en WHERE                3            IN, ANY o ALL, con una sola fila y con varias
                                                       Una tabla derivada que una consulta simple no
     Subconsultas en FROM                 2
                                                       resuelve
                                                       EXISTS y NOT EXISTS; una pregunta con
     Subconsultas correlacionadas         3
                                                       «todos»
     Consultas analíticas                 3            Una expresión WITH y dos funciones de ventana

De cada consulta entregue, en consultas.md: 1. La pregunta del dominio,
en una línea. 2. La sentencia, también como archivo en consultas/, para
que el contenedor la ejecute. 3. El resultado que devolvió su base y
cuántas filas fueron. 4. Una línea que explique por qué ese resultado es
correcto: con qué lo comprobó. Una consulta que devuelve algo no es
necesariamente correcta. Elija casos en que pueda verificar el resultado
a mano, y señale en cuáles una reunión interna perdería filas que la
externa conserva.

Ejercicio 3.2. Las preguntas 21 a 40 de universidad_avanzada Resuelva
las preguntas 21 a 40 del cuestionario de la Práctica 5.1, que quedaron
pendientes para este bloque. Use la base con los archivos revisados para
2027-1. Entregue en cuestionario-21-40.sql cada sentencia con su número,
y en un archivo Markdown el resultado. Cuando la pregunta pida «el más»
o «la más», escriba una consulta que siga funcionando si hay empate, no
una que tome solo la primera fila. Para la pregunta 36, grupos.inscritos
es la cifra oficial de control escolar: use esa columna.

Ejercicio 3.3. Rendimiento Genere una tabla de al menos cien mil
renglones con datos de su dominio y tome una de sus consultas con
filtro. En rendimiento.md entregue: 1. El plan de ejecución real con
EXPLAIN ANALYZE, antes de crear el índice, con el tiempo que reporta. 2.
El mismo plan después de crearlo con CREATE INDEX. Actualice las
estadísticas con ANALYZE antes de medir. 3. Qué operador cambió en el
plan y cuántas veces mejoró el tiempo. 4. Una consulta que no aproveche
ese índice, y por qué. 5. El costo: cuánto ocupa el índice y cuánto
tarda ahora un INSERT masivo. Como referencia, con trescientos mil
renglones en PostgreSQL 18, el plan pasó de Seq Scan a Bitmap Index
Scan. EXPLAIN no es parte de ANSI SQL y su salida cambia con cada
gestor. Ejercicio 3.4. El almacén asignado Escriba tres consultas
analíticas sobre el almacén de su proyecto asignado, con agrupación por
dimensión y al menos una función de ventana, como un acumulado o una
clasificación. Compare el resultado con lo que reporta el artículo o el
tablero del sistema, y explique cualquier diferencia.

                         Parte 4. Disparadores y procedimientos almacenados

Corresponde a la Práctica 12 de ISC y a los temas 5.2 y 5.5 de IIA.
Material de apoyo: las sesiones de la Unidad V.

Una regla en un disparador se cumple sin importar qué programa escriba
en la base, pero queda oculta: quien lea la aplicación no la verá. Use
un disparador solo si una restricción declarativa no alcanza, y diga en
cada caso por qué CHECK, UNIQUE o una clave foránea no bastaban.

Ejercicio 4.1. El dato derivado de la Práctica 5.1 En la Práctica 5.1
vio que grupos.inscritos no se actualiza solo. Trabaje en una copia de
universidad_avanzada: primero recalcule la columna con el conteo real de
inscripciones, para que el punto de partida sea coherente, y después
manténgala al día con disparadores. 1. Cubra las tres operaciones: alta
de una inscripción, baja, y cambio de grupo. 2. Compruebe con una
consulta que ningún grupo queda descuadrado después de cada una. 3.
Repita el experimento d de la Práctica 5.1, que borra un estudiante, y
compruebe el resultado. Aviso si usa MySQL o MariaDB. Los borrados en
cascada de las claves foráneas no activan disparadores en esos gestores.
Al probarlo en MySQL 9.7, borrar directamente de inscripciones dejó todo
cuadrado, pero borrar el estudiante dejó dos grupos descuadrados; en
PostgreSQL 18 no quedó ninguno. Compruebe qué ocurre en su gestor y, si
es su caso, explique cómo lo resuelve.

Ejercicio 4.2. Disparadores de su proyecto Cree al menos tres
disparadores en su proyecto propio: 1. Uno BEFORE que rechace una
operación que viola una regla del negocio, con un mensaje claro. 2. Uno
AFTER de auditoría, que registre en una tabla quién cambió qué y cuándo.
3. Uno que mantenga un dato derivado, con la justificación de por qué lo
guarda en lugar de calcularlo. De cada uno entregue la regla del
dominio, una prueba en que actúa y una en que no debe actuar. Explique
si es por fila o por sentencia, y qué pasaría si una carga masiva lo
activa cien mil veces.

Ejercicio 4.3. Procedimientos almacenados Cree al menos dos
procedimientos para operaciones reales de su dominio. Al menos uno debe
recibir parámetros, tocar dos o más tablas, y validar los datos: si algo
falla, el gestor debe dejar la base como estaba y responder con un
mensaje útil. Muestre una llamada exitosa y una rechazada, con los
conteos antes y después. El lenguaje de los procedimientos casi no es
portable: PL/pgSQL en PostgreSQL y otro distinto en MySQL. Si en el
ejercicio 2.3 usó un segundo gestor, indique qué tendría que reescribir.

Ejercicio 4.4. Permisos sobre procedimientos Retire al rol de la
aplicación el permiso directo de escribir en una tabla y otórguele en su
lugar EXECUTE sobre el procedimiento que la modifica. Demuestre que el
rol puede llamarlo y que ya no puede escribir en la tabla directamente.
En PostgreSQL, el procedimiento debe declararse con SECURITY DEFINER
para que se ejecute con los permisos de su dueño. Actualice la matriz de
permisos de la Práctica 4.  Parte 5. El contenedor y la integración
continua

Se califica igual que en las Prácticas 6, 7 y 8: clonando el repositorio
en una máquina limpia y ejecutando un solo comando. Ese comando ahora
debe: 1. Crear la base desde cero, con vistas, índices, disparadores y
procedimientos. 2. Ejecutar cada consulta de la Parte 3 y mostrar la
pregunta y el resultado, en orden. 3. Ejecutar las pruebas de la Parte 4
y terminar con error si alguna falla. 4. Terminar sin pedir nada al
usuario. Agregue un flujo de GitHub Actions que se ejecute en cada Pull
Request: un servicio de PostgreSQL o de su gestor, la reconstrucción del
esquema desde los scripts versionados, la carga de datos de prueba y la
verificación de al menos una consulta. Muestre la insignia de estado en
el README, y un Pull Request en que el flujo haya fallado y otro en que
haya pasado.

                                           Trabajo por integrante

Individual, en un archivo firmado con su nombre. Cada integrante escribe
tres consultas propias que no repitan las del equipo, al menos una
correlacionada, cada una con su pregunta, su resultado y su expresión en
cálculo o en álgebra. Además, explica con sus palabras uno de los
disparadores del equipo. Se preguntará en clase y se le pedirá modificar
una consulta en el momento.

                                                 Entregable

Todo va en el repositorio del equipo, en Markdown, con las sentencias en
bloques de código y en archivos que el contenedor ejecute. Estructura
sugerida: practica9-12/ calculo.md portabilidad.md consultas.md
cuestionario-21-40.sql rendimiento.md disparadores.md procedimientos.md
migraciones/ consultas/ 01-proyeccion.sql ... pruebas/ integrantes/
evidencias/ .github/workflows/ compose.yaml README.md (en inglés, con el
comando en las primeras líneas)

                                             Fecha de entrega

La fecha límite para la entrega de las cuatro prácticas es el jueves 10
de diciembre de 2026. Se tomará como hora de entrega la de la última
confirmación en la rama principal del repositorio del equipo.

Los resultados que reporte deben ser los que devolvió su base. Declare
en el README el uso de herramientas de inteligencia artificial
generativa, si las emplea. 
