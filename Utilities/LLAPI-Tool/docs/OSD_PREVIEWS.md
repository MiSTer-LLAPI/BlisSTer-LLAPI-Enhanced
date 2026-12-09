# Controller Lab 1.1.3 visual previews

**OSD images are reconstructed from the actual CONF_STR and official Main font
over a simulated dashboard frame. They are not captures from a running MiSTer.**

## Current menu

The root starts with USB / LLAPI / SNAC, User port mode, P1 input and P2 input.
Seven clearly named pages retain adapter setup, controller settings, autofire,
analog calibration, rumble, general options and BlisSTer firmware. Tests and
System separators group related pages.
The native Main supplies Back and Exit. All pages fit its 15 content rows plus
navigation, with labels and their longest selectable values checked against
28 content columns.

| Preview | Configuration shown |
| --- | --- |
| [Main](osd-main.png) | Direct native-mode/P1/P2 input choices, followed by seven detailed submenus |
| [LLAPI / SNAC setup](osd-connections.png) | Adapter and SNAC system/bank settings |
| [Controller settings P1](osd-controllers-p1.png) | Port 1 selected in the detailed editor |
| [Controller settings P2](osd-controllers-p2.png) | Port 2 selected; independent detailed settings |
| [Autofire](osd-autofire.png) | Generator, raw bit and rate in P1/P2 blocks |
| [Analog](osd-analog.png) | Display calibration and axis adjustments in P1/P2 blocks |
| [Rumble](osd-rumble.png) | Parameters followed by per-port tests and Stop Both |
| [General options](osd-options.png) | Global options, clear statistics and reset |
| [Firmware](osd-firmware.png) | Existing BlisSTer update controls and interlocks |

Each enlarged preview has a corresponding native 640 × 480 PNG. The preview
manifest records the source version, CONF_STR hash, input status, computed menu
mask, original background and output hashes. The current backgrounds are
fresh 1.1.3 RTL captures with synthetic inputs. They do not prove an FPGA build
or a physical controller test.

Controller settings uses status bit 99/mask F to select which port's fields are visible.
The editor does not change either port's configuration. P1 input and P2 input
remain available on the main menu, including when a one-port native adapter
makes P2 unavailable. LLAPI / SNAC setup hides settings for the inactive mode. Firmware actions
retain their original disable masks and the Cancel route remains accessible.

The render model follows the official Main font, option alignment, prefix
processing, highlight and vertical-title rules, with the Template OSD color
composition. It assumes 16 rows and the supplied OSD color setting. Main
settings, replacement fonts, HDMI/VGA scaling and system revision can change
placement or appearance. This Python renderer does not execute Main or the
FPGA OSD hardware.

## Saturn artwork retained from 1.1.2

| Preview | Meaning |
| --- | --- |
| [Resting](controller-art-saturn.png) | Exact native Saturn Digital/3D ROM pixels, enlarged |
| [Pressed](controller-art-saturn-pressed.png) | Synthetic pressed-state display of the same art |
| [Before/after](controller-art-saturn-before-after.png) | Published 1.1.1 baseline and revised native art |
| [Comparison report](controller-art-saturn-validation.json) | Atlas, masks, metadata and fixture checks |

These are code-generated artwork views, not photos or physical input tests.
Only IDs 8 and 9 changed in that revision. The full gallery retains 83 illustrations plus an empty
RAW slot. Live-zone geometry, ordered bindings and analog descriptors are
unchanged.

## N64 artwork revised in 1.1.3

| Preview | Meaning |
| --- | --- |
| [Resting](controller-art-n64.png) | Revised N64 beside the unchanged Saturn Digital, at integer zoom |
| [Pressed](controller-art-n64-pressed.png) | The same ROM art with synthetic mapped inputs |
| [Before/after](controller-art-n64-before-after.png) | Exact previous and current N64 ROM pixels in the same 160 x 64 slot |
| [Comparison report](controller-art-n64-validation.json) | Only art 12 changed; the other 83 textures and metadata records match |

The narrower silhouette gives the N64 a longer central grip and shorter side
grips. New button and stick coordinates retain their original canonical roles.
The single stick still uses ST-X/ST-Y, with no click or additional axis.
The native raster in [the reconnection test](controller-lab-1.1.3-reconnected.png)
shows the new model after a valid LLAPI report replaces the waiting prompt.

## Historical RTL raster evidence

The files named controller-lab-1.1.1-* are historical captures from the real
video testbench with synthetic inputs. They cover the normal MD6/USB dashboard,
unknown mappings, automatic rumble notices, firmware interlocks, native SNES,
PSX, N64, GPA 1P and SNAC Classic 1P. They are retained for provenance.

The files named controller-lab-rounded-* are the published rounded-artwork
baseline's simulated rasters. Earlier OSD images with names such as osd-port1,
osd-port2 and osd-snac describe the earlier navigation and are historical.
Use the current-page links above for revision 1.1.3.

The controller-lab-1.1.3-* raster files exercise the selected-source header and
its unavailable-port variants. The insert-controller raster uses a synthetic
LLAPI report loss while the previously detected type/manual guide remain in
history; its artwork is hidden until valid reports return. USB and SNAC retain
their prior presence semantics. The video tests verify RGB output and coherent
frame changes, not physical plug/unplug events.

## Reproduction and sources

Run tools/render_osd_previews.py --help for its current status/background
arguments. The tool reads LLAPITest.sv and the pinned
reference/main-charfont.json. Generator and OSD tests are included in
tests/run.sh; their output is retained by the Controller Lab CI workflow.

The source attribution and font license are retained in
reference/main-charfont.json and NOTICE.md. The renderer models the official
[Main menu implementation](https://github.com/MiSTer-devel/Main_MiSTer/blob/5771e3e67cca29082bdb8b5e4b33c5109168e25f/menu.cpp).
The FPGA build uses the official Template pinned by build.py.

For a new release, use its exact CI source identity, original timing reports and
package receipt. Menu/ROM previews cannot qualify FPGA fit, timing or physical
adapter behavior.
