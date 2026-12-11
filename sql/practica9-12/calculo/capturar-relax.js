#!/usr/bin/env node
// =====================================================================
//  capturar-relax.js — Corre cada consulta de cálculo de tuplas en la
//  pestaña TRC de RelaX, guarda la captura y compara con PostgreSQL
//  Prácticas 9, 10, 11 y 12 · Ejercicios 1.1 y 1.3 · Bases de Datos (3CV4)
//
//      npm install -g playwright && npx playwright install chromium   # una vez
//      PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_p68" \
//      NODE_PATH="$(npm root -g)" sql/practica9-12/calculo/capturar-relax.js [01 02 …]
//
//  Es el mismo método de sql/practica6-8/relax/comprobar-consultas.js,
//  pero en la pestaña TRC. Por cada sql/practica9-12/calculo/NN-*.sql:
//    1. toma la expresión de la línea del \echo que empieza con «{»;
//    2. la corre en RelaX con el grupo de 6-8 (grupo.txt) y guarda la
//       captura del editor y del resultado en
//       evidencias/practica9-12/relax/1.1-cN.png (la 06 en 1.3-tuplas.png);
//    3. corre el SQL del archivo con psql sobre el esquema relax;
//    4. compara las filas sin importar el orden ni los repetidos (la 06
//       trae la misma división tres veces).
//  Termina con código 1 si alguna consulta no coincide.
// =====================================================================
'use strict';
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

let chromium;
try {
  ({ chromium } = require('playwright'));
} catch {
  console.error('Falta Playwright: npm i -g playwright && npx playwright install chromium');
  process.exit(2);
}

const CALCULO = __dirname;
const RAIZ = path.resolve(__dirname, '..', '..', '..');
const EVIDENCIAS = path.join(RAIZ, 'evidencias', 'practica9-12', 'relax');
const GRUPO = fs.readFileSync(path.join(RAIZ, 'sql', 'practica6-8', 'relax', 'grupo.txt'), 'utf8');
const PSQL = (process.env.PSQL || 'psql').split(/\s+/);
const RELAX = 'https://dbis-uibk.github.io/relax/calc/local/uibk/local/0';

const filtro = process.argv.slice(2);
const archivos = fs.readdirSync(CALCULO)
  .filter((f) => /^\d\d-.*\.sql$/.test(f))
  .filter((f) => filtro.length === 0 || filtro.includes(f.slice(0, 2)))
  .sort();

function leer(archivo) {
  const texto = fs.readFileSync(path.join(CALCULO, archivo), 'utf8');
  const lineas = texto.split('\n');
  const desdeEcho = (l) => l.replace(/^\\echo '(.*)'$/, '$1').replace(/''/g, "'");
  const pregunta = desdeEcho(lineas.find((l) => l.startsWith("\\echo '== ")) || '').replace(/^== /, '');
  const trc = desdeEcho(lineas.find((l) => l.startsWith("\\echo '   {")) || '').trim();
  return { pregunta, trc };
}

function captura(nn) {
  return nn === '06' ? '1.3-tuplas.png' : `1.1-c${Number(nn)}.png`;
}

// Mismo texto para los dos lados: números sin ceros de sobra, nulos como
// «null» y cadenas sin comillas.
function normalizar(valor) {
  let v = String(valor).trim();
  if (/^'.*'$/.test(v)) v = v.slice(1, -1);
  if (v === '' || v.toLowerCase() === 'null') return 'null';
  if (/^-?\d+(\.\d+)?$/.test(v)) return String(Number(v));
  return v;
}

function filasDePostgres(archivo) {
  // Sin las líneas de psql (\echo), solo el SET y los SELECT.
  const sql = fs.readFileSync(path.join(CALCULO, archivo), 'utf8')
    .split('\n').filter((l) => !l.startsWith('\\')).join('\n');
  const salida = execFileSync(PSQL[0], [...PSQL.slice(1), '-X', '-q', '-At', '-F', '\t', '-v', 'ON_ERROR_STOP=1'],
    { input: sql, encoding: 'utf8' });
  return salida.split('\n').filter((l) => l !== '').map((l) => l.split('\t').map(normalizar).join(' | '));
}

const unicas = (filas) => [...new Set(filas)].sort();
const visible = (selector) => `[...document.querySelectorAll('${selector}')].filter((e) => e.offsetParent)`;

(async () => {
  fs.mkdirSync(EVIDENCIAS, { recursive: true });
  const navegador = await chromium.launch();
  const pagina = await navegador.newPage({ viewport: { width: 1800, height: 3200 } });
  await pagina.goto(RELAX, { waitUntil: 'networkidle', timeout: 60000 });
  // Se oculta la lista de relaciones y se ensancha la calculadora para
  // que la expresión, que es larga, quepa completa en el editor.
  await pagina.addStyleTag({ content: `
    .calculator > .row > :not(.calculator-container) { display: none !important; }
    .calculator-container { flex: 0 0 70% !important; max-width: 70% !important; margin: 0 auto; }` });
  await pagina.waitForTimeout(1500);

  // El grupo se carga una sola vez en el Group Editor.
  await pagina.getByText('Group Editor').first().click();
  await pagina.waitForTimeout(800);
  await pagina.evaluate(`${visible('.CodeMirror')}[0].CodeMirror.setValue(${JSON.stringify(GRUPO)})`);
  await pagina.getByText('preview', { exact: true }).first().click();
  await pagina.waitForTimeout(1500);
  await pagina.getByText('use Group in editor').first().click();
  await pagina.waitForTimeout(2000);
  await pagina.getByText('TRC', { exact: true }).first().click();
  await pagina.waitForTimeout(800);

  let fallas = 0;
  for (const archivo of archivos) {
    const nn = archivo.slice(0, 2);
    const { pregunta, trc } = leer(archivo);

    await pagina.evaluate(`${visible('.CodeMirror')}[0].CodeMirror.setValue(${JSON.stringify(trc)})`);
    await pagina.getByText('execute query').filter({ visible: true }).first().click();
    await pagina.waitForTimeout(2000);
    // El árbol de la división es más ancho que la calculadora: «Zoom to
    // fit» lo encoge para que se vea completo en la captura.
    const ajustar = pagina.locator('button.center-view').filter({ visible: true }).first();
    if (await ajustar.isEnabled()) await ajustar.click();
    await pagina.waitForTimeout(800);

    // RelaX enseña el resultado de 10 en 10 filas: se lee la página a la
    // vista y se avanza con el botón del número siguiente.
    const leerPagina = () => pagina.evaluate(() => {
      const error = [...document.querySelectorAll('.alert-danger')].filter((e) => e.offsetParent).map((e) => e.innerText).join('\n');
      const tabla = [...document.querySelectorAll('table')].filter((t) => t.offsetParent && t.querySelector('thead')).pop();
      if (!tabla) return { error: error || 'sin tabla de resultado' };
      const columnas = [...tabla.querySelectorAll('thead th')].map((c) => c.innerText.trim());
      const filas = [...tabla.querySelectorAll('tbody tr')].map((r) => [...r.querySelectorAll('td')].map((c) => c.innerText));
      const activa = Number(tabla.parentElement.querySelector('li.active button')?.innerText || 1);
      const hayMas = [...tabla.parentElement.querySelectorAll('button.page-link')].some((b) => b.innerText.trim() === String(activa + 1));
      return { error, columnas, filas, hayMas };
    });
    const resultado = await leerPagina();

    console.log(`== ${pregunta}`);
    console.log(`   ${trc}`);
    if (resultado.error && !resultado.filas) {
      console.log(`   RelaX marcó un error:\n${resultado.error}\n`);
      fallas++;
      continue;
    }

    // La captura es de la primera página, antes de avanzar.
    const recorte = await pagina.evaluate(() => {
      const editor = [...document.querySelectorAll('.CodeMirror')].filter((e) => e.offsetParent)[0].getBoundingClientRect();
      const tabla = [...document.querySelectorAll('table')].filter((t) => t.offsetParent && t.querySelector('thead')).pop().parentElement.getBoundingClientRect();
      const y = window.scrollY;
      return { x: editor.left - 12, y: editor.top + y - 12, width: editor.width + 24, height: tabla.bottom - editor.top + 24 };
    });
    await pagina.screenshot({ path: path.join(EVIDENCIAS, captura(nn)), fullPage: true, clip: recorte });

    let paginas = 1;
    for (let actual = resultado; actual.hayMas; paginas++) {
      await pagina.evaluate(() => {
        const tabla = [...document.querySelectorAll('table')].filter((t) => t.offsetParent && t.querySelector('thead')).pop();
        const activa = Number(tabla.parentElement.querySelector('li.active button')?.innerText || 1);
        [...tabla.parentElement.querySelectorAll('button.page-link')].find((b) => b.innerText.trim() === String(activa + 1)).click();
      });
      await pagina.waitForTimeout(300);
      actual = await leerPagina();
      resultado.filas.push(...actual.filas);
    }

    const deRelax = unicas(resultado.filas.map((f) => f.map(normalizar).join(' | ')));
    const dePostgres = unicas(filasDePostgres(archivo));
    const iguales = deRelax.length === dePostgres.length && deRelax.every((f, i) => f === dePostgres[i]);
    if (!iguales) fallas++;

    console.log(`   RelaX: ${deRelax.length} filas${paginas > 1 ? ` (${paginas} páginas)` : ''} · PostgreSQL: ${dePostgres.length} filas · ${iguales ? 'mismas filas' : 'NO COINCIDEN'}`);
    console.log(`   columnas en RelaX: ${resultado.columnas.join(', ')}`);
    console.log(`   captura: evidencias/practica9-12/relax/${captura(nn)}`);
    if (!iguales) {
      console.log('   solo en RelaX:', deRelax.filter((f) => !dePostgres.includes(f)));
      console.log('   solo en PostgreSQL:', dePostgres.filter((f) => !deRelax.includes(f)));
    }
    console.log('');
  }

  await navegador.close();
  console.log(fallas === 0 ? `${archivos.length} consultas: RelaX y PostgreSQL devuelven las mismas filas.`
    : `${fallas} de ${archivos.length} consultas no coinciden.`);
  process.exit(fallas === 0 ? 0 : 1);
})();
