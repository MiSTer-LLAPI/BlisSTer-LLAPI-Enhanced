# Controller Lab 1.3.0-dev — development milestone

See [the 1.3 development notes](docs/REVISION-1.3-DEV.md) for new views, manual USB artwork, Smart Mapping, timing, repeat and stick measurements, and remaining qualification. The following original 1.2.0 documentation remains the stable baseline; 1.3 is not a release.

# Controller Lab 1.2.0 — standalone MiSTer controller laboratory

This experimental core puts **two controller slots on one 640×480 dashboard**.
Each slot selects a native input or the corresponding **USB/HPS input slot
from MiSTer Main**. The global USER I/O mode chooses **LLAPI** (BlisSTer or GPA Advanced) or
experimental **SNAC** for native slots. LLAPI can run **Legacy with Josh's rumble**, the preserved
**Enhanced 1.2**, or **Enhanced 1.3 EXP**, independently for P1 and P2. The normal
MiSTer OSD configures tests; all diagnostic results stay on the main screen.
No game ROM or SDRAM is required.

The profile catalogue represents every cable family in the official BlisSTer
cable pack, additional PC-FX/breakout use, and the DeviceBuddy controller
families. USB uses one generic gamepad diagram based on Main's logical inputs.
This describes the test interface and documented mappings. It does not certify
that every physical cable, firmware, accessory or third-party controller has
passed a hardware test. See the [coverage matrix](docs/CABLE_PROFILE_COVERAGE.md).

![SNES on both ports in the Controller Lab 1.2.0 simulation](docs/controller-lab-1.2.0-auto.png)

*RTL simulation with synthetic inputs. P1 uses Auto. The value `0x8F` lights
A, B, X, Y and R. P2 uses 3.x with X held down.*

[Guia rápido em português](README.pt.md) · [Revision 1.2.0](docs/REVISION-1.2.0.md) · [Cable/profile coverage](docs/CABLE_PROFILE_COVERAGE.md)

The main header shows **Controller Lab** once, as a large slanted demoscene-style
wordmark with a static cyan/magenta chrome finish. A small **ULTIMATEMISTER**
signature sits alongside it. The controller cards and diagnostic readings
retain their positions below the header.

## Profile artwork

The dashboard uses an original, generated atlas of controller illustrations.
LLAPI identity and the selected guide choose the image independently of the
firmware button map. Changing a controller's reported family in Auto changes its
picture; a manual guide selects the matching illustration. A missing or ambiguous
button map no longer replaces a recognized controller's picture with an unrelated
generic pad. USB always uses the same generic MiSTer logical-input drawing.
The [artwork gallery](docs/controller-art-gallery.png) shows all 83 illustrations;
the atlas also includes one empty RAW entry.

The latest artwork pass uses rounded casings, simpler surfaces and discreet
contours. Its six principal review models are SNES, Mega Drive 6-button,
PSX/DualShock, Saturn, Nintendo 64 and GameCube. The atlas retains all 83
illustrations plus the empty RAW slot, each at 160 × 64 and five bits per texel.
Every live-zone mask, ordered control binding, axis descriptor and resting
control RGB value is exactly preserved against `43baf2c`; pressed controls keep
the diagnostic cyan highlight. See the [visual review and captures](docs/CONTROLLER_ART_ROUNDED.md)
and the [artwork implementation](docs/CONTROLLER_ART_VISUAL_DEVELOPMENT.md).

Revision 1.1.2 further refines Saturn Digital and Saturn 3D. Digital has a
more compact casing and a gentler lower curve; 3D uses a fuller rounded body
and a clearer static stick rim. The two profiles keep their original active
zones, control bindings, analog descriptors and resting colors. See the
[Saturn comparison](docs/controller-art-saturn-before-after.png).

Revision 1.1.3 refines the N64 silhouette with a longer central grip, shorter
side grips and an octagonal stick gate. Its controls follow the new geometry
while preserving the fourteen canonical button roles and ST-X/ST-Y axes.
The other 83 atlas slots, including both Saturn models, remain byte-identical.
See the [N64 comparison](docs/controller-art-n64-before-after.png).

Mapped inputs illuminate their corresponding controls only where their assignments
are documented. All 32 raw input indicators remain visible, including inputs with
no verified physical label, and invalid input clears live highlights. An image is
an illustrative profile, not proof of a physical model, cable or firmware version.
The preserved Legacy and Enhanced 1.2 transport drivers remain unchanged.
Native SNAC illustrations follow the explicit protocol selection; their input
mapping is separate from the LLAPI firmware-map selector.

## Waiting for an LLAPI controller

An enabled native LLAPI input without a valid report shows **INSERT CONTROLLER**
and hides its previous detected or manual drawing. An accepted report restores
the identified picture. This is a report-waiting prompt; a timeout alone cannot
prove physical unplug. Intentional disable, switching, OSD suspension, firmware
pause and an unavailable physical port retain their respective states. USB and
passive SNAC do not infer controller presence. Diagnostic history is retained.

## Adapter and port availability

**LLAPI setup** offers **BlisSTer 2P** or **GPA Adv. 1P**.
The GPA level-shifter connection uses P1 and forces Extended ACK for Enhanced;
the driver revision remains a separate choice. See the [adapter/port table](docs/ADAPTERS.md).

For a classic SNAC adapter with one physical port, choose **Classic 1P** in
**SNAC setup**. This also distinguishes single-port NES/SNES wiring from a
compatible dual adapter. It limits native polling to P1 and shades P2; the
absence of a pad in a dual adapter does not change its port capacity.

A physical slot unavailable in the selected configuration is shaded and labelled
on the main screen. It shows no stale controls or measurements, and its autofire,
calibration and motor actions are disabled. The same behavior follows the native
SNAC reader's actual port capacity. **P1 input / P2 input** remain selectable on the main menu: MiSTer USB can
still use P2 independently of a one-player native adapter. Changing back to a
compatible two-player configuration restores P2 after the bus handoff.

The included firmware helper is explicitly **BlisSTer-only**; new firmware
actions are blocked for GPA/SNAC. GPA firmware flashing requires its own
programmer/package and is not included in this revision.

## Native SNAC reader scope

The [SNAC coverage and wiring guide](docs/SNAC.md) lists the experimental native
readers, adapter types, physical-port limits and pinned reference sources. Choose
the USER I/O mode, protocol and matching adapter explicitly. The standard
seven-bit interface supports the listed classic readers, dedicated PSX dual-port
wiring and N64 four-port wiring with two displayed ports at a time. N64 through
the classic/mini route is limited to one physical port.

SNAC takes exclusive ownership of USER I/O, so both LLAPI hosts are suspended
until a quiet handoff completes. A USB slot can remain active independently.
The illustration identifies the selected protocol; a passive sample does not
establish that a controller is connected. **NORMALIZED** shows the converted
control bits, while the native report remains separate. Native SNAC rumble,
memory-card/Pak operations, lightgun position tests and an eight-signal SNAC8/DB9 mode are not
implemented. Physical tests of the exact adapter/cable/controller remain pending.

**SAMPLING ONLY** means that the reader has samples without evidence of a
connected pad. **VALID SAMPLES** indicates that presence evidence is available.

Earlier simulation examples include the [SNES/USB dashboard](docs/controller-lab-1.1.1-snac-snes-usb.png),
[PSX native reports](docs/controller-lab-1.1.1-snac-psx.png),
[N64 bank 3/4](docs/controller-lab-1.1.1-snac-n64.png) and
[SNAC OSD](docs/osd-snac-main.png). These use synthetic input data, not physical hardware.

## What stays on the main screen

| Area, repeated for P1 and P2 | Information |
| --- | --- |
| Link and identity | LLAPI ID/name/modes, selected SNAC protocol and its reply/connection evidence where available, or generic USB state |
| Selected configuration | USER I/O ownership, SNAC protocol/adapter/bank, USB source, and independent LLAPI driver/guide/firmware-map choices |
| Controller drawing | LLAPI identity/manual guide or selected SNAC protocol; USB always generic |
| Buttons | Full 32-bit value, raw offsets, and three-character names where the selected source/map has documented assignments |
| Analog data | Eight LLAPI analog bytes plus raw HAT; USB sticks, triggers, paddle and spinner; adjusted values, observed ranges and bars |
| Analog settings | Calibration, center-capture validity, deadzone, inversion and stick swap |
| Measurements | LLAPI reports/intervals/age/faults/type changes; USB observed state changes and change intervals/age, labelled separately |
| Autofire | Selected raw bit, Off/Hold, rate, raw input, generated output, arming state, presses, generated pulses and press interval |
| Rumble | Legacy/Enhanced/USB exercise, selected parameters, request state and result; driver error and command count where available |

A pressed button lights its documented corresponding control and clears on
release. A 32-bit activity strip covers raw inputs on every illustration.
Auto gives each documented button or axis its label when the two references
agree. Remaining fields keep their numeric labels. Invalid data clears highlights.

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
| Enhanced 1.3 EXP | Separate candidate with a continuous bus-idle check before every opcode/parameter frame and bounded blocked-bus recovery |
| Enhanced polling | Immediate or frame-synchronized, independently per port |
| Enhanced ACK | Extended or standard, independently per port |
| LLAPI test sync | 60 Hz, 50 Hz, the video frame (~59.52 Hz), or no sync; native SNAC polls independently |
| USB/HPS | Standard Main input and rumble interface; independent of LLAPI driver selection |

P1 and P2 can use different driver revisions. Four parameterized instances
for each Enhanced revision plus Legacy make nine selectable hosts per port.
The original 1.2 and Legacy source files remain byte-for-byte unchanged. Exactly one host drives a given port. A change requests
rumble stop, allows up to 300 ms for the active sequence to drain, releases the pins and waits
for both input lines to remain high for 10 ms before enabling the next host.
An unresponsive line can keep the port in its displayed switching state.

Changing driver/revision/poll/ACK profile resets that port's measurements. Disabling,
enabling or suspending a port preserves its counters but invalidates the live
snapshot and the interval baseline. Reconnection does not replay an old manual rumble request or start autofire
from a button that was already held. The separately configured automatic
PSX/N64 detection test can create one fresh request after a qualified session.

## OSD controls

Press **F12 on a USB keyboard**. The **USB / LLAPI / SNAC** section groups the
shared mode, its setup page and the two independent input selectors.

| Main-menu control | Meaning |
| --- | --- |
| User port mode | Select LLAPI or SNAC for the shared native connector |
| LLAPI setup or SNAC setup | Configure the selected mode's adapter and wiring |
| P1 input | Select LLAPI/SNAC, according to the native mode, or USB (MiSTer) for player 1 |
| P2 input | Select LLAPI/SNAC, according to the native mode, or USB (MiSTer) for player 2 |

USB is independent for each player. Both native players share the LLAPI/SNAC
mode; LLAPI on one native player and SNAC on the other cannot run simultaneously.
With both players on USB, the saved native mode does not change their USB source.

| To test | Main-menu choices | Additional setup |
| --- | --- | --- |
| USB controllers | P1 and/or P2 input: USB (MiSTer) | Define joystick buttons in MiSTer Main |
| BlisSTer | LLAPI mode and LLAPI input | LLAPI setup → LLAPI adapter → BlisSTer 2P |
| GPA Advanced | LLAPI mode and P1 on LLAPI | LLAPI setup → LLAPI adapter → GPA Adv. 1P |
| SNAC controller | SNAC mode and SNAC input | SNAC setup → SNAC system and Adapter, plus N64 bank when applicable |

LLAPI starts On for both players, using Enhanced 1.2, immediate polling,
extended ACK and Auto diagrams. **Unavailable** means the current configuration
cannot serve the native slot. Select **USB (MiSTer)** on the same line to use
that player over USB.

The seven detailed pages retain the complete set of controls:

| Submenu | Options |
| --- | --- |
| LLAPI setup or SNAC setup | LLAPI adapter, or SNAC system, adapter wiring and N64 physical-port bank |
| Controller settings | Edit port P1/P2; enable, diagram, LLAPI driver, Enhanced version, polling, ACK, ID table and button map |
| Autofire tests | Off/Hold, any of 32 raw button bits, 5/10/15/20/30 Hz independently per player |
| Analog calibration | Raw/calibrated display, center capture, deadzones 0/2/4/8/16, X/Y inversion and stick swapping |
| Rumble tests | Automatic PSX/N64 test, duration/level, P1/P2 tests and Stop Both; USB Both/Large/Small motors |
| General options | Inputs On/Off, native OSD policy, LLAPI test synchronization, statistics reset and laboratory reset |
| BlisSTer firmware | Protected package check, prepare, RESET confirmation and cancel procedure with the ARM helper |

### Choosing an LLAPI button map

Open **F12 → Controller settings**, choose the player with **Edit port**, then
select **Button map**. **Diagram → Auto** follows the reported controller family.
The button map controls labels and highlights independently.

| Button map | Display |
| --- | --- |
| Auto | Uses shared fields from both references. A hint appears when choosing a reference can resolve more inputs. |
| 3.x or 4.x | Uses that reference's documented buttons and axes for this port. |
| Raw | Keeps the illustration with highlights off. The grid still shows all 32 bits. |

On an **SNES**, Auto can light X and Y together because both references agree
on that combination. To tell them apart, press **X alone**. Choose **3.x** if
the grid shows **B03** or **4.x** for **B02**. If neither matches, inspect the
raw bits before choosing a map. Changing the map leaves the adapter untouched.
Saved 3.x and 4.x choices carry over. The former Unknown setting becomes Auto.
USB and SNAC use their own mappings.

The [archived menu previews](docs/OSD_PREVIEWS.md) show earlier revisions.
Their setup and button-map labels differ from the 1.2.0 menu.

Opening the OSD defaults to continuing native tests so measurements remain active.
The optional suspend policy quiesces the ports first. `USER_OUT[2]` stays
in LLAPI mode while either port is enabled. Data/latch use USER pins 1/0 for P1
and 5/4 for P2; unrelated USER pins remain released. Native SNAC has a separate
global owner and protocol-specific pin routing. USB observation is paused while the OSD is open because Main
neutralizes some USB inputs during menu navigation. This is separate from the
USER I/O Continue/Suspend policy. USB rumble remains explicitly testable from the
OSD.

### Generic USB controllers

USB center capture uses the last observed stick values before opening the OSD,
since Main also stops forwarding stick updates while its menu is open. Leave the
sticks at the intended center before opening the menu. Existing calibration is
retained across the menu pause.

The USB path uses the unmodified official Main and `hps_io`. Configure the core's
buttons through **Define joystick buttons** using the displayed logical controls.
Every USB slot uses the same generic two-stick diagram and logical button
labels; saved branded guides from older releases are ignored. LLAPI guide,
firmware-map and driver controls are disabled for a USB slot. Original
DeviceBuddy USB HID layouts are not applied to Main's processed button bits.

Main supplies 32 mapped bits, both sticks, analog triggers, paddle and spinner.
It does not expose a device name, VID/PID, plug/unplug event or rumble capability
to this core. The screen therefore never calls an idle USB slot "connected"
or a manually selected profile "detected". Two physical devices with identical
Main state cannot be distinguished. See the [exact USB contract and source
revisions](docs/usb-input-contract.md).

### Rumble behavior

**LLAPI auto PSX-N64** defaults to On for LLAPI only. A stable N64 or supported
PSX analog/DualShock identity requests one bounded 250 ms rumble exercise and displays
a three-second per-port notice. N64 requires a Rumble Pak. The notice confirms a
request, not motor movement or accessory presence. USB and SNAC never trigger this test;
its existing explicit rumble controls remain available. Stop, manual testing,
pauses and short link faults cannot repeatedly trigger automatic requests.
`LLAPI auto PSX-N64: Off` disables this feature.

Qualification requires fresh reports spanning at least 250 ms. A change to a
different controller family or at least 500 ms of observed link loss can arm a
new test. PSX digital/analog/pressure mode changes alone do not repeat it, and
the digital PSX ID never starts rumble. Automatic Enhanced tests use raw bytes
`duration=08`, `level=20`; explicit tests retain the operator's own presets.

![Earlier 1.1.1 simulation of PSX and N64 detection notices](docs/controller-lab-1.1.1-auto-rumble.png)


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
**63 historical guide entries plus Auto**. The current OSD exposes
**56 LLAPI/raw manual guides plus Auto**; seven historical branded USB guides
remain in the reference catalogue but USB display always uses the generic map. `controller_maps.json` records factual button and
axis labels, source revisions, firmware distinctions and unresolved mappings.
Neither count is a count of physically validated controllers.

The catalogue includes NES/SNES and NTT keypads, MD 3/6, SMS, Saturn, PSX/DS2,
N64, GameCube, PCE/TG16, NeoGeo, Jaguar, Coleco, Intellivision, Atari variants,
CD32, 3DO, PC-FX, Dreamcast, Wii, Virtual Boy, Vectrex, Pippin, GamePort, paddles,
VAUS, Bally, XE-1 AP, FM Towns, CD-i and specialized guides. The historical
reference catalogue also records PlayStation 4/5, Xbox OG/360/One, Switch and
Mayflash GameCube USB guides; the active USB interface uses one generic diagram.
The [coverage matrix](docs/CABLE_PROFILE_COVERAGE.md) details exact coverage,
manual fallbacks and firmware restrictions.

**Detected ID/name, selected guide, firmware map and transport driver are
independent.** Legacy does not imply firmware 3.x; Enhanced 1.2/1.3 does not imply
firmware 4.x. Among 55 LLAPI families, 20 have identical documented fields,
12 share some fields and 23 share none. Auto compares each button or axis
by index and label. The 32-bit grid remains visible even if the selected
family lacks a map. The optional old ID namespace remains a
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
requires autofire release/repress. A manual guide expires on a new identity or
observed lost-report/reconnect session, and the OSD returns that port to Auto.
Intentional OSD/firmware/driver pauses preserve the current guide. Two controllers
reporting the same type can only be distinguished when an intervening loss is
observed. These are protocol observations, not physical plug sensors.

Pressure queries, memory-card tools, EEPROM tools and DeviceBuddy's USB
configuration windows are not implemented. Firmware updating is a separate
ARM/Linux companion using the existing BlisSTer USB programmer, described below.
It is not a new LLAPI firmware-write opcode.

## Integrated BlisSTer firmware update

The **BlisSTer firmware** OSD page and five dashboard footer rows expose the
prepared updater inside Controller Lab. It uses the official Main and internal
FPGA/HPS UART; the Linux companion performs USB programming. The controller
panels remain visible. Tests and rumble are suspended and all USER pins are
released before the helper link can accept an action.

Install the bundled companion once from **Scripts → llapi_tool_firmware_install**.
The shared helper defaults to **CHECK-ONLY**: opening the core, entering firmware
mode or checking the package never flashes. The existing pinned image is
**3.0.034.1**; the installed version is **UNKNOWN**. Actual flashing remains
behind the explicit `--enable-flash` helper launch option and fresh confirmation
for each RESET hold/release step. The helper also supports the separate
BlisSTerUpdater frontend, with one shared process/UART owner.

An accepted prepare/confirm action keeps the tests held through a mode-switch
change, link loss and ordinary core/OSD reset. Only an acknowledged terminal
helper state can release a possible operation. The USB programmer is allowed
to finish if the interface disappears, and the next port is never started
automatically. Use a keyboard or independently connected USB pad.

[Installation, requirements, package checks and controlled update procedure](firmware/README.md).
Physical flashing and cable/controller compatibility remain unvalidated.

## Build and verification

The published 1.1.1 rounded-artwork predecessor
[`41089ed65db38fa9b6977198ce5862eeb06f6c1d`](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/commit/41089ed65db38fa9b6977198ce5862eeb06f6c1d)
passed FPGA qualification in [run 48258382272](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48258382272),
including all required timing categories and a worst setup margin of
**+0.202 ns**. Those results belong to 1.1.1. Every 1.2.0 release must pass the
same complete compilation and timing gates for its own exact source commit.
Its source identity, original timing reports and binary hash are retained in
the corresponding CI artifacts and distribution receipt. Unchanged ROM capacity
does not establish a new fitted resource or timing result.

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
art_env=$(mktemp -d)
python3 -m venv "$art_env"
. "$art_env/bin/activate"
python3 -m pip install -r Utilities/LLAPI-Tool/requirements-art.txt
bash tests/run.sh
bash tests/run_v13.sh
bash Utilities/LLAPI-Tool/tests/run.sh "$PWD/template-checkout"
python3 Utilities/LLAPI-Tool/build.py --template "$PWD/template-checkout" --compile
```

Use Icarus Verilog for the simulations and **Quartus Lite 20.1.1 Build 720** for
the FPGA. The workflow pins its Quartus container by digest. It runs the existing
Enhanced regression, the new diagnostics/autofire/profile/calibration/rumble
and USB state/rumble tests, real serial fixture tests, profile-switch tests, a complete video raster
test and a top-level test with the official port ABI and a simulation-only HPS
stub. The stub is never part of the FPGA build.

Artwork generation requires **Pillow 13.0.0**, pinned in `requirements-art.txt`.
The generator rejects other versions: ImageDraw can produce different ROM
pixels across Pillow releases even with identical geometry. CI installs the
pin in a temporary virtual environment. Quartus staging needs only Python's
standard library and validates the already generated ROMs by hash and format.

`rtl/controller_art_pixels.mem` stores exactly **860,160 five-bit binary words**,
one five-digit word and LF per line, loaded with `$readmemb` in simulation.
Quartus initializes the same inferred M10K ROM from
`rtl/controller_art_pixels.mif` through `ram_init_file`; the large simulation
initializer is excluded from synthesis. The generated MIF declares the exact
five-bit width and depth. Staging independently checks every MIF address and
value against the MEM, rejecting gaps, overlaps, wider words and incomplete
coverage even if catalogue hashes have been updated. Both files are retained
in the staged source archive. Metadata remains 16-bit hexadecimal; schema 2
uses previously reserved bits for resting control colors without growing the
ROM. The initialization format itself does not change pixel values or latency.

The build records the source commit, template pin, tool version and all three driver hashes,
and packages staged sources, raw reports and a machine-readable timing summary.
The staged project also retains the artwork catalogue, generators, ROM data and
licenses. Generated-asset consistency and ROM loading are checked in simulation;
actual ROM placement, FPGA resource usage and timing require the Quartus build.
It copies an RBF into the artifact only if compilation and all required
multicorner setup/hold/recovery/removal/pulse-width checks pass. Both simulation
and FPGA jobs must pass for a qualified candidate. Build success is still
separate from physical BlisSTer/gamepad validation.

The installation target for a qualified experimental RBF is
`_Enhanced SNAC+LLAPI/_Utilities/Controller_Lab_YYYYMMDD.rbf`.
`YYYYMMDD` is the date of the qualified distribution package.
Launch it directly from **Enhanced SNAC+LLAPI → Utilities → Controller Lab**.
For manual installation, extract the package at the root of the MiSTer SD card.
The Update All distribution uses the same binary and keeps its source and build
evidence in a separate channel directory. The active catalogue retains only the latest Controller Lab RBF.
Legacy and both Enhanced revisions remain options within that single core. Firmware programming requires the separately installed
companion and explicit user steps; loading the RBF does not update firmware. Keep the matching source
archive and identity file with any shared candidate.

The initial test-suite correction in `../../tests/features_tb.sv` changes one stale
expectation: simultaneous asserted LATCH/DATA during an unfinished parameter
write is a premature reply (`E2`) in driver 1.2, not a timeout (`E0`). The
recovery/no-replay assertions remain intact and the driver source is unchanged.

## Credits and licenses

See [NOTICE.md](NOTICE.md) for the original profile atlas, Josh's exact legacy
source, the retained MiSTer Addons / Porkchop button-mask attribution, the pinned
MiSTer system and controller ID sources. The combined diagnostic distribution is GPL-3.0-or-later; its MIT
components retain their notices and the standalone Enhanced driver remains MIT.
