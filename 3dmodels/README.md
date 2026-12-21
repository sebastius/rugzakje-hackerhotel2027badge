# 3D models

`ESP32-C6-MINI-1.STEP`: from Espressif's KiCad library,
https://github.com/espressif/kicad-libraries
(`3dmodels/espressif.3dshapes/ESP32-C6-MINI-1.STEP`, V1 2023-07-11).
License: CC-BY-SA 4.0 with the KiCad library exception (designs that use
it are not Adapted Material).

KiCad 10's own library has the footprint `RF_Module:ESP32-C6-MINI-1` but
not its STEP. Espressif's footprint origin lies 2.7 mm lower than KiCad's,
so U1 uses offset (-6.55, -5.6, 0.5) instead of Espressif's (-6.55, -8.3, 0.5).
