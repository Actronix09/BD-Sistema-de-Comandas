                Instituto Politécnico Nacional
               Escuela Superior de Cómputo
                                    Programa académico / Plan de estudios

                                Ingeniería en Sistemas Computacionales / 2020



                                            Unidad de aprendizaje

                                                Bases de Datos


                               Proyecto del segundo parcial de Bases de Datos

Objetivo. El equipo demostrará que su proyecto original permite
registrar datos desde la página web y verificar que se guardaron en la
base de datos. Asimismo, pondrá en funcionamiento el proyecto asignado
en su propio entorno, formulará consultas en álgebra relacional y
propondrá mejoras a partir del análisis del artículo correspondiente.

Cada equipo dispone de trece minutos. El docente asignará la fecha y la
hora. Todos los integrantes participarán. Quien trabaje de forma
individual tendrá el mismo tiempo y los mismos requisitos. Cada minuto
adicional descontará un punto de la calificación final.

La exposición se organizará de la siguiente manera.

               Parte                                Qué se muestra                            Tiempo
                                 Registro desde la web, verificación en la BD y práctica
       Proyecto propio                                                                      6 minutos
                                 integrada
                                 Sistema montado y consultas en álgebra relacional y
       Proyecto asignado                                                                    5 minutos
                                 SQL
       Artículo del proyecto
                                 Resultados del manuscrito y mejoras propuestas             2 minutos
       asignado


                                      Primera parte. El proyecto propio

El equipo desarrollará una aplicación web a partir de la página que
presentó en el primer parcial. La aplicación deberá permitir el registro
de datos. 1. Registro. El equipo capturará y enviará un registro de
prueba desde un formulario de su aplicación web. En el gestor,
localizará la fila guardada con una consulta SELECT por su clave o por
un valor identificable y comprobará que los datos coincidan con los
capturados. 2. Conexión con la base de datos. Explicará cómo se envían
los datos del formulario a la base a través del backend o la API. Si la
interfaz se aloja en GitHub Pages, el formulario se comunicará con un
backend accesible desde el navegador. Las credenciales se configurarán
del lado del servidor. 3. Esquema y reglas de integridad. Mostrará el
modelo relacional actualizado y las tablas que intervienen en el
registro. Explicará las claves y restricciones de dominio y de
integridad referencial que usa, y señalará dónde están los scripts de
creación, carga y migración. Justificará los permisos, las acciones
referenciales o las transacciones que apliquen. 4. Práctica integrada 6,
7 y 8. La tratará como una sola práctica. Explicará una decisión de
normalización con sus dependencias funcionales y claves candidatas, el
paso hasta 3FN y la comprobación de FNBC. Mostrará una consulta
representativa en RelaX con su SQL equivalente y comparará los
resultados. En el repositorio quedará el conjunto de ejercicios de
selección, proyección, conjuntos, producto, reuniones, agrupación y
división.  Segunda parte. El proyecto asignado

El equipo conservará el proyecto asignado en el primer parcial: sismos,
consumo de agua u obras públicas. Usará el repositorio de la versión
actual del artículo. 1. Abrirá su versión estática publicada y mostrará
el sistema en funcionamiento desde su propio entorno. Identificará la
base y los datos cargados. Si el proyecto cuenta con backend, lo
levantará localmente. En sismos podrá usar el entorno SQL de SQLite
integrado en la aplicación. 2. Explicará qué hace el sistema y cómo
resolvió una incidencia del montaje. Si algún paso quedó pendiente,
indicará qué intentó, en qué punto falló y cuál fue el mensaje. 3.
Demostrará las tres consultas del backend o de la documentación que
trabajó en la práctica integrada. Para cada una presentará la pregunta,
la expresión en álgebra relacional, el árbol de operadores y el operador
principal. Entre las tres consultas mostrará selección, proyección y al
menos una reunión. 4. Ejecutará el SQL equivalente de cada consulta
sobre la base que montó, mostrará los resultados y explicará cómo
corresponden a la expresión algebraica. Mostrará la ejecución en RelaX
cuando los operadores y los datos usados lo permitan.

                                         Tercera parte. El artículo y las mejoras

El equipo leerá el manuscrito de su proyecto. Los enlaces completos
abren los archivos disponibles en cada repositorio. Sismos · Manuscrito
R3 Word ·
https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.docx
PDF ·
https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/Seismic_CG_manuscript_R3.pdf
iThenticate ·
https://github.com/gabrielhuav/Seismic_Data_Geosciences/blob/main/paper/manuscript/out/ITHENTICATE_R3_05.pdf
Consumo de agua · Manuscrito v3 con grafo Word ·
https://github.com/gabrielhuav/Data_Warehouse_IJCOPI/blob/main/paper/ijcopi/dw_agua_IJCOPI_v3_grafo.docx
Obras públicas · Manuscrito extendido Word ·
https://github.com/gabrielhuav/PublicMunicipalWorks_IJCOPI/blob/main/paper/ijcopi/Paper37_IJCOPI_v1_extendida.docx

     1.   Resumirá el problema, los datos y el método, el resultado principal y el avance con respecto a lo que
          revisó en el primer parcial.
     2.   Propondrá dos mejoras. Para cada una señalará qué limitación observó en el manuscrito o en el
          sistema, qué cambiaría y cómo comprobaría si la mejora funciona.


                                                        Cómo exponer

     1.   El equipo dejará abiertos y probados los sitios, los gestores y las consultas. Tendrá una grabación
          breve de respaldo por si falla la red del laboratorio.
     2.   Mostrará los sitios publicados desde su dirección y explicará los resultados en vivo. Cualquier
          integrante podrá responder preguntas al finalizar.


                                                        Qué se entrega

Antes de su turno, el equipo dejará visibles al inicio del README del
repositorio los siguientes enlaces y archivos. 1. Proyecto propio.
Enlace a la aplicación web o instrucciones para ejecutarla localmente.
Incluirá el esquema, los scripts, la evidencia del registro y los
archivos de la práctica integrada, incluidos normalizacion.md,
algebra.md y el grupo de RelaX. 2. Proyecto asignado. Enlace al fork y a
su versión publicada, instrucciones de montaje y archivo con las tres
consultas, sus árboles, SQL y resultados. 3. Artículo y exposición.
Referencia en APA 7 con enlace directo al manuscrito y DOI si está
disponible, las dos propuestas de mejora, la presentación utilizada y
las aportaciones de cada integrante. El docente publicará los turnos.
Cada equipo deberá estar listo desde la primera sesión de exposiciones. 
