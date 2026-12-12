# Pendientes del proyecto

**Actualizado:** 11-Diciembre-2026, en la noche: después de fusionar el #52, #53 y #54 aquí y el #3 y #4 en fuentes alternas

| | |
| :-- | :-- |
| **Equipo** | Adrian ([@Actronix09](https://github.com/Actronix09)) y Samy ([@Samuel-Hdzx07](https://github.com/Samuel-Hdzx07)) |
| **Proyecto propio** | Sistema de Comandas Profesional · landing: <https://actronix09.github.io/BD-Sistema-de-Comandas/> · demo: <https://actronix09.github.io/Sistema-de-Comandas/> |
| **Proyecto asignado** | [`Actronix09/fuentes-alternas`](https://github.com/Actronix09/fuentes-alternas) · versión publicada: <https://actronix09.github.io/fuentes-alternas/>. El profesor lo aceptó siempre que cumpla con lo que pide cada práctica |
| **Enunciados** | [`docs/enunciados/`](docs/enunciados) |

**Estados:** ✔ listo · ◐ a medias · ✘ sin empezar

---

## Resumen

| Área | Estado | Quién | Lo que falta |
| :-- | :--: | :-- | :-- |
| Prácticas 1 a 5 · correcciones | ✔ | Adrian | Los PDF de la Práctica 1 se regeneraron con `construir.sh`; los issues #6, #12, #13 y #14 ya tienen su comentario |
| Prácticas 6, 7 y 8 · proyecto propio | ✔ | Los dos | Fusionado (#48 y #52), con el trabajo por integrante y la prueba en un clon limpio de Samy |
| Prácticas 9 a 12 · proyecto propio | ✔ | Los dos | Fusionado (#49 y #54); el #50 es el PR que falla a propósito; clon limpio de Samy en el commit `60d346d` |
| Documento final | ✔ | Los dos | [`Proyecto BD.pdf`](<docs/LaTeX/Proyecto BD.pdf>) cubre las Prácticas 1 a 12 y la demo, con las conclusiones personales (#53) |
| Demo en lilyth | ✔ | Adrian | Al día hasta la Práctica 12: migraciones 001 a 100 y el servidor cobra con `CALL registrar_pago` |
| Proyecto asignado · Prácticas 4 y 5 | ◐ | Samy | Faltan el 1.7.1 y el 1.7.2 en `integridad-almacen.md` |
| Proyecto asignado · Prácticas 6, 7 y 8 | ✔ | Los dos | Fusionado en el `main` de fuentes alternas (#3); prueba en un clon limpio de Adrian en el commit `06598a1` |
| Proyecto asignado · Prácticas 9 a 12 | ◐ | Samy | El 3.4 ya está (#4); faltan las capturas de RelaX del cálculo |
| Exposición final | ◐ | Los dos | Confirmar si ya se presentó |

---

## Proyecto asignado: fuentes alternas → Samy

### Prácticas 4 y 5 (`sismos-usgs/practicas-6-8/integridad-almacen.md`)

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| 1.7.1 Carga repetible, todo o nada, con conteos y `COPY` | ◐ | La carga existe (dumps y ETL) y la prueba en un clon limpio la repitió desde cero, pero no hay sección que la justifique |
| 1.7.2 Comparar lo cargado contra el artículo | ◐ | El README trae el hallazgo de las 74,927 fechas con un día de menos, pero no como entregable |
| 1.7.3 Tres restricciones de dominio, probadas en una copia | ✔ | Tres `CHECK` en `dim_tiempo` con `ROLLBACK` |
| 2.3.4 Auditorías que deben salir vacías | ✔ | 0 huérfanas, 0 duplicados en 196,576 hechos |
| 2.5 Hechos, dimensiones, grano y claves foráneas | ✔ | Sección 2.5 |

### Prácticas 6, 7 y 8

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| Normalización y desnormalización aterrizada en Comandas | ✔ | `normalizacion.md` |
| Tres consultas en álgebra con árbol y SQL | ✔ | `consultas-sistema.md` |
| Trabajo individual | ✔ | `consultas-individuales.md` con sus capturas de RelaX |
| Contenedor de un solo comando y prueba en un clon limpio | ✔ | Probado por Adrian el 11-Diciembre: pasó |

### Prácticas 9 a 12

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| Cálculo relacional | ◐ | `calculo.md` con cinco consultas; faltan las capturas de RelaX y la comparación de filas con PostgreSQL |
| 3.4 Tres consultas analíticas con función de ventana | ✔ | `analiticas.md`, `consultas/analiticas.sql` y su evidencia. El checklist del README todavía la marca sin hacer |

---

## Demo web

| Pendiente | Estado |
| :-- | :--: |
| Probar desde el celular con datos móviles | ✘ |
| Plan B: el mismo contenedor en la laptop | ✘ |
| Límite de peticiones | ✘ |
| Preguntarle al profesor si le parece bien Tailscale Funnel | ✘ |

`universidad_avanzada` solo vive en el contenedor `practica51-postgres`; no hay que borrarlo. El respaldo está en `sql/practica9-12/universidad/`.
