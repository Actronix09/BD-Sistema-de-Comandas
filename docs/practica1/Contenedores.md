# Contenedores en Docker

---

Los contenedores son "recipientes" donde hay una o múltiples instancias instaladas; estos contenedores nos permiten compartir proyectos entre equipos evitando la incompatibilidad de sistemas, ya que los contenedores ya tienen las configuraciones necesarias para cada proyecto y estas pueden ser compartidas entre usuarios.

## Diferencias entre contenedor y maquina virtual

|Característica|Máquina Virtual|Contenedor|
|---|:---:|:---:|
|Velocidad de arranque|$~30s-2m$|$~50ms-2s$|
|Tamaño|$1GB-20+ GB$|$~5MB-200MB$|
|Tipo de aislamiento|A nivel de hardware|A nivel de sistema operativo|
|Comparte kernel con el host|✘|✔|
|Bajo consumo de recursos|✘|✔|
|Portabilidad entre entornos|✘|✔|
|Seguridad por separación total del hardware|✔|✘|
|Puede correr distintos SO en el host|✔|✘|
|Escalable|✘|✔|

## Imagen

Una imagen es una plantilla de solo lectura con instrucciones para crear un contenedor Docker. Suele partir de otra imagen base a la que se le agregan personalizaciones, y se construye mediante un Dockerfile (Docker, n.d.-b).

## Contenedor

Es un proceso aislado para cada componente de una aplicación, ejecutado a partir de una imagen. Es una instancia ejecutable de una imagen, definida tanto por la imagen como por las opciones de configuración que se le indiquen al crearlo o iniciarlo (Docker, n.d.-a).

## Volumen

Mecanismo de almacenamiento gestionado por Docker que vive fuera del ciclo de vida del contenedor, usado para persistir datos (bases de datos, archivos de usuario, etc.) que deben sobrevivir aunque el contenedor se elimine o recree (Docker, n.d.-c).

## Puerto publicado

Al lanzar un contenedor se puede exponer uno de sus puertos hacia la máquina host, creando un mapeo (por ejemplo -p 8080:80) que permite acceder desde fuera del contenedor a un servicio que corre dentro de él (Docker, n.d.-d).

## Respecto a un volumen

### ¿Por qué es indispensable?

Cuando un contenedor se ejecuta, Docker agrega sobre las capas de solo lectura de la imagen una capa de escritura propia del contenedor, y esa capa se elimina junto con él (Docker, n.d.-f). Sin un volumen, PostgreSQL guardaría sus archivos en un medio efímero. Lo usamos por cuatro razones:

- **Persistencia.** El volumen vive fuera del contenedor, así que los datos sobreviven a `docker rm`, a `docker compose down` y a la recreación del servicio (Docker, n.d.-c; Docker, n.d.-e). En `entorno/compose.yml` lo hace el volumen `pgdata`, montado en `/var/lib/postgresql/data`.
- **Actualizar la imagen sin perder datos.** Se puede pasar de `postgres:16.4-alpine` a una versión posterior y conservar la base. Es la recomendación para contenedores: guardar los datos fuera de ellos para que sigan disponibles cuando la nueva versión los reemplace (Souppaya et al., 2017).
- **Rendimiento.** Escribir en la capa del contenedor implica el sobrecosto del controlador de almacenamiento y de la copia en escritura (*copy-on-write*). La documentación señala que las cargas con escritura intensiva, como una base de datos, se ven afectadas y recomienda volúmenes (Docker, n.d.-h).
- **Operación.** El volumen puede listarse, inspeccionarse, respaldarse o montarse en varios contenedores a la vez (Docker, n.d.-c).

### ¿Qué ocurre si no se declara?

Depende de si la imagen declara con la instrucción `VOLUME` del Dockerfile un punto de montaje para volúmenes externos (Docker, n.d.-g).

- **Si la imagen no declara `VOLUME`:** los datos quedan en la capa de escritura y se pierden al eliminar o recrear el contenedor (Docker, n.d.-f). Cada `docker compose down` nos dejaría con una base vacía.
- **Si la declara (caso de PostgreSQL):** la imagen oficial incluye `VOLUME /var/lib/postgresql/data` (Docker Official Images, 2026), así que Docker crea un **volumen anónimo**, con nombre aleatorio. Los datos no se pierden de inmediato, pero el manejo se complica:
  - Cada contenedor nuevo crea el suyo y no se reutiliza (Docker, n.d.-c). Compose advierte que un volumen anónimo no se vuelve a montar en un `up` posterior y que, para datos persistentes, hay que usar montajes por ruta o volúmenes con nombre (Docker, n.d.-i).
  - Después de un `docker compose down` y un `docker compose up`, PostgreSQL inicializa de nuevo el directorio de datos y el contenido anterior queda huérfano ocupando espacio.
  - Ese volumen es difícil de identificar por su nombre y desaparece con un `docker volume prune`; con la opción `--rm`, se destruye al terminar el contenedor (Docker, n.d.-c).

Por eso declaramos el volumen con nombre: la persistencia queda explícita y reproducible. Ojo: `docker compose down -v` sí elimina los volúmenes con nombre de la sección `volumes`, así que solo lo usamos cuando queremos descartar los datos (Docker, n.d.-i).

## Referencias

- Docker. (n.d.-a). *What is a container?* Docker Docs. Recuperado el 16 de septiembre de 2026, de https://docs.docker.com/get-started/docker-concepts/the-basics/what-is-a-container/
- Docker. (n.d.-b). *Docker overview.* Docker Docs. Recuperado el 16 de septiembre de 2026, de https://docs.docker.com/get-started/overview/
- Docker. (n.d.-c). *Volumes.* Docker Docs. Recuperado el 16 de septiembre de 2026, de https://docs.docker.com/engine/storage/volumes/
- Docker. (n.d.-d). *Publishing and exposing ports.* Docker Docs. Recuperado el 16 de septiembre de 2026, de https://docs.docker.com/get-started/docker-concepts/running-containers/publishing-ports/
- Docker. (n.d.-e). *Persisting container data.* Docker Docs. Recuperado el 17 de septiembre de 2026, de https://docs.docker.com/get-started/docker-concepts/running-containers/persisting-container-data/
- Docker. (n.d.-f). *Storage.* Docker Docs. Recuperado el 17 de septiembre de 2026, de https://docs.docker.com/engine/storage/
- Docker. (n.d.-g). *Dockerfile reference.* Docker Docs. Recuperado el 17 de septiembre de 2026, de https://docs.docker.com/reference/dockerfile/
- Docker. (n.d.-h). *Storage drivers.* Docker Docs. Recuperado el 17 de septiembre de 2026, de https://docs.docker.com/engine/storage/drivers/
- Docker. (n.d.-i). *docker compose down.* Docker Docs. Recuperado el 17 de septiembre de 2026, de https://docs.docker.com/reference/cli/docker/compose/down/
- Docker Official Images. (2026). *postgres/16/bookworm/Dockerfile* [Código fuente]. GitHub. Recuperado el 17 de septiembre de 2026, de https://github.com/docker-library/postgres/blob/master/16/bookworm/Dockerfile
- Souppaya, M., Morello, J., & Scarfone, K. (2017). *Application container security guide* (NIST Special Publication 800-190). National Institute of Standards and Technology. https://doi.org/10.6028/NIST.SP.800-190
