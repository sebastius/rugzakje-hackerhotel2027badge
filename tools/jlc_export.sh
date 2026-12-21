#!/bin/sh
# JLCPCB production files for the backpack: gerbers + drill (zip), BOM and CPL.
# Run from anywhere; writes to production/. Run again after every board change.
set -eu
cd "$(dirname "$0")/.."
PCB=backpack-c6.kicad_pcb
SCH=backpack-c6.kicad_sch
OUT=production
rm -rf "$OUT/gerber"
mkdir -p "$OUT/gerber"

# Gerbers (Protel extensions), zones refilled in the output only
kicad-cli pcb export gerbers --check-zones --subtract-soldermask \
    --layers F.Cu,B.Cu,F.Paste,B.Paste,F.Silkscreen,B.Silkscreen,F.Mask,B.Mask,Edge.Cuts \
    -o "$OUT/gerber/" "$PCB"
# Drill: Excellon, mm, PTH and NPTH in one file, oval holes as alternate drill mode
kicad-cli pcb export drill --format excellon --excellon-units mm \
    --generate-map --map-format gerberx2 -o "$OUT/gerber/" "$PCB"
rm -f "$OUT/backpack-c6-gerber.zip"
(cd "$OUT/gerber" && zip -q ../backpack-c6-gerber.zip ./*)

# BOM (JLC columns); symbols that are excluded from the BOM (JP1, TP*) are left out
kicad-cli sch export bom \
    --fields 'Value,Reference,Footprint,LCSC Part,${QUANTITY}' \
    --labels 'Comment,Designator,Footprint,LCSC Part #,Quantity' \
    --group-by 'Value,Footprint,LCSC Part' --ref-range-delimiter '' \
    --exclude-dnp -o "$OUT/backpack-c6-bom.csv" "$SCH"

# CPL
kicad-cli pcb export pos --format csv --units mm --side both \
    -o "$OUT/positions-kicad.csv" "$PCB"
python3 tools/jlc_cpl.py "$OUT/positions-kicad.csv" "$OUT/backpack-c6-bom.csv" "$OUT/backpack-c6-cpl.csv"
rm -f "$OUT/positions-kicad.csv"
ls -la "$OUT"
