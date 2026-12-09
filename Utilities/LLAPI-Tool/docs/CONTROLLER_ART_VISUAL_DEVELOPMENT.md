# Controller Lab: revised artwork source

This is the development source for the revised controller illustrations. The
images below are generated from the indexed ROM and its palette contract. They
are not photographs of a MiSTer, a new RBF, or evidence of FPGA fit. The artwork
is integrated into the pending Controller Lab 1.1.1 candidate. Publishing its
RBF still requires the source, full synthesis, timing and distribution gates.

## Visual changes

All 83 nonempty family illustrations have filled material planes, stronger
contrast against the dashboard, a dark contour and static light/shadow along
their casing and control rims. Rounded shell corners and grip planes are
generated geometrically. The native artwork remains deliberately simplified at
160 × 64; the higher-resolution style study is not a pixel-exact specification.

SNES, N64, NES, GameCube, Dreamcast, Neo Geo, CD32 and Atari examples use distinct
resting colors for their existing controls. The PSX family keeps dark face caps
with colored symbols. Generic USB remains a generic logical pad with N/E/S/W
labels. These are family illustrations, not a claim about a particular
manufacturer or revision. No vendor logos, traced images or new input mappings
were introduced.

The ordered 24-slot control bindings, every live-zone pixel and both axis
descriptors are identical to the previous artwork. Static casing changes do
not shift the places that light up. Digital activation remains `#59D8DB` and
supported analog activation remains `#FFC07D`; their validity and verified-map
gates are unchanged. Static symbols remain visible on activated buttons.

## Native previews

- [Six principal families, released](controller-art-visual-draft.png).
- [The same six, mapped controls pressed](controller-art-visual-draft-pressed.png).
- [Eight more families, released](controller-art-visual-draft-more.png).
- [The same eight, mapped controls pressed](controller-art-visual-draft-more-pressed.png).
- [Complete gallery of the 83 illustrations plus empty RAW slot](controller-art-gallery.png).
- [Intermediate 640 × 480 RTL capture: SNAC SNES and generic USB](controller-lab-visual-draft-snac-snes-usb.png).

Review boards show an integer 3× zoom of fresh 160 × 64 ROM output. The gallery
uses integer 2× zoom. The captured dashboard is a deterministic RTL simulation;
its input state is test stimulus. The final combined candidate captures are
listed in [the revision notes](REVISION-1.1.1.md#visual-evidence), including
the adapter selector and inactive-port presentation.

Run the pinned Pillow generator to reproduce the artwork and boards:

```sh
python3 Utilities/LLAPI-Tool/tools/generate_controller_art.py --review-board
python3 Utilities/LLAPI-Tool/tools/generate_controller_art.py --check --review-board
```

## Metadata schema 2

The pixel ROM remains **84 × 160 × 64 × 5 bits**, and metadata remains
**84 × 32 × 16 bits**. Art 0 is RAW/transparent. Each art retains eight RGB24
palette entries and at most 24 control zones. The extension uses previously
reserved bits; no extra metadata word or atlas plane is required.

| Bit range | Meaning |
| --- | --- |
| 0–191 | Eight RGB24 palette entries, unchanged layout |
| 192–335 | Twenty-four six-bit canonical control identities, unchanged |
| 336–367 | First axis descriptor, unchanged |
| 368–399 | Second axis descriptor, unchanged |
| 400–471 | Twenty-four three-bit idle palette indices, in the same slot order as controls |
| 472 | Extension enable: 1 selects each slot's idle index; 0 selects legacy palette 7 for every zone |
| 473–511 | Reserved; generated and staged schema-2 records must contain zero |

Pixel values retain their original meaning: 0 is transparent, 1–7 are static
palette references, and 8–31 identify control slots 0–23. An enabled zone may use
palette index **0** for its resting RGB and is still opaque, because its stored
pixel value is 8–31. This is separate from transparent pixel value 0.

The renderer accepts old zero-padded metadata without changing its resting
palette-7 behavior. Flag 0 also ignores a nonzero extension payload. New
schema-2 catalogues declare `zone_idle_palette` for every art. The staging gate
validates the applicable schema-1 or schema-2 padding/enable/index contract
independently of the generator and file hashes. The current build requires
the four-asset inventory, including MIF, for either metadata schema. An original
three-file schema-1 catalogue must therefore be regenerated before using this
build. The separate distribution qualifier still accepts original historical
schema-1 receipts with their three-file inventory.

The generated five-bit MEM is the simulation initializer. Quartus initializes
the same pixel array from a MIF via `ram_init_file`; synthesis excludes the
large `$readmemb` initializer. Both are generated from the same texel sequence,
and the staging gate independently compares all 860,160 addresses and values.
MIF ranges must provide complete, ordered coverage without overlaps or gaps.
This changes initialization only, preserving the read pipeline and latency.

## Renderer and timing scope

Shell lighting is baked into ROM texels; there is no runtime lighting or
gradient calculation. The renderer retains the 72-bit resting-color metadata
per port and resolves all 32 texel colors during frame preparation: eight body
colors and 24 control-zone colors. Pressed cyan has priority over the analog
highlight, and an invalid or unknown mapping uses the resting color.

The pixel path selects an already resolved RGB24 color directly with the
five-bit texel. It no longer cascades zone subtraction, resting-index selection,
palette selection and pressed/analog overrides after the atlas ROM. Moving
analog markers retain their existing final overlay and transparency rules.
The two color tables declare 1,536 bits and replace 96 pressed/analog cache
bits, a net increase of **1,440 declared cache bits**. This is not a fitted
FPGA-register/resource result.

It loads metadata words 0–29 instead of 0–24. The testbench measures **233
preparation clocks** for the pair of ports, within the existing 300-clock
blanking budget. The five added words per port account for 30 extra clocks
(0.6 μs at the 50 MHz test clock). Color resolution reuses the existing
24-control pass and adds no preparation states. Pixel request-to-RGB latency
remains one clock, with unchanged text/raster/sync alignment.

The complete build of `1369827e4da73959dff4f0b618a9ba73661ca06d`
([run 48204574922](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48204574922))
recovered the screen-buffer RAM inference and passed the Fitter. Its setup
margin was -0.076 ns on the atlas-ROM-to-color path, so it did not qualify an
RBF. Resolving colors during preparation addresses that path; synthesis fit,
routing and all five timing categories still require a new complete build.

## Validation completed for the artwork change

The comparison baseline is commit
`a5554d5e6657b9a5fa4a39dc0ac19e179bbaf3d8`.

| Check | Result |
| --- | --- |
| All 860,160 texels compared against the baseline | Every live-zone mask is exactly unchanged |
| Catalogue identity and geometry | Art IDs, names, ordered controls, Auto IDs, manual profiles and axis descriptors unchanged for all 84 slots |
| Original metadata bits 192–399 | Identical canonical controls and axis descriptors for every art |
| Static artwork coverage | All 83 nonempty illustrations restyled; dimensions and word counts unchanged |
| `art_palette_tb` | PASS: 2,686 RGB checks; all 83 illustrations; eight independent family-color references; all 24 indices, palette 0, legacy fallback, port isolation, frame stability and one-clock output |
| `art_axes_tb` | PASS: 114 RGB checks; sticks, clicks, trigger distinctions, invalid reports and unknown-map gates |
| `snac_art_tb` | PASS: 715 checks; all 13 protocol selections, PSX mode variants, native press/release and analog/invalidation cases |
| `art_render_tb` | PASS: bodies, unknown mapping, press/release, validity, frame identity and shared-ROM port alignment |
| Staging metadata gate | Legacy schema 1 and schema 2 accepted; missing enable and nonzero reserved padding rejected even with a matching file hash |
| Generator regeneration and whitespace check | PASS |

The new RGB test observes the renderer's real outputs. Its compatibility cases
modify ROM stimulus records only; they do not force the renderer's cache,
state, enable or output. The complete CI suite and physical controller tests
were not run as part of this isolated artwork task.

The [coverage table](CONTROLLER_ART_COVERAGE.md) distinguishes the 83 pictures
from the implemented native SNAC protocols. No new SNAC protocol is implied by
this visual revision. Distribution qualification must understand the new
metadata contract before it can qualify a binary built from these sources.
