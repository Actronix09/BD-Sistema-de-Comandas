# Cuestionario de la Práctica 5.1, preguntas 21 a 40

Prácticas 9, 10, 11 y 12 · Ejercicio 3.2 · Bases de Datos (3CV4)

Respondí las preguntas 21 a 40 de `universidad_avanzada`, que quedaron pendientes de la Práctica 5.1. Parto de mis respuestas de entonces y cambié solo lo que el enunciado nuevo pide. Todo está en [`cuestionario-21-40.sql`](<../../sql/practica9-12/cuestionario-21-40.sql>), cada sentencia con su número, y los resultados de abajo son la salida real de ese archivo ([`3.2-cuestionario.txt`](<../../evidencias/practica9-12/3.2-cuestionario.txt>)) sobre una copia de la base.

## Qué cambió respecto a la 5.1

Cuando la pregunta pide «el más» o «la más», la consulta tiene que seguir bien si hay empate. Eso no lo cumplían tres de mis respuestas:

| Pregunta | Antes | Ahora |
| :-- | :-- | :-- |
| 31 · departamento con más profesores | Mostraba todos los departamentos ordenados y yo leía el primero | Agrupo y me quedo con los que igualan `MAX(profesores)` |
| 32 · profesor con más grupos | `ORDER BY … LIMIT 3` | Igual que la 31, contra el máximo de grupos |
| 40 · asignatura más popular | `ORDER BY … LIMIT 3`, en las dos lecturas | Igual, contra el máximo de inscripciones y contra el máximo de la cifra oficial |

Las preguntas 26, 28 y 30 ya comparaban contra `MAX(...)` y no las toqué. Para las comparaciones contra el máximo uso una subconsulta sobre una CTE (`WHERE n = (SELECT MAX(n) FROM cte)`), porque así se lee igual que la pregunta y no hay que escribir el máximo dos veces. Un `RANK() = 1` hace lo mismo; lo dejé así por ser más corto.

En la 36 `grupos.inscritos` es la cifra oficial de control escolar, y esa columna es la que uso. El resto de las respuestas quedó igual y sus resultados coinciden con los de mi PDF.

---

## 21. Lista el nombre completo de todos los profesores con su departamento

Son 15 profesores, cada uno con su departamento. Uso `LEFT JOIN` para que un profesor sin departamento no desaparezca de la lista.

```sql
SELECT p.nombre || ' ' || p.apellido AS profesor, d.nombre AS departamento
FROM profesores p
LEFT JOIN departamentos d ON p.id_departamento = d.id_departamento
ORDER BY p.dni;
```

```text
        profesor         |        departamento        
-------------------------+----------------------------
 Ana García Martínez     | Ciencias de la Computación
 Luis Pérez Rodríguez    | Ciencias de la Computación
 María López Fernández   | Matemáticas
 Carlos Ruiz Sánchez     | Ingeniería de Software
 Laura Gómez Torres      | Ingeniería de Software
 Jorge Martín Díaz       | Sistemas de Información
 Patricia Hernández Cruz | Inteligencia Artificial
 Roberto Silva Moreno    | Ciencias de la Computación
 Carmen Vega Ramírez     | Inteligencia Artificial
 Miguel Torres Castillo  | Redes y Telecomunicaciones
 Elena Jiménez Ortiz     | Redes y Telecomunicaciones
 Fernando Castro Mora    | Seguridad Informática
 Isabel Ramos Vargas     | Seguridad Informática
 Diego Flores Núñez      | Matemáticas
 Sofía Mendoza Cruz      | Sistemas de Información
(15 rows)
```

## 22. ¿Cuántos estudiantes están inscritos en asignaturas del departamento 'Ciencias de la Computación'?

7 estudiantes. Hay más inscripciones que estudiantes porque algunos llevan más de una asignatura del departamento, así que cuento con `COUNT(DISTINCT)`.

```sql
SELECT COUNT(DISTINCT i.matricula_estudiante) AS estudiantes
FROM inscripciones i
JOIN grupos g ON i.id_grupo = g.id_grupo
JOIN asignaturas a ON g.codigo_asignatura = a.codigo
JOIN departamentos d ON a.id_departamento = d.id_departamento
WHERE d.nombre = 'Ciencias de la Computación';
```

```text
 estudiantes 
-------------
           7
(1 row)
```

## 23. Muestra todas las asignaturas con sus prerequisitos (nombre de ambas)

19 relaciones asignatura-prerequisito. La tabla `asignaturas` se une dos veces, una por cada nombre.

```sql
SELECT a.nombre AS asignatura, pre.nombre AS prerequisito
FROM prerequisitos p
JOIN asignaturas a ON p.asignatura = a.codigo
JOIN asignaturas pre ON p.prerequisito = pre.codigo
ORDER BY a.codigo, pre.codigo;
```

```text
        asignatura         |          prerequisito          
---------------------------+--------------------------------
 Estructuras de Datos      | Introducción a la Programación
 Algoritmos Avanzados      | Estructuras de Datos
 Bases de Datos            | Estructuras de Datos
 Inteligencia Artificial   | Algoritmos Avanzados
 Inteligencia Artificial   | Álgebra Lineal
 Aprendizaje Automático    | Inteligencia Artificial
 Aprendizaje Automático    | Matemáticas Discretas
 Deep Learning             | Aprendizaje Automático
 Cálculo II                | Cálculo I
 Álgebra Lineal            | Cálculo II
 Matemáticas Discretas     | Álgebra Lineal
 Redes Avanzadas           | Redes de Computadoras
 Ingeniería de Software II | Ingeniería de Software I
 Arquitectura de Software  | Ingeniería de Software II
 Criptografía              | Matemáticas Discretas
 Criptografía              | Fundamentos de Seguridad
 Ethical Hacking           | Criptografía
 Business Intelligence     | Bases de Datos
 Business Intelligence     | Sistemas de Información
(19 rows)
```

## 24. ¿Cuántos profesores de categoría 'TIT' imparten grupos en semestre 2024-1?

6 profesores.

```sql
SELECT COUNT(DISTINCT p.dni) AS profesores_tit
FROM profesores p
JOIN grupos g ON g.dni_profesor = p.dni
WHERE p.categoria = 'TIT' AND g.semestre = '2024-1';
```

```text
 profesores_tit 
----------------
              6
(1 row)
```

## 25. ¿Cuántos estudiantes tienen como tutor a un profesor del departamento 'Matemáticas'?

2 estudiantes.

```sql
SELECT COUNT(*) AS estudiantes
FROM estudiantes e
JOIN profesores p ON e.tutor_dni = p.dni
JOIN departamentos d ON p.id_departamento = d.id_departamento
WHERE d.nombre = 'Matemáticas';
```

```text
 estudiantes 
-------------
           2
(1 row)
```

## 26. ¿Cuál es el nombre del profesor con el salario más alto?

Patricia Hernández Cruz, con 60000.00. Con empate devuelve a todos los que tengan el salario máximo, porque compara contra `MAX(salario)` en vez de tomar la primera fila.

```sql
SELECT nombre, apellido, salario
FROM profesores
WHERE salario = (SELECT MAX(salario) FROM profesores);
```

```text
  nombre  |    apellido    | salario  
----------+----------------+----------
 Patricia | Hernández Cruz | 60000.00
(1 row)
```

## 27. ¿Cuántos profesores ganan más que el salario promedio?

6 profesores ganan más que el promedio.

```sql
SELECT COUNT(*) AS profesores
FROM profesores
WHERE salario > (SELECT AVG(salario) FROM profesores);
```

```text
 profesores 
------------
          6
(1 row)
```

## 28. ¿Cuál es el nombre del estudiante con el promedio más alto?

Carmen Flores Vega, con 9.50. Con empate salen todos los estudiantes con el promedio máximo.

```sql
SELECT nombre, apellido, promedio
FROM estudiantes
WHERE promedio = (SELECT MAX(promedio) FROM estudiantes);
```

```text
 nombre |  apellido   | promedio 
--------+-------------+----------
 Carmen | Flores Vega |     9.50
(1 row)
```

## 29. ¿Cuántas asignaturas tienen más créditos totales (teoría+práctica) que el promedio?

6 asignaturas superan el promedio de créditos totales.

```sql
SELECT COUNT(*) AS asignaturas
FROM asignaturas
WHERE creditos_teoria + creditos_practica >
      (SELECT AVG(creditos_teoria + creditos_practica) FROM asignaturas);
```

```text
 asignaturas 
-------------
           6
(1 row)
```

## 30. ¿Qué departamento tiene el mayor presupuesto? (nombre)

Inteligencia Artificial, con 600000.00. Con empate salen todos los departamentos con el presupuesto máximo.

```sql
SELECT nombre, presupuesto
FROM departamentos
WHERE presupuesto = (SELECT MAX(presupuesto) FROM departamentos);
```

```text
         nombre          | presupuesto 
-------------------------+-------------
 Inteligencia Artificial |   600000.00
(1 row)
```

## 31. ¿Qué departamento tiene más profesores? (nombre y cantidad)

Ciencias de la Computación, con 3 profesores; los demás tienen 2 o menos. Con empate salen todos los departamentos con la cantidad máxima de profesores. En los datos no hay empate: CC tiene 3 y le siguen dos con 2. Antes leía la primera fila de una lista ordenada, que sale bien solo porque no hay empate.

```sql
WITH por_departamento AS (
    SELECT d.nombre, COUNT(*) AS profesores
    FROM departamentos d
    JOIN profesores p ON p.id_departamento = d.id_departamento
    GROUP BY d.id_departamento, d.nombre
)
SELECT nombre, profesores
FROM por_departamento
WHERE profesores = (SELECT MAX(profesores) FROM por_departamento)
ORDER BY nombre;
```

```text
           nombre           | profesores 
----------------------------+------------
 Ciencias de la Computación |          3
(1 row)
```

## 32. ¿Qué profesor imparte más grupos en semestre 2024-1? (nombre completo)

Ana García Martínez, con 4 grupos; la sigue María con 3. Con empate salen todos los profesores con la cantidad máxima. Aquí no hay: 4 contra 3. La versión del PDF terminaba en `LIMIT 3`, que mostraba el podio y no al ganador; ahora la fila que sale es la que compite con el máximo.

```sql
WITH por_profesor AS (
    SELECT p.dni, p.nombre || ' ' || p.apellido AS profesor, COUNT(*) AS grupos
    FROM profesores p
    JOIN grupos g ON g.dni_profesor = p.dni
    WHERE g.semestre = '2024-1'
    GROUP BY p.dni, p.nombre, p.apellido
)
SELECT profesor, grupos
FROM por_profesor
WHERE grupos = (SELECT MAX(grupos) FROM por_profesor)
ORDER BY profesor;
```

```text
      profesor       | grupos 
---------------------+--------
 Ana García Martínez |      4
(1 row)
```

## 33. ¿Cuántos estudiantes tiene cada tutor? (solo tutores con más de 2 estudiantes)

Solo Ana García Martínez (P001), con 3 estudiantes.

```sql
SELECT p.dni, p.nombre || ' ' || p.apellido AS tutor, COUNT(*) AS estudiantes
FROM profesores p
JOIN estudiantes e ON e.tutor_dni = p.dni
GROUP BY p.dni, p.nombre, p.apellido
HAVING COUNT(*) > 2;
```

```text
 dni  |        tutor        | estudiantes 
------+---------------------+-------------
 P001 | Ana García Martínez |           3
(1 row)
```

## 34. ¿Cuál es el promedio de calificaciones finales de estudiantes aprobados?

8.88, sobre las 14 inscripciones con estado `Aprobado`.

```sql
SELECT COUNT(*) AS aprobadas, ROUND(AVG(calificacion_final), 2) AS promedio
FROM inscripciones
WHERE estado = 'Aprobado';
```

```text
 aprobadas | promedio 
-----------+----------
        14 |     8.88
(1 row)
```

## 35. ¿Cuántas asignaturas hay por cada nivel? (Básico, Intermedio, Avanzado, Especialización)

Intermedio 8, Avanzado 7, Básico 4 y Especialización 2.

```sql
SELECT nivel, COUNT(*) AS asignaturas
FROM asignaturas
GROUP BY nivel
ORDER BY asignaturas DESC, nivel;
```

```text
      nivel      | asignaturas 
-----------------+-------------
 Intermedio      |           8
 Avanzado        |           7
 Básico          |           4
 Especialización |           2
(4 rows)
```

## 36. ¿Cuántos grupos están al límite o sobrecupo (inscritos >= cupo)?

2 grupos: CS101-B está justo en su cupo (40 de 40) y MA101-B tiene sobrecupo (46 de 45). Usé `grupos.inscritos`, la cifra oficial de control escolar.

```sql
SELECT COUNT(*) AS grupos FROM grupos WHERE inscritos >= cupo;
SELECT codigo_asignatura, numero_grupo, cupo, inscritos FROM grupos WHERE inscritos >= cupo;
```

```text
 grupos 
--------
      2
(1 row)

 codigo_asignatura | numero_grupo | cupo | inscritos 
-------------------+--------------+------+-----------
 CS101             | B            |   40 |        40
 MA101             | B            |   45 |        46
(2 rows)
```

## 37. ¿Cuántas asignaturas NO tienen prerequisitos?

6 asignaturas: CS101, MA101, NET201, SE201, SEC201 y SI201.

```sql
SELECT COUNT(*) AS asignaturas
FROM asignaturas a
WHERE NOT EXISTS (SELECT 1 FROM prerequisitos p WHERE p.asignatura = a.codigo);
```

```text
 asignaturas 
-------------
           6
(1 row)
```

## 38. ¿Cuántos profesores NO imparten grupos en el semestre 2024-1?

Solo 1: Roberto Silva Moreno (P008). Usé `NOT EXISTS` porque `grupos.dni_profesor` acepta `NULL`, y con `NOT IN` bastaría un nulo para que la consulta no devolviera nada.

```sql
SELECT COUNT(*) AS profesores
FROM profesores p
WHERE NOT EXISTS (SELECT 1 FROM grupos g
                  WHERE g.dni_profesor = p.dni AND g.semestre = '2024-1');
SELECT p.dni, p.nombre, p.apellido
FROM profesores p
WHERE NOT EXISTS (SELECT 1 FROM grupos g
                  WHERE g.dni_profesor = p.dni AND g.semestre = '2024-1');
```

```text
 profesores 
------------
          1
(1 row)

 dni  | nombre  |   apellido   
------+---------+--------------
 P008 | Roberto | Silva Moreno
(1 row)
```

## 39. ¿Cuántos estudiantes tienen promedio superior al promedio general?

8 estudiantes superan el promedio general.

```sql
SELECT COUNT(*) AS estudiantes
FROM estudiantes
WHERE promedio > (SELECT AVG(promedio) FROM estudiantes);
```

```text
 estudiantes 
-------------
           8
(1 row)
```

## 40. ¿Cuál es la asignatura más popular (más inscripciones) en semestre 2024-1?

Contando los registros de `inscripciones`, CS102 (Estructuras de Datos) con 3. Si en vez de eso se suma `grupos.inscritos`, la cifra oficial, la más alta es MA101 (Cálculo I) con 86. Las dos lecturas son distintas y las dejé las dos. Con empate salen todas las asignaturas con el máximo, en cada lectura. Aquí no hay empate en ninguna: 3 contra 2 en inscripciones y 86 contra 75 en cifra oficial. La versión del PDF usaba `ORDER BY … LIMIT 3` en las dos.

```sql
-- Contando los registros de la tabla inscripciones
WITH por_asignatura AS (
    SELECT a.codigo, a.nombre, COUNT(*) AS inscripciones
    FROM inscripciones i
    JOIN grupos g ON i.id_grupo = g.id_grupo
    JOIN asignaturas a ON g.codigo_asignatura = a.codigo
    WHERE g.semestre = '2024-1'
    GROUP BY a.codigo, a.nombre
)
SELECT codigo, nombre, inscripciones
FROM por_asignatura
WHERE inscripciones = (SELECT MAX(inscripciones) FROM por_asignatura)
ORDER BY codigo;
-- Otra lectura: sumando la cifra oficial de la columna grupos.inscritos
WITH oficial AS (
    SELECT g.codigo_asignatura, a.nombre, SUM(g.inscritos) AS inscritos_oficiales
    FROM grupos g
    JOIN asignaturas a ON g.codigo_asignatura = a.codigo
    WHERE g.semestre = '2024-1'
    GROUP BY g.codigo_asignatura, a.nombre
)
SELECT codigo_asignatura, nombre, inscritos_oficiales
FROM oficial
WHERE inscritos_oficiales = (SELECT MAX(inscritos_oficiales) FROM oficial)
ORDER BY codigo_asignatura;
```

```text
 codigo |        nombre        | inscripciones 
--------+----------------------+---------------
 CS102  | Estructuras de Datos |             3
(1 row)

 codigo_asignatura |  nombre   | inscritos_oficiales 
-------------------+-----------+---------------------
 MA101             | Cálculo I |                  86
(1 row)
```
