# Controller Lab 1.1

This revision gives the existing controller laboratory its final application
name and fixes the relationship between received input, the selected guide and
the highlighted controls. The distribution contains one current Controller
Lab RBF. Legacy + Josh, Enhanced 1.2 and Enhanced 1.3 EXP remain independent
per-port options inside that single core; Enhanced 1.2 remains the default.

## Visible changes

- **Controller Lab 1.1** appears in the application, OSD and build identity.
- LLAPI controls light on press and clear on release. The drawing follows the
  documented button and axis map. Additional inputs remain visible in the
  32-bit activity strip; unknown or conflicting maps use an interactive raw
  diagram instead of an unresponsive drawing.
- Automatic LLAPI guides follow accepted controller IDs. An observed new type
  or loss/reconnect session expires the old manual guide and returns the OSD
  setting to Auto. Intentional OSD, driver and firmware pauses preserve it.
- USB always uses the same generic two-stick diagram and Main's logical
  buttons. Historical branded selections are ignored. LLAPI-only settings are
  disabled for the USB slot.
- With the firmware map set to Unknown, only complete button/axis maps that
  agree in the pinned 3.x and 4.x references are used automatically. This
  supports common PSX/N64 maps without guessing the installed firmware.
- Firmware OSD action masks now use the ordering parsed by official Main,
  so availability follows the intended updater state.

## Automatic PSX/N64 rumble

The Rumble menu adds **Auto PSX-N64 test**, enabled by default for LLAPI.
After fresh reports identify a stable supported PSX analog/DualShock or N64
for at least 250 ms, the existing rumble helper receives one bounded request.
The host exercise lasts at most 250 ms and a notice remains visible for about
three seconds on the corresponding port. N64 explicitly says **Rumble Pak
required**. The notice means a test was requested, not that a motor or accessory
was physically detected.

Enhanced automatic tests use raw duration `08` and level `20`; manual tests
keep the operator's presets. Legacy continues to use Josh's finite-jolt
request. USB rumble remains manual.

PSX digital ID 65, unknown identities and a manually selected PSX/N64 guide do
not start the automatic test. PSX digital/analog/pressure mode changes share
one session. Brief communication loss, pauses, manual testing, Stop and a busy
rumble engine cannot create repeated retries. A different controller family
or at least 500 ms of actually observed link loss permits a new session.
Two same-family controllers exchanged without an observed gap remain
indistinguishable to this protocol.

## Verification

The reproducible test entry point is
`bash Utilities/LLAPI-Tool/tests/run.sh /path/to/pinned/Template_MiSTer`.
The suite includes:

- profile-follow behavior with delayed Main acknowledgement, both ports,
  same-ID reconnection and intentional pauses;
- independent button aliases across 56 LLAPI/raw profiles, all three map
  selections and every native button bit, plus PSX, N64, firmware-dependent
  SNES/MD, keypad, analog and generic USB controls;
- all 32 visible input indicators per port and frame-coherent raster output;
- automatic-rumble qualification, identity eligibility, suppression, timing,
  session rearming and per-port notices;
- top-level automatic-rumble integration, emitted parameter bytes, retained
  manual settings and the exclusion of USB and manually selected identities;
- existing transport, autofire, calibration, rumble, firmware-helper and
  installer regressions, plus parsing the OSD according to official Main.

Both preserved driver regression suites and the complete diagnostic suite run
before the FPGA build in CI. Publication additionally requires a clean source
commit, the pinned template and Quartus version, verified driver hashes, and
passing setup, hold, recovery, removal and pulse-width checks at all reported
timing corners. Build receipts accompany each release; physical MiSTer,
controller, motor and flashing validation remains separate and pending.

## Images

- [Main dashboard: LLAPI and generic USB](controller-lab-1.1-simulation.png)
- [Automatic PSX/N64 notices](controller-lab-1.1-auto-rumble.png)
- [All 32 raw inputs](controller-lab-1.1-raw.png)
- [OSD previews and their provenance](OSD_PREVIEWS.md)

Dashboard images are raster captures produced by the actual renderer with
synthetic testbench inputs. OSD images are configuration-derived previews
using Main's font. Neither is a photograph or a physical latency measurement.
