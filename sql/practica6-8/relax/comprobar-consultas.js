#!/usr/bin/env node
// =====================================================================
//  comprobar-consultas.js — Corre cada consulta del 2.2 en RelaX y en
//  PostgreSQL y comprueba que devuelvan las mismas filas
//  Prácticas 6, 7 y 8 · Ejercicio 2.2 · Bases de Datos (3CV4)
//
//      npm install -g playwright && npx playwright install chromium   # una vez
//      PSQL="docker exec -i practica1-postgres psql -U pg-practica1 -d comandas_p68" \
//      NODE_PATH="$(npm root -g)" sql/practica6-8/relax/comprobar-consultas.js [01 02 …]
//
//  Necesita red para abrir RelaX. Por cada consulta de
//  sql/practica6-8/consultas/NN-*.sql:
//    1. toma de las líneas con sangría del \echo la expresión en álgebra;
//    2. la corre en RelaX con el grupo de grupo.txt y guarda la captura
//       del árbol y la última página del resultado en
//       evidencias/practica6-8/2.2-NN-relax.png;
//    3. corre el SQL del mismo archivo con psql;
//    4. compara las filas sin importar el orden (RelaX no ordena).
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

// Por omisión corre las 13 consultas del equipo. Para otro directorio:
//   CONSULTAS=sql/practica6-8/integrantes/adrian \
//   EVIDENCIAS=evidencias/practica6-8/integrantes/adrian PREFIJO= …
const CONSULTAS = process.env.CONSULTAS
  ? path.resolve(process.env.CONSULTAS) : path.resolve(__dirname, '..', 'consultas');
const EVIDENCIAS = process.env.EVIDENCIAS
  ? path.resolve(process.env.EVIDENCIAS) : path.resolve(__dirname, '..', '..', '..', 'evidencias', 'practica6-8');
const PREFIJO = process.env.PREFIJO !== undefined ? process.env.PREFIJO : '2.2-';
const GRUPO = fs.readFileSync(path.join(__dirname, 'grupo.txt'), 'utf8');
const PSQL = (process.env.PSQL || 'psql').split(/\s+/);
const RELAX = 'https://dbis-uibk.github.io/relax/calc/local/uibk/local/0';

const filtro = process.argv.slice(2);
const archivos = fs.readdirSync(CONSULTAS)
  .filter((f) => /^\d\d-.*\.sql$/.test(f))
  .filter((f) => filtro.length === 0 || filtro.includes(f.slice(0, 2)))
  .sort();

function leer(archivo) {
  const texto = fs.readFileSync(path.join(CONSULTAS, archivo), 'utf8');
  const lineas = texto.split('\n');
  const desdeEcho = (l) => l.replace(/^\\echo '(.*)'$/, '$1').replace(/''/g, "'");
  const pregunta = desdeEcho(lineas.find((l) => l.startsWith("\\echo '== ")) || '').replace(/^== /, '');
  const algebra = lineas.filter((l) => l.startsWith("\\echo '   ")).map((l) => desdeEcho(l).trim()).join('\n');
  const sql = lineas.filter((l) => !l.startsWith('\\')).join('\n');
  return { pregunta, algebra, sql };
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

function filasDePostgres(sql) {
  const salida = execFileSync(PSQL[0], [...PSQL.slice(1), '-X', '-q', '-At', '-F', '\t', '-v', 'ON_ERROR_STOP=1'],
    { input: sql, encoding: 'utf8' });
  return salida.split('\n').filter((l) => l !== '').map((l) => l.split('\t').map(normalizar).join(' | '));
}

const visible = (selector) => `[...document.querySelectorAll('${selector}')].filter((e) => e.offsetParent)`;

(async () => {
  const navegador = await chromium.launch();
  const pagina = await navegador.newPage({ viewport: { width: 1800, height: 3200 } });
  await pagina.goto(RELAX, { waitUntil: 'networkidle', timeout: 60000 });
  // La calculadora ocupa media página junto a la lista de relaciones; se
  // oculta la lista y se ensancha la calculadora para que las tablas de
  // muchas columnas quepan completas en la captura.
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
  await pagina.getByText('Relational Algebra').first().click();
  await pagina.waitForTimeout(800);

  let fallas = 0;
  for (const archivo of archivos) {
    const nn = archivo.slice(0, 2);
    const { pregunta, algebra, sql } = leer(archivo);

    await pagina.evaluate(`${visible('.CodeMirror')}[0].CodeMirror.setValue(${JSON.stringify(algebra)})`);
    await pagina.getByText('execute query').first().click();
    await pagina.waitForTimeout(2000);

    // RelaX enseña el resultado de 10 en 10 filas: se lee la página que
    // está a la vista y se avanza con el botón del número siguiente
    // («Next» se desactiva una página antes de la última).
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
    console.log(algebra.split('\n').map((l) => `   ${l}`).join('\n'));
    if (resultado.error && !resultado.filas) {
      console.log(`   RelaX marcó un error:\n${resultado.error}\n`);
      fallas++;
      continue;
    }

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

    // Captura: desde el editor hasta el final de la tabla. Si el resultado
    // tiene varias páginas queda la última, donde suelen estar los nulos.
    const recorte = await pagina.evaluate(() => {
      const editor = [...document.querySelectorAll('.CodeMirror')].filter((e) => e.offsetParent)[0].getBoundingClientRect();
      // La tabla con su paginación, para que se vea en qué página está.
      const tabla = [...document.querySelectorAll('table')].filter((t) => t.offsetParent && t.querySelector('thead')).pop().parentElement.getBoundingClientRect();
      const y = window.scrollY;
      return { x: editor.left - 12, y: editor.top + y - 12, width: editor.width + 24, height: tabla.bottom - editor.top + 24 };
    });
    await pagina.screenshot({ path: path.join(EVIDENCIAS, `${PREFIJO}${nn}-relax.png`), fullPage: true, clip: recorte });

    const deRelax = resultado.filas.map((f) => f.map(normalizar).join(' | ')).sort();
    const dePostgres = filasDePostgres(sql).sort();
    const iguales = deRelax.length === dePostgres.length && deRelax.every((f, i) => f === dePostgres[i]);
    if (!iguales) fallas++;

    console.log(`   RelaX: ${deRelax.length} filas${paginas > 1 ? ` (${paginas} páginas)` : ''} · PostgreSQL: ${dePostgres.length} filas · ${iguales ? 'mismas filas' : 'NO COINCIDEN'}`);
    console.log(`   columnas en RelaX: ${resultado.columnas.join(', ')}`);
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
