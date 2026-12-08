# Controller Lab 1.1.1

This revision corrects the controller illustrations in the application. It is
separate from any future SNAC implementation and retains the single-core
Legacy + Josh, Enhanced 1.2 and Enhanced 1.3 EXP choices.

## Visual correction

An original generated atlas supplies the controller illustrations. Automatic
LLAPI identity and manual guide selection choose the illustration independently
of the firmware button map. A known controller can therefore retain its own
picture while an unknown or conflicting button map remains observable through
raw input indicators.

USB always uses a generic MiSTer logical-input diagram. The standard Main/HPS
interface does not provide a physical USB model or presence signal to this core.
Illustrations must never be treated as evidence of USB identification.

Documented button assignments drive their corresponding highlights. All 32 raw
input indicators remain available, including inputs without a verified physical
label. Invalid input clears live highlights. An illustration neither creates a
missing button mapping nor certifies hardware compatibility.

## Reproducible artwork and build

`controller_art.json` and `tools/generate_controller_art.py` define and reproduce
the original illustrations. Generated pixel/metadata ROMs and the catalogue
header travel with the source archive, together with the generator and license
notices. The build checks that generated assets match their sources before
staging the Quartus project.

`requirements-art.txt` pins Pillow 13.0.0 for regeneration. A comparison with
Pillow 11.1.0 produced different raster pixels, so the generator checks the
version explicitly. The simulation job uses a temporary virtual environment;
the Quartus job validates the ready-made ROMs with standard-library hashes and
layout checks and does not install Pillow.

The ROM uses five-bit pixel indices for 160 × 64 illustrations. Memory contents
must load correctly both in repository simulations and in the self-contained
staged project. The source archive is retained and hashed with the other build
inputs; the new artwork does not change the pinned Legacy or Enhanced 1.2
drivers.

The previous 1.1 build occupied 36,566 of 41,910 ALMs and 51 M10K blocks. Those
measurements describe that previous build, not this revision. A single shared
atlas ROM is required to avoid duplicating its storage for P1 and P2. Actual
ALM/M10K usage, ROM inference and multicorner timing must be checked in a new
full Quartus compile before publishing a qualified RBF.

## Validation status and scope

Simulation, full FPGA compilation and physical tests are separate gates. The
source changes in this revision do not inherit the previous build's fit/timing
results. The release evidence must identify the exact tested source and binary.
Physical MiSTer, BlisSTer, controller and firmware-flashing validation remains
pending until separately recorded.

SNAC readers, IEC diagnostics, new controller protocols and a 15 kHz video mode
are not added by this correction. The firmware updater retains its existing
check-only default and explicit flashing procedure.

## Visual evidence

These are captures of the actual RTL renderer using synthetic test inputs:

- [Main dashboard: MD6/LLAPI and generic USB](controller-lab-1.1.1-simulation.png)
- [PSX/N64 detection and rumble-request notices](controller-lab-1.1.1-auto-rumble.png)
- [Recognized SNES body retained with an unknown map and 32 RAW inputs](controller-lab-1.1.1-raw.png)
- [Firmware interlock and RESET instructions](controller-lab-1.1.1-firmware.png)

The [source artwork gallery](controller-art-gallery.png) displays the atlas
illustrations separately. [OSD previews](OSD_PREVIEWS.md) combine the actual
menu strings and Main font with the simulated raster. None of these images
demonstrates a physical controller connection or a successful firmware flash.

The [1.1 notes](REVISION-1.1.md) and images named `controller-lab-1.1-*` are
historical evidence for the preceding revision, not previews of the new atlas.
