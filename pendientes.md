# Pendientes del proyecto

**Actualizado:** 11-Diciembre-2026, en la noche: proyecto cerrado. Solo falta fusionar `cierre-final` aquí y `cierre-pendientes` en fuentes alternas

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
| Demo en lilyth | ✔ | Adrian | Al día hasta la Práctica 12: migraciones 001 a 100 y el servidor cobra con `CALL registrar_pago`. Probada desde el celular con datos móviles |
| Proyecto asignado · Prácticas 4 y 5 | ✔ | Los dos | 1.7.1 a 2.5 en `integridad-almacen.md`; el 1.7.1 y el 1.7.2 están en la rama `cierre-pendientes` de fuentes alternas, por fusionar |
| Proyecto asignado · Prácticas 6, 7 y 8 | ✔ | Los dos | Fusionado en el `main` de fuentes alternas (#3); prueba en un clon limpio de Adrian en el commit `06598a1` |
| Proyecto asignado · Prácticas 9 a 12 | ✔ | Samy | El 3.4, que es lo único que pide el enunciado sobre el proyecto asignado (#4) |
| Exposición final | ✔ | Los dos | Al final no hubo presentación; la presentación quedó en `docs/exposicion/` |

---

## Proyecto asignado: fuentes alternas

### Prácticas 4 y 5 (`sismos-usgs/practicas-6-8/integridad-almacen.md`)

| Ejercicio | Estado | Qué hay |
| :-- | :--: | :-- |
| 1.7.1 Carga repetible, todo o nada, con conteos y `COPY` | ✔ | Sección 1.7.1: los seis requisitos del 1.4, `COPY` unas 12 veces más rápido que un `INSERT` por renglón y la prueba de todo o nada |
| 1.7.2 Comparar lo cargado contra el artículo | ✔ | Sección 1.7.2: coincide en más de 300,000 sismos desde 1900; no se reproducen los 47 sismos ni los 5.5 millones de afectados de Jalisco 2017, y 74,927 fechas están un día antes |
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
| Cálculo relacional (extra) | ✔ | `calculo.md` con cinco consultas; el enunciado no lo pide sobre el proyecto asignado |
| 3.4 Tres consultas analíticas con función de ventana | ✔ | `analiticas.md`, `consultas/analiticas.sql` y su evidencia |

---

`universidad_avanzada` solo vive en el contenedor `practica51-postgres`; no hay que borrarlo. El respaldo está en `sql/practica9-12/universidad/`.
