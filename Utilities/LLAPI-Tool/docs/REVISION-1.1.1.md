# Controller Lab 1.1.1

This revision corrects the controller illustrations and integrates experimental
native SNAC readers. It retains the single-core Legacy + Josh, Enhanced 1.2 and
Enhanced 1.3 EXP choices, alongside generic USB input.

## Visual correction

The main header displays **Controller Lab** once as a slanted demoscene-style
wordmark with a static cyan/magenta chrome finish and a small **ULTIMATEMISTER**
signature. The title uses original bold 7 × 7 glyphs selected by a constant
case function in the existing pixel pipeline; other text keeps the diagnostic
font. The change is confined to the first 31 scanlines; the controller cards and
diagnostic readings keep their positions below it. The final RTL captures and
OSD previews include this header.

An original generated atlas supplies the controller illustrations. Automatic
LLAPI identity and manual guide selection choose the illustration independently
of the firmware button map. A known controller can therefore retain its own
picture while an unknown or conflicting button map remains observable through
raw input indicators.

All 83 nonempty illustrations use revised filled shells, static shading and
clearer control rims. Family-specific resting button colors occupy previously
reserved metadata bits. The live-zone positions, ordered control bindings and
axis descriptors are unchanged. The [artwork notes](CONTROLLER_ART_VISUAL_DEVELOPMENT.md)
record the schema-2 layout and comparison checks.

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

The simulation pixel asset is `rtl/controller_art_pixels.mem`, loaded with
`$readmemb`. It contains exactly 860,160 lines of five binary digits followed
by LF. Quartus uses the equivalent `rtl/controller_art_pixels.mif` through the
inferred ROM's `ram_init_file` attribute; the simulation initializer is excluded
from synthesis. Staging compares all MIF addresses and values against the MEM,
in addition to width, count and catalogue hashes. Both assets travel in the
source archive. Metadata stays hexadecimal and 16 bits wide. Final resource use
and timing still require the new full build.

The previous 1.1 build occupied 36,566 of 41,910 ALMs and 51 M10K blocks. Those
measurements describe that previous build, not this revision. A single shared
atlas ROM is required to avoid duplicating its storage for P1 and P2. Actual
ALM/M10K usage, ROM inference and multicorner timing must be checked in a new
full Quartus compile before publishing a qualified RBF.

The complete `1369827e4da73959dff4f0b618a9ba73661ca06d` build
([run 48204574922](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48204574922))
passed simulation, synthesis and fitting after restoring screen-buffer RAM
inference. It used 35,682/41,910 ALMs and 479/553 M10K blocks, including the
MiSTer system. Its worst setup margin was -0.076 ns; the other timing categories
passed. The qualification gate correctly withheld the RBF.

The renderer now resolves body and control-zone colors during the existing
frame-preparation pass. A pixel selects its final color directly, shortening
the failing ROM-to-RGB path while retaining the same ROMs, 233-clock preparation
budget, one-clock pixel latency, markers and raster alignment. This correction
still needs a new complete fit/timing result before distribution.

### Bounded synthesis check

The build of `68d0d47a512c5ce578e269680f60563270d74896`
([run 48129274427](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48129274427))
passed simulation but was cancelled after the compiler produced no new messages
for 2 h 45 min. Its last message was during elaboration of
`llapi_diagram_state`; it produced no completed synthesis, Fitter, timing report
or RBF. That observation does not establish an internal Quartus root cause.

The native SNAC slot bypass is now selected outside the legacy label-decoding
function. The function itself matches the compiled 1.1 implementation; labels,
canonical SNAC slots, LLAPI/USB mappings and frame sequencing are preserved.
A separate CI job synthesizes this module with the same pinned Quartus image
and a three-minute process limit. Both that job and the complete simulation
suite must pass before the full FPGA build starts. The isolated check does not
qualify a core: complete compilation and all five multicorner timing categories
remain mandatory. The new full-build result is still required.

A second full attempt at `a5554d5e6657b9a5fa4a39dc0ac19e179bbaf3d8`
([run 48167278258](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48167278258))
also passed simulation and was cancelled after 38 minutes 49 seconds without
new compiler output. Controlled probes then compared the unchanged video
renderer with the same renderer using MIF initialization. The MIF probe
([run 48180878353](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48180878353))
completed Analysis & Synthesis, recognizing a single 860,160 × 5-bit M10K pixel
ROM and the metadata ROM. This supports the initialization change; it is a
video-module synthesis result, not a Fitter, timing or full-core resource result.

## Adapter selection and unavailable ports

The LLAPI adapter selector distinguishes **BlisSTer 2P** from **GPA Advanced
1P** independently of the driver revision. GPA uses the documented P1 level
shifter path and the Enhanced Extended ACK setting. An unavailable physical
slot is shaded and labelled on the main screen, with its input/calibration/
autofire/motor actions disabled. SNAC obtains availability from the selected
native reader and adapter. USB stays independent and generic; a USB selection
can use P2 even when the native adapter is limited to one player.

**Classic 1P** explicitly selects a single-port classic SNAC adapter, including
NES/SNES. It keeps the established P1 wiring, suppresses the native P2 clock
and reports, and shades P2. Adapter code 3 is new; codes 0–2 keep their previous
meanings. This selection accepts classic protocols 0–10 only. N64 mini remains
on Classic 7pin-mini, and PSX uses its dedicated routing. A dual adapter with
one pad connected still exposes two available ports; presence is not guessed.

The included BlisSTer firmware package cannot be started for GPA or SNAC.
Target-specific GPA flashing remains unimplemented. See the [adapter guide](ADAPTERS.md)
for the complete capacity table and firmware-session behavior.

## Release validation

Simulation, full FPGA compilation and physical tests are separate gates. The
source changes in this revision do not inherit the previous build's fit/timing
results. The release evidence must identify the exact tested source and binary.
Physical MiSTer, BlisSTer, controller and firmware-flashing validation remains
pending until separately recorded.

The [SNAC coverage and wiring guide](SNAC.md) defines the experimental readers
and the global USER I/O handoff. Classic protocols, dedicated PSX and dedicated
N64 wiring have distinct port limits. Selection controls the illustration;
passive inputs do not establish controller presence. Normalized controls and the
native report remain distinct. Native rumble, accessory/Pak operations, IEC,
SNAC8/DB9 and a 15 kHz mode are outside this integration. The firmware updater
retains its existing check-only default and explicit flashing procedure.

## Planned follow-up

A language option is planned for a later revision, starting with **Portuguese
(Portugal)** and **English** for the dashboard, OSD, notices and instructions,
with the last choice saved. Model names, protocol names and technical codes
would retain their original spelling. The language option is not implemented in
1.1.1, and no delivery date is set.

## Visual evidence

These are captures of the actual RTL renderer using synthetic test inputs:

- [Main dashboard: MD6/LLAPI and generic USB](controller-lab-1.1.1-simulation.png)
- [PSX/N64 detection and rumble-request notices](controller-lab-1.1.1-auto-rumble.png)
- [Recognized SNES body retained with an unknown map and 32 RAW inputs](controller-lab-1.1.1-raw.png)
- [Firmware interlock and RESET instructions](controller-lab-1.1.1-firmware.png)
- [Native SNES/classic selection and independent generic USB](controller-lab-1.1.1-snac-snes-usb.png)
- [Dedicated PSX: digital and DualShock reports](controller-lab-1.1.1-snac-psx.png)
- [Dedicated N64: physical ports 3/4](controller-lab-1.1.1-snac-n64.png)
- [GPA Advanced 1P: unavailable P2 shaded](controller-lab-1.1.1-gpa-1p.png)
- [SNAC Classic 1P: SNES on P1 and unavailable P2 shaded](controller-lab-1.1.1-snac-classic-1p.png)

The [source artwork gallery](controller-art-gallery.png) displays the atlas
illustrations separately. [OSD previews](OSD_PREVIEWS.md) combine the actual
menu strings and Main font with the simulated raster. None of these images
demonstrates a physical controller connection or a successful firmware flash.

The [1.1 notes](REVISION-1.1.md) and images named `controller-lab-1.1-*` are
historical evidence for the preceding revision, not previews of the new atlas.
