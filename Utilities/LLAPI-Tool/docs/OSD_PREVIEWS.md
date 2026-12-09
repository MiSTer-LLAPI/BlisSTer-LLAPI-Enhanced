# Controller Lab 1.1.2 visual previews

**OSD images are reconstructed from the actual CONF_STR and official Main font
over a simulated dashboard frame. They are not captures from a running MiSTer.**

## Current menu

The root contains seven pages: Connections, Controllers, Autofire, Analog,
Rumble, Options and Firmware. Tests and System separators group related pages.
The native Main supplies Back and Exit. All pages fit its 15 content rows plus
navigation, with labels and their longest selectable values checked against
28 content columns.

| Preview | Configuration shown |
| --- | --- |
| [Main](osd-main.png) | Seven submenu entries with Tests/System separators |
| [Connections](osd-connections.png) | Native mode and adapter settings |
| [Controllers P1](osd-controllers-p1.png) | Port 1 selected in the shared editor |
| [Controllers P2](osd-controllers-p2.png) | Port 2 selected; its independent source/settings |
| [Autofire](osd-autofire.png) | Generator, raw bit and rate in P1/P2 blocks |
| [Analog](osd-analog.png) | Display calibration and axis adjustments in P1/P2 blocks |
| [Rumble](osd-rumble.png) | Parameters followed by per-port tests and Stop Both |
| [Options](osd-options.png) | Global options, clear statistics and reset |
| [Firmware](osd-firmware.png) | Existing BlisSTer update controls and interlocks |

Each enlarged preview has a corresponding native 640 × 480 PNG. The preview
manifest records the source version, CONF_STR hash, input status, computed menu
mask, original background and output hashes. Existing 1.1.1 dashboard rasters
used as backgrounds are identified as such; they do not prove a 1.1.2 FPGA build.

Controllers uses status bit 99/mask F to select which port's fields are visible.
The editor does not change either port's configuration. P2 Source remains
available under a one-port native adapter so USB can still be selected.
Connections hides settings for the inactive LLAPI/SNAC mode. Firmware actions
retain their original disable masks and the Cancel route remains accessible.

The render model follows the official Main font, option alignment, prefix
processing, highlight and vertical-title rules, with the Template OSD color
composition. It assumes 16 rows and the supplied OSD color setting. Main
settings, replacement fonts, HDMI/VGA scaling and system revision can change
placement or appearance. This Python renderer does not execute Main or the
FPGA OSD hardware.

## Saturn artwork

| Preview | Meaning |
| --- | --- |
| [Resting](controller-art-saturn.png) | Exact native Saturn Digital/3D ROM pixels, enlarged |
| [Pressed](controller-art-saturn-pressed.png) | Synthetic pressed-state display of the same art |
| [Before/after](controller-art-saturn-before-after.png) | Published 1.1.1 baseline and revised native art |
| [Comparison report](controller-art-saturn-validation.json) | Atlas, masks, metadata and fixture checks |

These are code-generated artwork views, not photos or physical input tests.
Only IDs 8 and 9 change. The full gallery retains 83 illustrations plus an empty
RAW slot. Live-zone geometry, ordered bindings and analog descriptors are
unchanged.

## Historical RTL raster evidence

The files named controller-lab-1.1.1-* are historical captures from the real
video testbench with synthetic inputs. They cover the normal MD6/USB dashboard,
unknown mappings, automatic rumble notices, firmware interlocks, native SNES,
PSX, N64, GPA 1P and SNAC Classic 1P. They are retained for provenance.

The files named controller-lab-rounded-* are the published rounded-artwork
baseline's simulated rasters. Earlier OSD images with names such as osd-port1,
osd-port2 and osd-snac describe the earlier navigation and are historical.
Use the current-page links above for revision 1.1.2.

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
