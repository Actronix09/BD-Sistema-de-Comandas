# Evidencias de la entrega final · Sistema de Comandas

Capturas del proyecto propio para el portafolio del tercer parcial, ordenadas por parcial. Cada una lleva abajo lo que comprueba. Todas se tomaron el 12-Diciembre-2026 sobre las páginas publicadas, con las cuentas de prueba de la demo. Ninguna muestra contraseñas de la base, cadenas de conexión ni tokens.

## Primer parcial · diseño

| | Captura | Qué comprueba |
| :-: | :-- | :-- |
| 1 | [`01-er.png`](<parcial1/01-er.png>) | El diagrama entidad-relación de la Práctica 1, abierto desde su URL pública en el repositorio |
| 2 | [`02-eer.png`](<parcial1/02-eer.png>) | El modelo entidad-relación extendido en notación de Chen, tal como lo publica la landing |
| 3 | [`03-relacional.png`](<parcial1/03-relacional.png>) | El diagrama relacional publicado en la landing, con las migraciones 001 a 008: 20 tablas, 27 claves foráneas en pata de gallo y la especialización disjunta y total de Usuario (tomada el 13-Diciembre-2026) |
| 4 | [`04-landing-bd.png`](<parcial1/04-landing-bd.png>) | La landing del proyecto en su URL pública: nombre, problema e integrantes |
| 5 | [`05-landing-demo.png`](<parcial1/05-landing-demo.png>) | La página pública del sistema de comandas: la app conectada a `lilyth.tail2ed638.ts.net`, con el evento en curso que leyó de la base |

## Segundo parcial · aplicación conectada

Se registró una cuenta y una comanda de prueba desde la página pública. El navegador llegó al servidor por la ruta de Internet: GitHub Pages → Tailscale Funnel (`209.177.145.137`) → lilyth.

| | Captura | Qué comprueba |
| :-: | :-- | :-- |
| 1 | [`01-pagina-publica.png`](<parcial2/01-pagina-publica.png>) | La página pública al abrirla, ya conectada al servidor |
| 2a | [`02a-registro-confirmar.png`](<parcial2/02a-registro-confirmar.png>) | El flujo de registro: el Mesero Demo 1 abrió la cuenta «Prueba entrega final» (folio 231-1-8) en la mesa 1 y confirma un taco |
| 2b | [`02b-registro-guardado.png`](<parcial2/02b-registro-guardado.png>) | El registro terminado: la comanda aparece en «Mis órdenes» como pendiente, a las 23:48 |
| 3 | [`03-conexion-backend-bd.png`](<parcial2/03-conexion-backend-bd.png>) ([texto](<parcial2/03-conexion-backend-bd.txt>)) | La conexión del backend con la base: el Funnel apunta al puerto 9000, los contenedores están arriba, PostgreSQL tiene abierta la sesión de `app_comandas` desde el servidor (10.89.0.20) y la bitácora del servidor registra `OP_CREAR_CUENTA` y `OP_CREAR_PEDIDO` |
| 4 | [`04-select-registro.png`](<parcial2/04-select-registro.png>) ([texto](<parcial2/04-select-registro.txt>)) | El `SELECT` por la misma clave: la comanda `id_comanda = 37529` y su cuenta `(numero_evento, secuencial) = (231, 8)` están guardadas en la base |

El diagrama de arquitectura va aparte. Está hecho con Mermaid: la fuente editable es [`modelo/diagrama-arquitectura.mmd`](<../../modelo/diagrama-arquitectura.mmd>) y las vistas son [`.svg`](<../../modelo/diagrama-arquitectura.svg>) y [`.png`](<../../modelo/diagrama-arquitectura.png>).
