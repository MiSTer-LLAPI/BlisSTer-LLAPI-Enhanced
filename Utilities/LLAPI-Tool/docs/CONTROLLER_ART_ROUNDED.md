# Controller Lab: rounded native artwork

This review records the native artwork revision validated locally on
**9 December 2026**. It follows the approved direction of simpler surfaces,
rounded grips and discreet contours. The illustrations are generated directly
into the existing indexed atlas; their interactive regions retain the behavior
of the qualified baseline.

## Baseline and qualification status

The comparison baseline is
[`43baf2cf76aec7044f2bab724d018a70b2ee937f`](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/commit/43baf2cf76aec7044f2bab724d018a70b2ee937f).
It completed FPGA qualification in
[run 48241414154](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48241414154).
Its source identity records successful compilation and accepted timing. The
worst setup margin was **+0.202 ns**; hold, recovery, removal and minimum pulse
width also passed in all required corners.

| Source state | Evidence | Status |
| --- | --- | --- |
| Baseline `43baf2c` | Complete FPGA build and timing reports in run 48241414154 | Qualified for that exact source and its earlier artwork |
| Rounded artwork | Baseline comparisons, generator checks, renderer/video simulations and real project staging listed below | Local validation passed |
| Rounded artwork FPGA build | New synthesis, placement, routing and timing results | Pending |
| New rounded-artwork RBF, distribution and physical tests | Matching qualified binary/package and physical controller evidence | Pending |

The baseline timing result is not reassigned to the revised ROMs. The same
storage capacity and renderer do not substitute for compiling the new source.

## Visual scope

![Six native controller illustrations with rounded casings](controller-art-visual-draft.png)

The review board presents the following six models at an integer 3× zoom of
the native 160 × 64 output:

| Art ID | Model | Visible change |
| --- | --- | --- |
| 3 | SNES | Rounded ends and lower cutout, with a simpler front surface |
| 6 | Mega Drive 6-button | Continuous curved shell and softer grips |
| 10 | PSX / DualShock | Rounded grips and a cleaner connection between the control areas and casing |
| 8 | Saturn digital | Smoother shell transitions around the unchanged six-button layout |
| 12 | Nintendo 64 | Three rounded grips around the original controls |
| 13 | GameCube | Rounded casing and integrated lower stick areas |

The associated SNES NTT, Saturn Analog and PlayStation variants receive the
same treatment. Other families use the quieter common casing finish while
retaining their characteristic forms, including deliberately rectangular
controllers. Decorative cable strokes and several redundant casing labels
have been removed. Family colors and the existing control symbols remain.

The [pressed review board](controller-art-visual-draft-pressed.png) shows the
same six with mapped digital controls activated. The
[complete gallery](controller-art-gallery.png) contains the 83 illustrations
and the empty RAW entry at integer 2× zoom. The
[additional released](controller-art-visual-draft-more.png) and
[pressed](controller-art-visual-draft-more-pressed.png) boards cover eight more
families.

These are native pixel illustrations. Curved source geometry improves the
silhouette at 160 × 64; individual pixel steps remain visible when enlarged.
The approved high-resolution style study guided the shapes, without making
its gradients or vector-like edges a specification for the FPGA output.

## Preserved input and storage contract

Comparison with `43baf2c` found **zero differences** in the live-zone masks and
the resting RGB values of the control slots. Every control keeps its canonical
identity, slot order and geometry. Axis descriptors, including marker positions
and radii, also remain exactly unchanged. Static casing pixels and some static
palette values change; the controls that respond to input retain their colors.

| Contract | Rounded revision |
| --- | --- |
| Atlas entries | 84 slots: 83 illustrations and one empty RAW entry |
| Native dimensions | 160 × 64 per slot |
| Pixel storage | Five bits per texel; 860,160 words |
| Metadata storage | 32 × 16-bit words per slot; 2,688 words total |
| Per-art palette and controls | Eight RGB24 entries and at most 24 control zones |
| Live digital highlight | Existing cyan `#59D8DB` |
| Supported analog highlight | Existing `#FFC07D` |
| Frame preparation | 233 clocks for the pair of ports |
| Pixel request-to-RGB latency | One clock, with the existing raster alignment |

Curve evaluation occurs in the Python generator. The FPGA consumes the same
indexed ROM format and the same pre-resolved color-table renderer as the
baseline. There is no new runtime curve, lighting or scaling operation, and
the atlas and metadata capacities do not grow. Actual fitted resources and
timing still require the new FPGA build.

## RTL captures

The following are fresh **640 × 480 captures of the real RTL renderer** with
deterministic synthetic inputs. They were generated from the rounded-artwork
working tree based on `43baf2c`, rather than the unchanged baseline checkout.
PNG encoding preserved the RGB pixels from the simulator's PPM output.
The [validation and capture record](controller-art-rounded-validation.json)
identifies the inputs by hash and records `source_dirty: true` at execution
time, along with the capture arguments and RGB checks.

| Capture | Scene | Testbench stimulus |
| --- | --- | --- |
| [Rounded dashboard](controller-lab-rounded-simulation.png) | Revised native artwork alongside the generic USB slot | `+USB_SECOND +DIAGRAM_PREVIEW +CAPTURE_ONLY`, frame 1 |
| [Native PlayStation](controller-lab-rounded-psx.png) | Revised PlayStation artwork with native SNAC reports | `+SNAC_PSX +CAPTURE_ONLY`, frame 1 |
| [Classic SNAC 1P](controller-lab-rounded-snac1p.png) | Single native port with P2 shaded and unavailable | `+SNAC_SINGLE +CAPTURE_ONLY`, frame 1 |

The unavailable P2 region in the single-port capture was also compared with
the baseline capture: **116,736 pixels compared, zero differences**. This
checks the displayed disabled panel; the separate adapter regression below
checks configuration transitions and stale-state suppression.

These captures document the simulated appearance. They are not photographs of
physical controllers, latency measurements or evidence of a new FPGA fit.
The `+CAPTURE_ONLY` runs are used to produce images; their output is separate
from the complete regression results below. Earlier `controller-lab-1.1.1-*`
images remain records of the preceding artwork state.

## Validation

The following checks passed on the rounded-artwork sources:

| Check | Observed result |
| --- | --- |
| Baseline comparison | Live-zone masks, ordered controls, axis descriptors and resting control RGB unchanged across all 84 slots |
| Artwork generator `--check` | 84 slots, 83 illustrations, 860,160 pixel words and 2,688 metadata words; generated assets consistent |
| Controller-map generator `--check` | PASS |
| `art_select_tb` | 2,328 checks; both ID namespaces, manual guides, generic USB and live identity transitions |
| `art_palette_tb` | 2,686 RGB checks across all 83 illustrations; schema-2 colors, all 24 indices, fallback, frame stability and pixel latency; 233 preparation clocks |
| `art_axes_tb` | 114 RGB checks; stick movement, frame stability, clicks, trigger distinctions and validity/map gates |
| `snac_art_tb` | 715 checks across all 13 selections; physical-button mappings, native PSX modes, analog slots and invalidation |
| `art_render_tb` | Bodies, unknown maps, press/release, validity, frame identity and shared-ROM port alignment |
| Complete `video_tb` | Raster, 25 MHz pixel enable, blanking, reset, frame snapshots, port isolation and firmware footer |
| `video_tb +ADAPTER_PORTS` | Raster/pixel enable, frame-coherent BlisSTer → GPA → BlisSTer, full shaded RGB, hidden stale controls/tests and P1 isolation |
| Real project staging | Generated assets validated in the staged project; staged generator check passed |
| Staged `art_render_tb` | PASS without the repository-only simulation path macro |

The [machine-readable validation record](controller-art-rounded-validation.json)
preserves these results and their scope. This is the requested HDL subset plus
the complete video and adapter scenarios; the entire standalone and Enhanced
regression suites were not rerun in this local validation. A new complete CI
run, Quartus compilation, RBF generation and distribution qualification remain
required. Physical adapter/controller tests and firmware flashing remain unvalidated.
The 83 illustrations do not imply additional native SNAC protocols or new
verified mappings; see the [coverage table](CONTROLLER_ART_COVERAGE.md).

## Reproduction

Use the pinned **Pillow 13.0.0** environment described in the
[build instructions](../README.md#build-and-verification):

```sh
python3 Utilities/LLAPI-Tool/tools/generate_controller_art.py --review-board
python3 Utilities/LLAPI-Tool/tools/generate_controller_art.py --check --review-board
python3 Utilities/LLAPI-Tool/tools/generate_controller_maps.py --check
```

The [artwork development document](CONTROLLER_ART_VISUAL_DEVELOPMENT.md)
describes the unchanged metadata schema, ROM initializers and renderer pipeline.
