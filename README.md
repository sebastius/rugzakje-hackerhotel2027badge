# rugzakje-hackerhotel2027badge: ESP32-C6 backpack for the HH2027 badge

| Top | Bottom |
|---|---|
| ![top](docs/render-iso.png) | ![bottom](docs/render-iso-bottom.png) |
| ![top, flat](docs/render-top.png) | ![bottom, flat](docs/render-bottom.png) |

Renders: `kicad-cli pcb render --quality high --use-board-stackup-colors`
(see `tools/render.sh`).

An add-on board that plugs into header J3 on the back of the Hacker Hotel
2027 badge. It carries an ESP32-C6-MINI-1: WiFi (ESPHome) or Zigbee/Thread
(802.15.4), so Home Assistant can control the badge.

Status: routed (Freerouting, DRC clean), JLC export done. Not built yet.

## Badge J3

1 × 6, 1.27 mm, on the back of the badge, at 45° next to the CH643.
J3 is not fitted: solder a 1 × 6 male header (1.27 mm, THT) into it.

| J3 | Badge | Backpack net |
|---|---|---|
| 1 | RX, PB17 | B_RX |
| 2 | TX, PB16 | B_TX |
| 3 | SWIO, PC18 | B_SWIO |
| 4 | SWCK, PC19 | B_SWCK |
| 5 | VCC | VCC |
| 6 | GND | GND |

**VCC is not 3.3 V.** The badge has no regulator (BOM and schematic): VCC
is VBUS through D316, about 4.7 V on USB, or VBAT through Q1 (JSM2301S,
a P-MOSFET, not an LDO), 3.0 to 4.2 V on the battery. The CH643 runs on
VCC, so its pins switch at VCC level too.

## Circuit

- **Power path (VSYS)**: the LDO runs from VSYS. On the badge, VSYS is the
  badge VCC through Q3 (JSM2301S P-MOSFET, gate pulled down by R13). With
  USB in, VBUS feeds VSYS through D2 (1N5819WS) and turns Q3 off. So USB
  never reaches the badge VCC: that would charge the badge battery to
  4.7 V through the badge's own Q1, which is on without the badge's USB.
- **U2 AP2112K-3.3**: 3.3 V, 600 mA, for the WiFi peaks (about 350 mA).
  C1 10 µF at its input, C9 10 µF at its output, C2 22 µF and C3 100 nF at
  the 3V3 pin of the module.
- **EN of U2** is tied to VSYS: the backpack is always on while it has power.
- **U3, U4 SN74LVC1T45**: the UART, one per direction (A = badge VCC,
  B = 3.3 V). A 2T45 does not work here: one DIR pin for both channels.
  ESP side: R3 pulls up E_TX. Badge side: no resistors (no room after
  routing); the CH643 firmware must enable its internal pull-ups on PB16
  (TX) and PB17 (RX), or drive PB16 as UART TX, so U3's input never floats.
- **Q1, Q2 BSS138**: SWIO and SWCK, open-drain and both directions.
  4k7 on SWIO, 10k on SWCK. With these the ESP can flash the CH643 over
  WiFi (ch32fun has an ESP32 programmer: `minichlink/pgm-esp32s2-ch32xx.c`,
  to be ported to the C6) and read the badge's debug log (`minichlink -T`
  over SWIO). SWCK is a spare line for the CH643 (wake, IRQ).
- **ESP32-C6 pins** (chosen for routing; the GPIO matrix allows any):
  IO22 TX → badge RX, IO23 RX ← badge TX, IO3 SWIO, IO19 SWCK,
  IO6 LED (D1, active high), IO12/IO13 USB D−/D+, IO9 boot (TP1),
  IO8 pulled up (R2) for download boot.
- **J2 USB-C** (HRO TYPE-C-31-M-12, the same as on the badge): power and
  the ESP32-C6's own USB-Serial-JTAG. R11/R12 5k1 on CC1/CC2. Flash with
  `esptool`/ESPHome over USB, on the badge or off it; after that OTA works too.
  No ESD diode on D+/D−: there was no room. Use it as a bench port.
- **TP1 BOOT** (pad on the bottom, on IO9): IO9 is a strapping pin with
  an internal pull-up, so it boots from flash by itself. Short TP1 to GND
  while you plug in USB: download mode. Only needed when the firmware no
  longer answers over USB (USB pins reused, crash loop, deep sleep).
  Normal flashing over USB needs nothing: esptool resets the chip itself.
- Frame: the board is drawn as seen from its top side (= the badge seen
  from the back). X runs along J3 from pin 1 to pin 6, +Y points to the
  notch between the two lower arms.
- Antenna: points to −X, into the badge (over its CH643, towards the
  battery). The left edge of the board is the antenna boundary of the
  module, so the antenna hangs 5.4 mm over the edge, with no copper of
  this board under it, and stays inside the badge outline. **Nothing sticks
  out of the badge.** The price: the badge's ground and LED matrix lie about
  5 mm under the antenna, which detunes it and costs range. Fine in a
  room with the router or coordinator nearby; measure the RSSI.
- Outline: the lower edge follows the notch, the upper edge stays 0.6 mm
  inside the outer edge of the arm.
- Layer **User.1** ("User.Badge") has the badge in the same frame: the
  edge, SW3, U1, R36, the USB-C, the battery. Turn it on to check the fit.
- USB-C on the right edge, its opening towards the tip of the arm. The
  board there reaches X = 12.5: 0.5 mm over the edge of the badge's SW3
  footprint, 5 mm above it, so button C still works. With a cable in, the
  plug lies over SW3.
- Top: module, USB-C, LDO (U2, C1, C9), D2, CC resistors, EN RC, LED.
  Bottom: the J3 socket (SMD, 1.27 mm), U3/U4 with their decoupling,
  Q1/Q2/Q3, pull-ups, TP1, the 3V3 decoupling of the module
  (C2, C3, under pin 3). Between the boards there is the 3.4 mm of the
  socket plus the plastic of the male header (about 1.5 mm): enough for
  SOT-23 and 0402, and for the badge's U1 (LQFP, 1.6 mm).
- 3D: the ESP32-C6-MINI-1 STEP is in `3dmodels/` (from Espressif, see the
  README there). The USB-C uses the GCT USB4105 model as a stand-in, as on
  the badge.
- 2 layers, 1.6 mm, JLC-style rules in the project (0.15/0.15, via
  0.5/0.3). Net class Power: see Routing.
- GND pour on both layers.

## Routing

Autorouted with Freerouting 2.6 (the hand-routed version is in
`backup/`). The routing boundary was drawn 0.2 mm inside the board
edge, so copper keeps 0.3 mm from it. Afterwards 28 GND stitching vias were
placed where both GND pours are filled, plus one GND via by U2. DRC:
0 unconnected, schematic and board match. Left over: silk over the board
edge (the module and USB-C overhang on purpose) and five starved thermals
(GND pads with one thermal spoke instead of two; they are connected).

Net class Power (+3V3, VCC, VSYS, VBUS): 0.3 mm. Electrically 0.2 mm would
do (350 mA over 10 mm is about 10 mV); 0.3 mm is margin.

## Production (JLCPCB)

`tools/jlc_export.sh` writes `production/`: `backpack-c6-gerber.zip`
(gerbers + drill), `backpack-c6-bom.csv` and `backpack-c6-cpl.csv`.
Run it again after every board change. The files in `production/` match
the routed board in this repo.

- Parts on both sides: that is two-sided assembly at JLC.
- Colour: white solder mask with black silkscreen (set in the KiCad
  stackup). At JLC choose PCB Color "White"; the silkscreen is then black.
  Board thickness 1.6 mm.
- J1 (C46061715, Hanxia 1 × 6 SMD socket, 1.27 mm, 3.4 mm high): its
  staggered legs match `PinSocket_1x06_P1.27mm_Vertical_SMD_Pin1Right`
  (checked in the JLC preview: the Pin1Left footprint was its mirror image).
- `tools/jlc_cpl.py` corrects the JLC models that differ from KiCad (CORR,
  by LCSC number): U2 a quarter turn clockwise; J2 (USB-C) 1.5 mm back,
  away from the opening (measured in the JLC preview).
- Check the rotation of every part in the JLC preview (CPL from KiCad).
- TP1 is not in the BOM: it is copper only.

## Still to do

- Firmware (badge): there is no UART yet (issues #10 and #22). Plan: the
  WebUSB command set (`webusb_protocol.h`) over UART, framed. Turn on the
  internal pull-ups on PB16/PB17 (there are no pull-ups on the backpack).
- Firmware (ESP): ESPHome or Zigbee; port the ch32fun SWIO programmer
  (`pgm-esp32s2-ch32xx.c`) to the C6 to flash the badge over WiFi.
- After building: measure the WiFi/Zigbee RSSI (the antenna lies over the
  badge's ground plane).

## License

- Hardware (schematic, PCB, production files): [CERN-OHL-P-2.0](LICENSE-HARDWARE),
  the permissive CERN Open Hardware Licence, the same as the badge itself.
- Software (`tools/`): [MIT](LICENSE-SOFTWARE).
- `3dmodels/ESP32-C6-MINI-1.STEP` is Espressif's model under CC-BY-SA 4.0
  with the KiCad library exception: see `3dmodels/README.md`.
