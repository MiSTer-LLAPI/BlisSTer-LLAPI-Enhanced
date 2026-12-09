# Controller Lab 1.1.3 — visible input selection

## Choose the input before opening detailed settings

The main menu opens with **USB / LLAPI / SNAC**, **User port mode**,
**P1 input** and **P2 input**. Each player's source is directly visible and
editable. The native choice is named **LLAPI** or **SNAC**, according to the
shared user-port mode, alongside **USB (MiSTer)**.

USB remains independent for each player. Both native players use the same
LLAPI/SNAC bus mode. With a one-player native adapter, P2 can still select USB.
An unavailable-port note names P1, P2 or both without hiding the source choices.

![Direct input selection](osd-main.png)

## Complete controls with explicit names

| Submenu | Contents |
| --- | --- |
| LLAPI / SNAC setup | BlisSTer/GPA selection, SNAC system, adapter wiring and N64 bank |
| Controller settings | Independent P1/P2 enable, diagram, driver, version, polling, ACK, ID table and button map |
| Autofire tests | Per-player generator, raw bit and frequency |
| Analog calibration | Center capture, deadzone, axis inversion and stick swapping |
| Rumble tests | Parameters, USB motors, per-player tests and Stop Both |
| General options | Global input enable, native OSD policy, LLAPI synchronization, statistics and reset |
| BlisSTer firmware | Existing protected package/update procedure and cancellation |

The port editor retains **Edit port**. Its labels now spell out **LLAPI driver**,
**Driver version**, **Polling mode** and **ACK mode**. **Diagram** replaces
the ambiguous Guide label. All existing option bits, choices and action
bindings retain their meanings. The H9/h9 source aliases are mutually exclusive;
exactly one P1 and one P2 source selector are visible in every state.

Root input choices and complete submenus fit Main's 15 content lines plus the
navigation footer. All option values fit 28 content columns. Firmware
interlocks and the route to cancel an active operation remain available.

## A header that describes the selected inputs

The dashboard identifies the selected P1/P2 inputs, alongside the native
adapter where relevant. Examples include **BLISSTER 2P P1:LLAPI P2:USB**,
**GPA ADV1P P1:LLAPI P2:N/A**, and **USB INPUTS P1:USB P2:USB**. The frame
snapshot keeps the complete header coherent when settings change.

## Waiting for an LLAPI controller

When an enabled LLAPI input has no valid controller report, its drawing area
shows **INSERT CONTROLLER** instead of the previous detected or manually
selected body. A new accepted report restores the identified controller.
The existing host qualifies invalid reports/timeouts; the renderer introduces
no additional polling or transport timer.

The prompt is a waiting state, not independent proof of a physical unplug.
An intentional disable, driver switch, firmware pause or unavailable physical
port retains its own state. USB and passive SNAC do not gain inferred
presence detection. Diagnostic history remains available for examining a lost
LLAPI report segment.

## N64 proportions and controls

The Nintendo 64 drawing uses a narrower casing, shorter outside grips and a
longer central grip. Its thumbstick has an octagonal gate and a small grey cap;
the D-pad, Start, A/B and C buttons are repositioned within the new silhouette.
The small Z test indicator represents the rear trigger. All fourteen canonical
button roles and the single ST-X/ST-Y stick retain their existing meanings.

![Previous and revised N64 drawing](controller-art-n64-before-after.png)

This changes only art ID 12. The other 83 atlas slots, including the accepted
Saturn Digital/3D drawings, retain their exact texture and metadata bytes.
The atlas dimensions, five-bit pixel format and total ROM capacity stay fixed.
The [artwork check record](controller-art-n64-validation.json) records the
independent comparison, MEM/MIF agreement and targeted rendering tests.

The original illustration uses the classic layout shown in Nintendo's
[N64 manual](https://m1.nintendo.net/docvc/NUS/USA/CZLE/CZLE_E.pdf) and the
[official front view](https://assets.nintendo.com/image/upload/ar_16:9,b_auto:border,c_lpad/b_white/f_auto/q_auto/dpr_1.0/ncom/en_US/products/accessories/nintendo-switch/controllers/other-controllers/n64-controller/128577-switch-nso-n64-controller-front-view-1200x675)
as visual references. No reference-image pixels or vendor logos are embedded;
the modern replica's extra controls are not part of this classic N64 diagram.

## SNES casing label

The standard SNES illustration now carries a small **SNES** inscription on its
casing, above Select/Start. It uses the existing pixel lettering and dark static
ink, clear of the live button indicators. The label remains visible while buttons
are pressed. SNES NTT and the other controller drawings are unchanged.

![SNES casing label before and after](controller-art-snes-label-before-after.png)

The [artwork check record](controller-art-snes-label-validation.json) compares
the change against source `031d9164ab9039e8d046e4a8c9c8622855c85d63`: only 37
static pixels in SNES art ID 3 changed. Control zones, mappings, dimensions,
formats, metadata and the other 83 atlas slots remain byte-identical. These
images are ROM renderings, not physical hardware captures. This art revision
requires its own complete build qualification before distribution.

## Scope and qualification

The Saturn refinements from 1.1.2 are retained byte for byte.
The existing Legacy, Enhanced 1.2, Enhanced 1.3 EXP, USB and SNAC transport
paths retain their behavior. The updated source requires its own full CI
simulation, Quartus compilation and multicorner timing qualification before
distribution. Previous fitted results do not qualify this revision.

Current visual files are code-derived previews or RTL simulations with
synthetic inputs, not photographs of a physical MiSTer. See the
[preview methodology](OSD_PREVIEWS.md) and [Portuguese instructions](../README.pt.md).
