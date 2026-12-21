#!/bin/sh
# Render the board into docs/ (transparent PNGs, white mask / black silk from the stackup).
set -e
cd "$(dirname "$0")/.."
B=backpack-c6.kicad_pcb
R="kicad-cli pcb render --use-board-stackup-colors --quality high --width 1600 --height 1200"
$R --side top    --zoom 0.9 -o docs/render-top.png    $B
$R --side bottom --zoom 0.9 -o docs/render-bottom.png $B
$R --side top    --rotate -40,0,25  --perspective --zoom 0.65 -o docs/render-iso.png        $B
$R --side bottom --rotate -40,0,-25 --perspective --zoom 0.65 -o docs/render-iso-bottom.png $B
for f in docs/render-*.png; do magick "$f" -trim +repage -bordercolor none -border 20 "$f"; done
