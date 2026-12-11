#!/usr/bin/env bash
# =====================================================================
#  construir.sh — Genera los PDF de investigación de la Práctica 1
#
#      docs/LaTeX/Practica1/construir.sh
#
#  Toma los documentos Markdown de docs/practica1/, los convierte con pandoc
#  y los compila con la misma configuración y portada del reporte en LaTeX.
#  Deja en docs/practica1/:
#    investigación-bases-de-datos.pdf   Introducción (sin el estado del arte) y marco teórico
#    estado-del-arte.pdf                 El estado del arte con sus referencias
#    caso-de-estudio.pdf                 Caso de estudio y entrevista con el cliente
#  Necesita pandoc, latexmk y pdflatex.
# =====================================================================
set -euo pipefail

LATEX="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCS="$LATEX/../practica1"
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT
# El Markdown y el LaTeX intermedios van en la carpeta temporal; TEXINPUTS
# le dice a pdflatex que también busque ahí.
GEN="$BUILD"
export TEXINPUTS="$BUILD:"

# Arma el Markdown de cada PDF: corta las secciones que van en cada uno y
# convierte los enlaces relativos a otros documentos en enlaces a GitHub.
python3 - "$DOCS" "$GEN" <<'PY'
import re, sys
from pathlib import Path
docs, gen = Path(sys.argv[1]), Path(sys.argv[2])
REPO = 'https://github.com/Actronix09/BD-Sistema-de-Comandas/blob/main/'

def leer(nombre):
    texto = (docs / nombre).read_text(encoding='utf-8')
    texto = re.sub(r'^---\s*$', '', texto, flags=re.M)          # líneas horizontales
    def enlace(m):
        destino = m.group(2)
        if destino.startswith(('http', '#', 'mailto')) or re.search(r'\.(png|jpg|svg)$', destino.split('#')[0]):
            return m.group(0)
        ruta = (Path('docs/practica1') / destino).as_posix()
        partes = []
        for p in ruta.split('/'):
            if p == '..' and partes: partes.pop()
            elif p not in ('.', ''): partes.append(p)
        return f'{m.group(1)}({REPO}{"/".join(partes)})'
    return re.sub(r'(\[[^\]]*\])\(<?([^)>]*)>?\)', enlace, texto)

def seccion(texto, titulo):
    """Devuelve (la sección ## titulo con sus subsecciones, el resto)."""
    m = re.search(rf'^## {re.escape(titulo)}\s*$', texto, flags=re.M)
    fin = re.search(r'^## ', texto[m.end():], flags=re.M)
    corte = m.end() + fin.start() if fin else len(texto)
    return texto[m.start():corte], texto[:m.start()] + texto[corte:]

intro = leer('Introduccion.md')
estado, intro_sin_estado = seccion(intro, 'Estado del arte')
referencias, _ = seccion(intro, 'Referencias')

(gen / 'investigacion.md').write_text(intro_sin_estado + '\n\n' + leer('MarcoTeorico.md'), encoding='utf-8')
(gen / 'estado-del-arte.md').write_text('# Estado del arte\n\n' + estado.split('\n', 1)[1] + '\n\n' + referencias, encoding='utf-8')
(gen / 'caso-de-estudio.md').write_text(leer('CasoDeEstudio.md') + '\n\n' + leer('Entrevista.md'), encoding='utf-8')
PY

cd "$LATEX"
for doc in investigacion estado-del-arte caso-de-estudio; do
    pandoc -f markdown -t latex --wrap=preserve "$GEN/$doc.md" -o "$GEN/$doc-contenido.tex"
    latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir="$BUILD" "Practica1/$doc.tex" > "$BUILD/$doc.log.txt" 2>&1 \
        || { grep -h -A6 '^!' "$BUILD/$doc.log" 2>/dev/null | head -20; echo "Falló $doc" >&2; exit 1; }
done
cp "$BUILD/investigacion.pdf"   "$DOCS/investigación-bases-de-datos.pdf"
cp "$BUILD/estado-del-arte.pdf" "$DOCS/estado-del-arte.pdf"
cp "$BUILD/caso-de-estudio.pdf" "$DOCS/caso-de-estudio.pdf"
echo "PDF listos en docs/practica1/"
