# Controller Lab artwork and native SNAC coverage

This table describes the 83 nonempty illustrations in the development artwork atlas. There are 84 ROM slots: art 0 is intentionally empty RAW. Changing artwork does not add a reader, a verified button map, rumble, firmware support or physical hardware validation.

Artwork and LLAPI IDs below come from [controller_art.json](../controller_art.json), [profiles.json](../profiles.json) and the [art selector](../rtl/llapi_controller_art_select.sv). Native SNAC bindings come from [llapi_snac_map.sv](../rtl/llapi_snac_map.sv); reader scope and wiring limits are recorded in [SNAC.md](SNAC.md) and [SNAC_CLASSIC_REFERENCE.md](SNAC_CLASSIC_REFERENCE.md).

## How to read the table

- **Guide** is the explicit LLAPI manual selection. Guides 2–56 cover 55 families. A dash means this illustration is selected by an identity or source rather than a separate manual guide.
- **LLAPI Auto ID** lists decimal and hexadecimal values in the current adapter ID namespace. It identifies the advertised family, not a particular manufacturer, shell revision or complete verified control mapping.
- **Native SNAC** lists only bindings implemented by the current native reader integration. A dash means there is no native SNAC binding to that illustration. All 83 illustrations remain available through their existing LLAPI/USB paths.
- USB always uses the generic art 1. Main supplies normalized state; it does not expose a USB VID/PID through this path.
- The protocol menu has 13 native SNAC selections (0–12). PSX native mode selects one of three drawings, so those selections can use 15 distinct artwork IDs. SNAC selection alone is not device or cable detection.

## Complete illustration inventory

| Art | Illustration | LLAPI guide | LLAPI Auto ID: decimal (hex) | Native SNAC binding |
| --- | --- | --- | --- | --- |
| 1 | USB GENERIC PAD | — | — | — |
| 2 | NES | 2 | 17 (0x11) | 0 — NES/Famicom standard pad; P1/P2 |
| 3 | SNES | 3 | 27 (0x1B) | 1 — SNES standard pad; P1/P2 |
| 4 | SNES NTT KEYPAD | 4 | 47 (0x2F) | — |
| 5 | MEGA DRIVE 3BTN | 5 | 20 (0x14) | 2 — Mega Drive 3-button; P1 |
| 6 | MEGA DRIVE 6BTN | 6 | 21 (0x15) | 3 — Mega Drive 6-button; P1 |
| 7 | MASTER SYSTEM | 7 | 22 (0x16) | 4 — Master System; P1 |
| 8 | SATURN DIGITAL | 8 | 3 (0x03) | 7 — Saturn digital; P1 |
| 9 | SATURN ANALOG | 9 | 8 (0x08) | 8 — Saturn 3D; P1; native headers 0x02/0x16 |
| 10 | PSX / DUALSHOCK | 10 | 115 (0x73) | 11 — PSX; valid native ID 0x73; P1/P2 |
| 11 | PSX DUALSHOCK 2 | 11 | 121 (0x79) | 11 — PSX; valid native ID 0x79 (DS2); P1/P2 |
| 12 | NINTENDO 64 | 12 | 19 (0x13) | 12 — N64; mini P1 or selected pair on dedicated four-port adapter |
| 13 | GAMECUBE | 13 | 9 (0x09) | — |
| 14 | PCE / TG16 2BTN | 14 | 23 (0x17) | 5 — PC Engine 2-button; P1 |
| 15 | PCE / TG16 6BTN | 15 | 54 (0x36) | 6 — PC Engine 6-button; P1; dedicated buffered adapter |
| 16 | NEO GEO | 16 | 49 (0x31) | — |
| 17 | JAGUAR | 17 | 11 (0x0B) | — |
| 18 | COLECOVISION | 18 | 1 (0x01) | — |
| 19 | COLECO SAC | 19 | 34 (0x22) | — |
| 20 | INTELLIVISION | 20 | 14 (0x0E) | — |
| 21 | ATARI 5200 | 21 | 6 (0x06) | — |
| 22 | ATARI 7800 | 22 | 4 (0x04) | 10 — Atari 7800; P1; two-button wiring |
| 23 | ATARI KEYPAD | 23 | 43 (0x2B) | — |
| 24 | ATARI 2600 | 24 | — | 9 — Atari 2600 joystick; P1 |
| 25 | GX4000 | 25 | 2 (0x02) | — |
| 26 | AMIGA CD32 | 26 | 24 (0x18) | — |
| 27 | 3DO | 27 | 25 (0x19) | — |
| 28 | PC-FX | 28 | 26 (0x1A) | — |
| 29 | DREAMCAST | 29 | 16 (0x10) | — |
| 30 | WII CLASSIC | 30 | 31 (0x1F) | — |
| 31 | NEGCON | 31 | 51 (0x33) | — |
| 32 | VIRTUAL BOY | 32 | 29 (0x1D) | — |
| 33 | VECTREX | 33 | 5 (0x05) | — |
| 34 | PIPPIN ATMARK | 34 | 10 (0x0A) | — |
| 35 | PC GAMEPORT | 35 | 46 (0x2E) | — |
| 36 | WII NUNCHUK | 36 | 13 (0x0D) | — |
| 37 | ATARI PADDLES | 37 | 41 (0x29) | — |
| 38 | GEMINI PADDLES | 38 | 61 (0x3D) | — |
| 39 | SMS PADDLE | 39 | 7 (0x07) | — |
| 40 | ARKANOID / VAUS | 40 | 30 (0x1E) | — |
| 41 | BALLY ASTROCADE | 41 | 42 (0x2A) | — |
| 42 | XE-1 AP | 42 | 78 (0x4E) | — |
| 43 | FM TOWNS | 43 | — | — |
| 44 | PHILIPS CD-I | 44 | 33 (0x21) | — |
| 45 | DC MARACAS | 45 | 74 (0x4A) | — |
| 46 | DC TWIN STICK | 46 | 35 (0x23) | — |
| 47 | DC FISHING ROD | 47 | 73 (0x49) | — |
| 48 | GAMECUBE WHEEL | 48 | 18 (0x12) | — |
| 49 | JOGCON | 49 | 127 (0x7F) | — |
| 50 | LIGHT GUN | 50 | 28 (0x1C) | — |
| 51 | POWER PAD / FC | 51 | 36 (0x24) | — |
| 52 | WII GUITAR | 52 | 67 (0x43) | — |
| 53 | WII DRUMS | 53 | 55 (0x37) | — |
| 54 | DJ HERO | 54 | 68 (0x44) | — |
| 55 | UDRAW TABLET | 55 | 69 (0x45) | — |
| 56 | ATARI DRIVING | 56 | — | — |
| 57 | PlayStation Digital | — | 65 (0x41) | 11 — PSX; valid native ID 0x41 (digital); P1/P2 |
| 58 | Wii MotionPlus | — | 32 (0x20) | — |
| 59 | 3DO Analog Joystick | — | 37 (0x25) | — |
| 60 | Gravis Xterminator | — | 38 (0x26) | — |
| 61 | Microsoft SideWinder | — | 39 (0x27) | — |
| 62 | Interact Hammerhead FX | — | 40 (0x28) | — |
| 63 | ZX Spectrum Joystick | — | 44 (0x2C) | — |
| 64 | ColecoVision Flashback | — | 48 (0x30) | — |
| 65 | Atari 5200 Trak-Ball | — | 50 (0x32) | — |
| 66 | Famicom Controller | — | 52 (0x34) | Standard Famicom SNAC pad uses art 2, selection 0 |
| 67 | Arcade Stick | — | 56 (0x38) | — |
| 68 | Dreamcast Wireless Pad | — | 62 (0x3E) | — |
| 69 | Atari Trak-Ball | — | 64 (0x40), 70 (0x46) | — |
| 70 | Famicom NTT Data | — | 71 (0x47) | — |
| 71 | Fairchild Channel F | — | 72 (0x48) | — |
| 72 | PlayStation Guitar | — | 75 (0x4B) | — |
| 73 | Atari 7800 Flashback | — | 77 (0x4D) | — |
| 74 | ColecoVision Wheel | — | 79 (0x4F) | — |
| 75 | PlayStation Flight Stick | — | 83 (0x53) | — |
| 76 | Dreamcast ASCII Pad | — | 15 (0x0F) | — |
| 77 | Famicom Arkanoid | — | 53 (0x35) | — |
| 78 | Super Scope | — | 57 (0x39) | — |
| 79 | Saturn Virtua Gun | — | 58 (0x3A) | — |
| 80 | SMS Light Phaser | — | 59 (0x3B) | — |
| 81 | Dreamcast Light Gun | — | 60 (0x3C) | — |
| 82 | Family Trainer | — | 63 (0x3F) | — |
| 83 | PlayStation Alternate Analog | — | 119 (0x77) | — |

## Namespace and mode details

- LLAPI legacy mode translates only its documented aliases: legacy ID 11 → current identity 115 → art 10; legacy ID 12 → current identity 121 → art 11. Without legacy mode, current ID 11 remains Jaguar and ID 12 remains firmware-dependent RAW.
- Current IDs 12 and 66 are firmware-dependent, 76 is reserved, and unknown/searching values do not borrow a previous picture. Documented vendor ID 45 (`SPEEK`) explicitly uses RAW art 0 because no physical form is established.
- The current catalogue covers 80 illustrated Auto IDs; ID 45 is the additional known ID deliberately kept RAW. Several advertised identities share one family illustration.
- Native PSX uses reply IDs 0x41, 0x73 and 0x79. Its IDs are a protocol domain separate from LLAPI adapter IDs. The native reader reports the current controller mode; it does not configure Analog or pressure mode. Before a valid native PSX identity, art 10 is the selected family illustration, not proof of detection.
- Native Saturn 3D uses art 9 for its physical family. Header 0x02 exposes digital controls; header 0x16 exposes the analog report. Header-derived axes are suppressed in digital mode.
- The dedicated N64 adapter may select physical ports 1/2 or 3/4, two dashboard slots at a time. Mini has one N64 path. This does not implement any accessory-pack transaction.

## Boundaries preserved by the visual revision

GameCube, Dreamcast, Neo Geo, CD32 and the other illustrations with no native binding are not new SNAC implementations. Light-gun artwork does not add beam timing or sync. The Famicom, NTT, paddle, wheel, guitar and other accessory drawings do not extend the standard NES/SNES/native pad readers. Native PSX/N64 rumble remains unavailable; LLAPI and USB rumble use their existing separate paths.

The visual revision preserves every ordered canonical control slot, every live-zone pixel and both stored axis descriptors. Static casing geometry, material shades and idle control colors are the changed artwork. See [CONTROLLER_ART_VISUAL_DEVELOPMENT.md](CONTROLLER_ART_VISUAL_DEVELOPMENT.md) for the metadata extension and validation limits.
