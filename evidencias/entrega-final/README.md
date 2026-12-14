# Evidencias de la entrega final · Sistema de Comandas

Capturas del proyecto propio para el portafolio del tercer parcial, ordenadas por parcial. Abajo de cada una dice lo que comprueba; al picarle se abre en tamaño completo. Las de páginas web se tomaron en Zen, con un perfil limpio. Se tomaron entre el 11 y el 13 de diciembre de 2026 sobre las páginas publicadas y la base de la demo en lilyth, con las cuentas de prueba. Ninguna muestra contraseñas de la base, cadenas de conexión ni tokens.

| | Dónde |
| :-- | :-- |
| **Landing del proyecto** | <https://actronix09.github.io/BD-Sistema-de-Comandas/> |
| **Demo en línea** | <https://actronix09.github.io/Sistema-de-Comandas/> |
| **Código de la aplicación** | [Actronix09/Sistema-de-Comandas](https://github.com/Actronix09/Sistema-de-Comandas) |

- [Primer parcial · diseño](#primer-parcial--diseño)
- [Segundo parcial · aplicación conectada](#segundo-parcial--aplicación-conectada)
- [Tercer parcial · versión final funcionando](#tercer-parcial--versión-final-funcionando)

Las evidencias del **proyecto asignado** (Sismos y fuentes alternas) están en su propia galería: [`asignado/`](<asignado/README.md>).

---

## Primer parcial · diseño

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial1/01-er.png"><img src="parcial1/01-er.png" alt="Diagrama entidad-relación"></a>
      <p><b>1 · Modelo entidad-relación</b><br>
      <sub>El diagrama de la Práctica 1, abierto en Zen desde su URL pública en el repositorio.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial1/02-eer.png"><img src="parcial1/02-eer.png" alt="Modelo entidad-relación extendido"></a>
      <p><b>2 · Modelo entidad-relación extendido</b><br>
      <sub>En notación de Chen, abierto en el visor de tamaño completo de la landing.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial1/03-relacional.png"><img src="parcial1/03-relacional.png" alt="Diagrama relacional"></a>
      <p><b>3 · Modelo relacional</b><br>
      <sub>En el visor de la landing (al 67 % para que quepa completo), con las migraciones 001 a 008: 20 tablas, 27 claves foráneas en pata de gallo y la especialización disjunta y total de Usuario. En tamaño completo: <a href="../../modelo/diagrama-relacional.png"><code>modelo/diagrama-relacional.png</code></a>.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial1/04-landing-bd.png"><img src="parcial1/04-landing-bd.png" alt="Landing del proyecto"></a>
      <p><b>4 · Landing en su URL pública</b><br>
      <sub>El nombre del proyecto, el problema y los integrantes.</sub></p>
      <a href="parcial1/05-landing-demo.png"><img src="parcial1/05-landing-demo.png" alt="Página de la demo"></a>
      <p><b>5 · Página del sistema de comandas</b><br>
      <sub>La app conectada a <code>lilyth.tail2ed638.ts.net</code>, con el evento en curso que leyó de la base.</sub></p>
    </td>
  </tr>
</table>

---

## Segundo parcial · aplicación conectada

Se registró una cuenta y una comanda de prueba desde la página pública, en Zen, el 13-Diciembre-2026 a la 1:47. La página se descarga de GitHub Pages y habla con el servidor de lilyth por el WebSocket del Funnel de Tailscale.

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial2/01-pagina-publica.png"><img src="parcial2/01-pagina-publica.png" alt="Página pública al abrirla"></a>
      <p><b>1 · La página pública al abrirla</b><br>
      <sub>Ya conectada al servidor, con las cuentas de prueba.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial2/02a-registro-confirmar.png"><img src="parcial2/02a-registro-confirmar.png" alt="Confirmar la orden"></a>
      <p><b>2a · El flujo de registro</b><br>
      <sub>El Mesero Demo 1 abrió la cuenta «Prueba desde explorador» (folio 231-1-9) en la mesa 1 y confirma un taco.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial2/02b-registro-guardado.png"><img src="parcial2/02b-registro-guardado.png" alt="Registro guardado"></a>
      <p><b>2b · El registro terminado</b><br>
      <sub>La comanda aparece en «Mis órdenes» como pendiente, a la 1:47.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial2/03-conexion-backend-bd.png"><img src="parcial2/03-conexion-backend-bd.png" alt="Conexión del backend con la base"></a>
      <p><b>3 · La conexión del backend con la base</b> · <a href="parcial2/03-conexion-backend-bd.txt">texto</a><br>
      <sub>El Funnel apunta al puerto 9000, los contenedores están arriba, PostgreSQL tiene abierta la sesión de <code>app_comandas</code> desde el servidor (10.89.0.20) y la bitácora del servidor registra <code>OP_CREAR_CUENTA</code> y <code>OP_CREAR_PEDIDO</code>.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial2/04-select-registro.png"><img src="parcial2/04-select-registro.png" alt="SELECT del registro"></a>
      <p><b>4 · El <code>SELECT</code> por la misma clave</b> · <a href="parcial2/04-select-registro.txt">texto</a><br>
      <sub>La comanda <code>id_comanda = 37530</code> y su cuenta <code>(numero_evento, secuencial) = (231, 9)</code> están guardadas en la base.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial2/05-restricciones.png"><img src="parcial2/05-restricciones.png" alt="Restricciones de la base"></a>
      <p><b>5 · Las restricciones de la base</b> · <a href="parcial2/05-restricciones.txt">texto</a><br>
      <sub>Consultadas en <code>pg_constraint</code> de la base de la demo en lilyth (14-Diciembre-2026): las 20 tablas con su clave primaria, 27 claves foráneas, 4 <code>UNIQUE</code>, 46 <code>CHECK</code> y 14 disparadores. Abajo, las reglas <code>CHECK</code> de <code>comanda</code> y <code>pago</code>, como que una comanda cancelada siempre diga qué cajero la canceló o que la propina no pase del monto.</sub></p>
    </td>
  </tr>
</table>

### Diagrama de arquitectura

<a href="../../modelo/diagrama-arquitectura.png"><img src="../../modelo/diagrama-arquitectura.png" alt="Diagrama de arquitectura del despliegue"></a>

<sub>El despliegue que usamos, del navegador a PostgreSQL, con dónde corre cada componente y sus versiones. Está hecho con Mermaid: la fuente editable es <a href="../../modelo/diagrama-arquitectura.mmd"><code>diagrama-arquitectura.mmd</code></a> y también está en <a href="../../modelo/diagrama-arquitectura.svg">SVG</a>.</sub>

---

## Tercer parcial · versión final funcionando

Seis capturas de la versión final. Las cinco primeras se tomaron el 11-Diciembre-2026, la noche de la exposición, y la de las tablas el 14-Diciembre-2026. Las de la app son de la demo pública y las de la base son consultas a la base de la demo en lilyth.

<table>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial3/01-acceso-publico.png"><img src="parcial3/01-acceso-publico.png" alt="Acceso público"></a>
      <p><b>1 · Acceso público</b><br>
      <sub>Cualquiera abre la app en el navegador, ve el evento en curso que viene de la base y entra con una cuenta de prueba.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial3/02-operacion-principal-cocina.png"><img src="parcial3/02-operacion-principal-cocina.png" alt="Cocina con las comandas"></a>
      <p><b>2 · Operación principal</b><br>
      <sub>La cocina recibe las comandas que levantaron los meseros, ordenadas en pendientes, en preparación y listas.</sub></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <a href="parcial3/03-datos-guardados.png"><img src="parcial3/03-datos-guardados.png" alt="Comandas guardadas en la base"></a>
      <p><b>3 · Datos guardados</b><br>
      <sub>Las comandas del evento en curso consultadas en PostgreSQL, con su folio, producto, estado, mesero y precio.</sub></p>
    </td>
    <td width="50%" valign="top">
      <a href="parcial3/04-otra-funcion-caja.png"><img src="parcial3/04-otra-funcion-caja.png" alt="Caja con las cuentas abiertas"></a>
      <p><b>4 · Otra función: la caja</b><br>
      <sub>Lista las cuentas abiertas con su saldo para cobrarlas.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial3/05-validacion-reglas.png"><img src="parcial3/05-validacion-reglas.png" alt="Disparadores y procedimientos"></a>
      <p><b>5 · Validación</b><br>
      <sub>Los disparadores que hacen cumplir las reglas del negocio en la base, y los procedimientos de pago y cierre de evento con quién puede ejecutarlos.</sub></p>
    </td>
  </tr>
  <tr>
    <td colspan="2" valign="top">
      <a href="parcial3/06-tablas.png"><img src="parcial3/06-tablas.png" alt="Tablas del sistema"></a>
      <p><b>6 · Las tablas del sistema</b> · <a href="parcial3/06-tablas.txt">texto</a><br>
      <sub>Las 20 tablas de la base de la demo en lilyth, con sus columnas, sus renglones contados con <code>count(*)</code> y su tamaño (14-Diciembre-2026). Los datos de la demo se reinician cada noche a las 3:30, así que los renglones cambian de un día a otro.</sub></p>
    </td>
  </tr>
</table>
