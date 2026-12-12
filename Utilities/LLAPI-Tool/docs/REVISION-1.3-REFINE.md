# Controller Lab 1.3 development — artwork and diagnostic refinement

Baseline: e9f7be9ad0805f5162d62638eb5c2cc786ad4c69.
Separate branch preserves the first development build and the published 1.2.0.

## Changes
- Refine the original Jaguar, Amiga CD32, Dreamcast and Dreamcast Wireless
  casings using continuous curves. Native ROM pixels changed: 473, 713, 684,
  684 respectively; other 84 slots are identical. All 88 metadata records,
  active-zone masks, resting colors, control assignments and axes are identical.
- The accepted interval window is bounded by MAX_GAP_US before truncation.
  For the default 1,000,000 us limit, internal min/max operands narrow from
  32 to 20 bits and the accumulator from 36 to 24 bits. The timestamp,
  rejection comparison and external 32-bit measurements remain unchanged.
- The eight-sector peak extrema use a balanced three-level comparison tree
  rather than an ordered reduction chain. Exact behavior, no added cycle delay.
  Fitter/timing data are necessary before claiming an actual resource or speed gain.

## Reproducible evidence
- `tools/test_refine_equivalence.sh` (requires baseline Git object): 92,249
  cycle-by-cycle comparisons, all 65,536 8-bit X/Y pairs, randomized validity,
  pause, configuration, clear, reset and event sequences; timestamp wrap,
  exact accepted gap boundary and expiration. 81,029 timing-ready cycles
  and 25,297 cycles with complete sector coverage. All outputs identical.
- Performance and stick-health unit fixtures passed, 2,890 palette/RGB checks,
  114 analog/RGB checks and 31 Python tests passed locally.
- Atlas generation and independent comparison: exact metadata and live masks
  for every slot; only IDs 17, 26, 29 and 68 have changed static pixels.

![Before and after from actual ROM](controller-lab-1.3-refined-art.png)

No SNAC rumble wire commands are enabled. No changes to transport drivers,
hardware, firmware, the 1.2.0 branch or the Update All distribution. A complete
Linux/Quartus build, comparison of resources/timing, and physical validation
remain mandatory. The prior 1.3 development run is not evidence for this commit.
