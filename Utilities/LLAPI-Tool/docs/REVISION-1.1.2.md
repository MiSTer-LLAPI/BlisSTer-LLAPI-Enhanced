# Controller Lab 1.1.2 — organized menus and Saturn artwork

## Navigation

The root OSD now opens seven pages in this order:

| Page | Purpose |
| --- | --- |
| Connections | Native LLAPI/SNAC mode, adapter and SNAC protocol/bank |
| Controllers | One editor for the independently configured P1/P2 slots |
| Autofire | Separate P1/P2 generator, raw bit and frequency settings |
| Analog | Separate P1/P2 display calibration and axis adjustments |
| Rumble | Duration/level/motors, test actions and Stop Both |
| Options | Inputs, native OSD policy, LLAPI synchronization, statistics and reset |
| Firmware | Existing protected BlisSTer firmware procedure |

Tests and System separators make the root easier to scan. Labels and values are
shortened to fit the official Main OSD. Native Main still provides the Back/Exit
navigation; no custom Main binary is required.

`Controllers > Edit port` selects the fields shown on that page. It uses the
previously unused status bit 99 and mask F. All existing option and trigger bits
retain their meanings and value ordering. Switching the editor does not change
either port's source, enable state, guide, driver or test configuration.

P2 Source remains accessible with GPA Advanced 1P and one-port SNAC adapters.
Choosing USB therefore restores an independent P2 input. Native operations keep
their existing unavailable-port guards. GPA retains the forced Extended ACK.
Firmware interlocks and the route to cancel an active operation are preserved.

`Button map` is the shorter label for the existing Unknown/3.x/4.x firmware
button-layout reference. `LLAPI sync` selects test synchronization; it does not
change the video output frequency. USB observation still pauses while the OSD
is open, independently of the native-port Continue/Suspend setting. Analog
calibration affects the diagnostic display only.

See the [main-menu preview](osd-main.png),
[P1 editor](osd-controllers-p1.png), [P2 editor](osd-controllers-p2.png) and
[preview methodology](OSD_PREVIEWS.md).

## Saturn

The Saturn Digital casing is more compact, with a shallower lower concavity and
a clearer static d-pad rim. Saturn 3D has a fuller rounded casing and a more
distinct analog-stick rim. Both remain native 160 × 64 illustrations within the
existing five-bit atlas.

![Exact native Saturn comparison](controller-art-saturn-before-after.png)

Only artwork IDs 8 and 9 are changed. Live-zone masks, control bindings, analog
descriptors and resting control colors retain their previous values; the other
82 atlas slots are unchanged. The static outlines do not add controls or change
input mappings. The [comparison report](controller-art-saturn-validation.json)
records the checks, source baseline and asset hashes.

## Build and installation identity

The build version, OSD metadata and dashboard footer identify this revision as
1.1.2. Legacy, Enhanced 1.2, Enhanced 1.3 EXP, native SNAC and the existing
firmware helper keep their prior functionality.

A distributable binary requires the unchanged full simulation, bounded diagram
synthesis, complete Quartus build and all five multicorner timing categories.
The previous 1.1.1 build's timing/resource figures do not qualify this source.
Each package preserves its exact source commit, original reports and binary hash.

A second release on the same calendar day may retain the same dated RBF filename.
The updater catalog's content hash, the package's version/source receipt and the
installed RBF hash distinguish 1.1.2 from 1.1.1. Historical updater/manual archives
are retained under distinct paths; only the latest binary belongs in the active
catalog. Software validation and installation checks do not replace physical
controller, cable, rumble or firmware-programming tests.
