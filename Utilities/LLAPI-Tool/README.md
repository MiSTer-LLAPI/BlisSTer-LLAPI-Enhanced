# LLAPI Tool — standalone MiSTer controller laboratory

This experimental core puts **two controller slots on one 640×480 dashboard**.
Each slot selects **BlisSTer/LLAPI** or the corresponding **USB/HPS input slot
from MiSTer Main**. LLAPI can run **Legacy with Josh's rumble** or **Enhanced 1.2
with the new rumble test sequencer**, independently for P1 and P2. The normal
MiSTer OSD configures tests; all diagnostic results stay on the main screen.
No game ROM or SDRAM is required.

The profile catalogue represents every cable family in the official BlisSTer
cable pack, additional PC-FX/breakout use, and the DeviceBuddy controller
families, including manual PS4, PS5, Xbox and Switch guides for USB input.
This describes the test interface and documented mappings. It does not certify
that every physical cable, firmware, accessory or third-party controller has
passed a hardware test. See the [coverage matrix](docs/CABLE_PROFILE_COVERAGE.md).

![Actual simulated dashboard](docs/dashboard-simulation.png)

*This is a testbench raster with synthetic controller data, not a photograph of
connected hardware. The FPGA build and hardware checks have separate status.*

[Guia rápido em português](README.pt.md) · [Cobertura de cabos e perfis](docs/CABLE_PROFILE_COVERAGE.md)

## What stays on the main screen

| Area, repeated for P1 and P2 | Information |
| --- | --- |
| Link and identity | Input source, LLAPI enabled/valid state and received ID/name/modes; USB identity and physical presence explicitly unavailable |
| Selected configuration | LLAPI/USB, Legacy/Enhanced, immediate/frame polling, extended/standard ACK, Auto/manual guide and independent firmware map |
| Controller drawing | Digital/analog pad, keypad, joystick, wheel/paddles, gun, twin-stick or raw guide |
| Buttons | Full 32-bit value, raw offsets, and three-character names where the selected source/map has documented assignments |
| Analog data | Eight LLAPI analog bytes plus raw HAT; USB sticks, triggers, paddle and spinner; adjusted values, observed ranges and bars |
| Analog settings | Calibration, center-capture validity, deadzone, inversion and stick swap |
| Measurements | LLAPI reports/intervals/age/faults/type changes; USB observed state changes and change intervals/age, labelled separately |
| Autofire | Selected raw bit, Off/Hold, rate, raw input, generated output, arming state, presses, generated pulses and press interval |
| Rumble | Legacy/Enhanced/USB exercise, selected parameters, request state and result; driver error and command count where available |

The report/press counts and times are decimal. IDs, buttons, axes, mode bytes,
rumble parameters and the compact `T/R/S HEX` fault counters are hexadecimal.
`I/E`, `I/S`, `F/E` and `F/S` mean immediate/frame and extended/standard ACK;
`L/-` identifies the original Legacy timing behavior. The header shows the test
sync source and whether the OSD keeps tests live or suspends the ports.

**LLAPI intervals and report age are transport observations, not button-to-screen
latency. USB intervals measure observed Main register changes, not USB polling
frequency or complete HID reports.** A first report or reconnect does not invent an interval. Counters and
timers saturate instead of wrapping. Render values are captured per frame so
the screen does not mix half-updated reports.

## Legacy and Enhanced on the same core

| Choice | Behavior |
| --- | --- |
| Legacy + Josh | Original LLAPI poll/status flow, including Josh's `N64_RUMBLE` command `0x1A`; diagnostic reset and passive telemetry are added around it |
| Enhanced 1.2 | Unchanged reviewed `rtl/llapi_enhanced.sv`, coherent snapshots, automatic modes, link diagnostics and typed rumble commands |
| Enhanced polling | Immediate or frame-synchronized, independently per port |
| Enhanced ACK | Extended or standard, independently per port |
| Test sync | 60 Hz, 50 Hz, the video frame (~59.52 Hz), or no sync |
| USB/HPS | Standard Main input and rumble interface; independent of LLAPI driver selection |

P1 can use Legacy while P2 uses Enhanced. Four parameterized Enhanced instances
per port preserve the released driver's source while making its timing profiles
selectable at run time. Exactly one host drives a given port. A change requests
rumble stop, allows up to 300 ms for the active sequence to drain, releases the pins and waits
for both input lines to remain high for 10 ms before enabling the next host.
An unresponsive line can keep the port in its displayed switching state.

Changing driver/poll/ACK profile resets that port's measurements. Disabling,
enabling or suspending a port preserves its counters but invalidates the live
snapshot and the interval baseline. Reconnection cannot replay a rumble test
or start autofire from a button that was already held.

## OSD controls

Open the MiSTer OSD with **F12 on a normal USB keyboard**. The first menu contains
global Inputs On/Off, the OSD live/suspend policy, the test sync, clear statistics,
the configuration groups below and reset. LLAPI starts **On** on both ports,
using Enhanced 1.2, immediate polling, extended ACK and Auto guides.

View the configuration-derived previews: [main menu](docs/osd-main.png),
[Port 1](docs/osd-port1.png), [Port 2](docs/osd-port2.png),
[Autofire](docs/osd-autofire.png), [Analog](docs/osd-analog.png) and
[Rumble](docs/osd-rumble.png). These use the actual menu strings and official
Main font over the simulated dashboard; they are not hardware captures.
The [preview notes](docs/OSD_PREVIEWS.md) include source attribution, sample
settings and reproduction instructions.

| Group | Options |
| --- | --- |
| Port 1 / Port 2 | Enable, input source, driver, polling, ACK, guide, ID interpretation, firmware 3.x/4.x or Unknown map |
| Autofire | Off/Hold, any of the 32 raw button bits, 5/10/15/20/30 Hz, independently per port |
| Analog controls | Raw/calibrated view, explicit center capture, deadzones 0/2/4/8/16, X/Y inversion, swap sticks, independently per port |
| Rumble | Raw duration/level presets, explicit P1/P2 test actions and Stop Both; USB selects Both/Large/Small motors through the standard Main request |

Opening the OSD defaults to **Continue tests** so measurements remain active.
The optional Suspend ports policy quiesces the ports first. `USER_OUT[2]` stays
in LLAPI mode while either port is enabled. Data/latch use USER pins 1/0 for P1
and 5/4 for P2; unrelated USER pins remain released. The core does not run SNAC
transactions. USB observation is paused while the OSD is open because Main
neutralizes some USB inputs during menu navigation. This is separate from the
LLAPI Continue/Suspend policy. USB rumble remains explicitly testable from the
OSD.

### USB controllers and manual identity

USB center capture uses the last observed stick values before opening the OSD,
since Main also stops forwarding stick updates while its menu is open. Leave the
sticks at the intended center before opening the menu. Existing calibration is
retained across the menu pause.

The USB path uses the unmodified official Main and `hps_io`. Configure the core's
buttons through **Define joystick buttons** using the displayed logical controls.
Then choose the appropriate manual guide. PS4/PS5, Xbox and Switch names are
labels for that configured logical map, not automatic detection of the device.
The original DeviceBuddy USB HID layouts are not applied to Main's processed
button bits.

Main supplies 32 mapped bits, both sticks, analog triggers, paddle and spinner.
It does not expose a device name, VID/PID, plug/unplug event or rumble capability
to this core. The screen therefore never calls an idle USB slot "connected"
or a manually selected profile "detected". Two physical devices with identical
Main state cannot be distinguished. See the [exact USB contract and source
revisions](docs/usb-input-contract.md).

### Rumble behavior

- **Legacy:** the explicit Test action enables Josh's finite-jolt requests for
  at most 250 ms of host time. Stop ends new jolt requests. It does not confirm
  that a motor has stopped or redefine the firmware's jolt duration.
- **Enhanced:** the test captures the selected raw duration and level bytes,
  sends `1C`, then constant-start `11`, and subsequently constant-stop `12`
  plus sine-stop `18`. The host requests stop after its 250 ms exercise window.
  Stop also has priority over a not-yet-started test.
- **USB/HPS:** an explicit test captures the selected motor magnitudes and
  requests rumble through Main for at most 250 ms. Both motors, the large motor
  alone and the small motor alone can be selected. Stop, reset or changing away
  from USB requests zero immediately. Main and the routed device must support
  rumble and Main's rumble option must be enabled. "Requests off" describes the
  core output; no motor acknowledgement is supplied.
- Accepted multibyte commands are not interrupted by another command. The helper
  drops pending intent after a transport error, type change, loss or reset and
  does not automatically retry on reconnection.
- A write completion means **writes sent**, not verified motor movement or a
  capability advertisement. Link loss can prevent stop delivery. Duration and
  level are shown as raw firmware bytes; no undocumented physical units are
  invented.

### Autofire and analog behavior

The autofire generator is an observable test signal, not a remap written to the
adapter. Raw input and generated output remain separate. Hold mode requires a
release and fresh press after enabling, changing settings or reconnecting.
The phase accumulator produces the selected mean frequency without rounded
frame-count assumptions. The monitor can measure an incoming controller's own
autofire at the rate permitted by complete LLAPI reports.

Raw analog values always remain visible. Optional calibration affects only the
displayed X/Y values of the two sticks: offset relative to an explicitly
captured center, deadzone, inversion, saturation to 0–255 and optional stick
swap. Trigger/slider/dial/hat bytes retain their raw values. Center and observed
ranges are invalidated on controller loss or identity change; clearing
statistics resets the range history without secretly recalibrating the center.

## Controller profiles, including keypad systems

`profiles.json` is the auditable identity table: **85 ID/status entries** and
**63 manual guides plus Auto**. `controller_maps.json` records factual button and
axis labels, source revisions, firmware distinctions and unresolved mappings.
Neither count is a count of physically validated controllers.

The catalogue includes NES/SNES and NTT keypads, MD 3/6, SMS, Saturn, PSX/DS2,
N64, GameCube, PCE/TG16, NeoGeo, Jaguar, Coleco, Intellivision, Atari variants,
CD32, 3DO, PC-FX, Dreamcast, Wii, Virtual Boy, Vectrex, Pippin, GamePort, paddles,
VAUS, Bally, XE-1 AP, FM Towns, CD-i and specialized guides. USB guides cover
PlayStation 4/5, Xbox OG/360/One, Switch and the Mayflash GameCube adapter.
The [coverage matrix](docs/CABLE_PROFILE_COVERAGE.md) details exact coverage,
manual fallbacks and firmware restrictions.

**Detected ID/name, selected guide, firmware map and transport driver are
independent.** Legacy does not imply firmware 3.x; Enhanced 1.2 does not imply
firmware 4.x. The Unknown firmware-map default preserves raw labels until the
operator selects a known mapping. The optional old ID namespace remains a
separate setting. Firmware conflicts at IDs `12` and `66` stay explicit. Type
`0` retains its documented no-detection meaning; DeviceBuddy's differing fallback
is not sufficient evidence to change the released transport.

The physical cable itself is passive and has no independent identity report.
The cable field describes the selected/detected controller's compatible family.
It cannot prove which cable was inserted. Buttons 0–23 are native LLAPI button
bits; bits 24–27 are directions decoded by the driver from HAT (and optionally
X/Y according to adapter modes). Bits 28–31 are reserved zero in this transport.
The final raw analog byte is HAT, not a ninth physical analog axis.

On an observed LLAPI loss, live input becomes invalid. A complete report from a
new type updates the ID and Auto guide, invalidates the affected calibration and
requires autofire release/repress. A reconnect never replays rumble. Two commands
reporting the same type can only be distinguished when an intervening loss is
observed. These are protocol observations, not physical plug sensors.

Pressure queries, memory-card tools, EEPROM/firmware updates and DeviceBuddy's
USB configuration windows are not implemented by this core. Their existence in
DeviceBuddy is not advertised as LLAPI functionality.

## Build and verification

The build pins the official MiSTer template and leaves its system video path,
HDMI support and constraints in place. A 50-to-50 MHz PLL supplies the clock
required by MiSTer's video selectors. Its `pll|pll_inst|altera_pll_i` hierarchy
matches the unmodified system clock groups; a build-time assertion rejects a
missing match. All diagnostic logic, both transports and
HPS communication share that single 50 MHz core domain; a 25 MHz pixel enable
sets the fixed raster to 800×525 total and 640×480 active. Core reset remains
asserted until the PLL lock indication has crossed its synchronizer.

```sh
git clone https://github.com/MiSTer-devel/Template_MiSTer.git template-checkout
git -C template-checkout checkout d6324f239f43d3b357ddcd82326e10533e32af6e
bash tests/run.sh
bash Utilities/LLAPI-Tool/tests/run.sh "$PWD/template-checkout"
python3 Utilities/LLAPI-Tool/build.py --template "$PWD/template-checkout" --compile
```

Use Icarus Verilog for the simulations and **Quartus Lite 20.1.1 Build 720** for
the FPGA. The workflow pins its Quartus container by digest. It runs the existing
Enhanced regression, the new diagnostics/autofire/profile/calibration/rumble
and USB state/rumble tests, real serial fixture tests, profile-switch tests, a complete video raster
test and a top-level test with the official port ABI and a simulation-only HPS
stub. The stub is never part of the FPGA build.

The build records the source commit, template pin, tool version and driver hash,
and packages staged sources, raw reports and a machine-readable timing summary.
It copies an RBF into the artifact only if compilation and all required
multicorner setup/hold/recovery/removal/pulse-width checks pass. Both simulation
and FPGA jobs must pass for a qualified candidate. Build success is still
separate from physical BlisSTer/gamepad validation.

The published package places its experimental RBF in
`_SNAC+LLAPI Enhanced/_Utilities/LLAPI_Tool_20261205.rbf`.
Launch it directly from **SNAC+LLAPI Enhanced → Utilities → LLAPI Tool**.
For manual installation, extract the package at the root of the MiSTer SD card.
The Update All distribution uses the same binary and keeps its source and build
evidence in `docs/LLAPI-Tool`. It is a standalone diagnostic core; it does not
replace a console core or update adapter firmware. Keep the matching source
archive and identity file with any shared candidate.

The initial test-suite correction in `../../tests/features_tb.sv` changes one stale
expectation: simultaneous asserted LATCH/DATA during an unfinished parameter
write is a premature reply (`E2`) in driver 1.2, not a timeout (`E0`). The
recovery/no-replay assertions remain intact and the driver source is unchanged.

## Credits and licenses

See [NOTICE.md](NOTICE.md) for Josh's exact legacy source, the MiSTer Addons /
Porkchop controller-button artwork, the pinned MiSTer system and controller ID
sources. The combined diagnostic distribution is GPL-3.0-or-later; its MIT
components retain their notices and the standalone Enhanced driver remains MIT.
