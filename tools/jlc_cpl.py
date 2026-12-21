#!/usr/bin/env python3
"""Turn a KiCad position file (kicad-cli pcb export pos --format csv --units mm) into a JLCPCB CPL.

Only parts that are in the BOM go in: test points and solder jumpers stay out.
Some JLC part models have another origin or orientation than the KiCad footprint: CORR fixes those,
keyed by LCSC number, as checked in the JLC assembly preview.
usage: jlc_cpl.py <pos.csv> <bom.csv> <cpl.csv>
"""
import csv
import math
import sys

# rot:  extra rotation in degrees, counter-clockwise seen from the top (JLC convention);
#       -90 = a quarter turn clockwise
# back: shift in mm along the part's own axis, towards its rear (for the USB-C: away from the
#       plug opening, the footprint's -Y)
CORR = {
    'C51118': {'rot': -90},     # AP2112K-3.3 (U2): JLC model is a quarter turn off
    'C165948': {'back': 1.5},   # HRO TYPE-C-31-M-12 (J2): JLC model sat 1.5 mm too far forward (measured in the preview)
}

pos_file, bom_file, out_file = sys.argv[1:4]

lcsc = {}
with open(bom_file, newline='') as f:
    for row in csv.DictReader(f):
        for r in row['Designator'].split(','):
            if r.strip():
                lcsc[r.strip()] = row.get('LCSC Part #', '')

with open(pos_file, newline='') as f, open(out_file, 'w', newline='') as o:
    w = csv.writer(o)
    w.writerow(['Designator', 'Mid X', 'Mid Y', 'Layer', 'Rotation'])
    n = 0
    for row in csv.DictReader(f):
        ref = row['Ref']
        if ref not in lcsc:
            continue
        x, y, rot = float(row['PosX']), float(row['PosY']), float(row['Rot'])
        bottom = row['Side'].lower() != 'top'
        c = CORR.get(lcsc[ref], {})
        if c.get('back'):
            # the footprint's -Y (KiCad, y down) is "up" in the y-up frame of the position file;
            # turn it by the part's rotation (mirrored in X on the bottom side)
            t = math.radians(rot)
            dx, dy = -math.sin(t) * c['back'], math.cos(t) * c['back']
            x += -dx if bottom else dx
            y += dy
        rot += c.get('rot', 0) * (-1 if bottom else 1)
        w.writerow([ref, f"{x:.4f}mm", f"{y:.4f}mm", 'Bottom' if bottom else 'Top', f"{rot % 360:g}"])
        n += 1
print(f'{out_file}: {n} parts')
