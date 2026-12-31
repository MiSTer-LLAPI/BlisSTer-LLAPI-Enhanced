# 0.4 physical acceptance preparation (experimental)
Generate a private, synthetic single-scope report with
`sh tools/make-visual-fixture.sh /path/to/new-report.spm`. It reads only its
temporary fixture, not the SD card, NAS or user files. Allocation sizes can
vary by host filesystem; record the exact report SHA256 alongside captures.
The three views use the same host generator as the native visual simulation.

## Phase A — stock Main
- Require a current FPGA-01 status of schedulable=true, an exclusive reservation
  clear of Memory Lab/NEO/NAS tasks, and explicit user permission to switch cores.
- Record the current Main and core identities, their hashes and restoration
  procedure; verify the existing 0.4 seed1 RBF against artifacts-0.4/SHA256SUMS
  and all five timing categories. Do not copy over stable Main.
- Load only the pinned RBF, then F12 > Load storage report > the synthetic SPM.
  Capture Blocks, Radial and List; verify six labels, selection, proportional
  bars, treemap dividers, ring hole and allocation strip. Test left/right
  including wrap and up/down selection after the initial scan wait.
- Confirm 240p/288p/480p only on a compatible display/capture setup. Record
  actual observed modes and capture dimensions. A stock Main cannot answer
  live ARM navigation requests: a timeout is not proof of a broken chart.
- Restore previous core and check its actual identity and operation. Record
  failure or missing observations rather than marking them passed.

## Phase B — experimental Main
Separate explicit authorization and reservation required. Use the separately
pinned parent-page candidate in BUILD.md (or a newly qualified candidate);
verify hash and loader compatibility, back up stable Main and core, test live
root/open/back/paging/identity/timeout on a synthetic fixture where possible,
and restore and verify both originals even if a test fails. Do not publish a
stable release or claim hardware qualification from simulation or ARM-only
fixtures.

## Exact-fixture simulation reference
Before transfer, run `python3 tools/render-visual-reference.py report.spm NEW_DIRECTORY`
using the exact synthetic report to be loaded in Phase A. This validates the
SPM2 framing, checksum, markers and expected labels, then runs the real
320x240 compositor testbench on those bytes. The new directory contains
the original report bytes, three PPM reference frames and SHA256SUMS.
Preserve the manifest with the physical captures and compare chart geometry,
labels and selected row (selection index 1). Do not require raw capture hashes
to match simulated PPM hashes: scaling, cropping and colour conversion may
differ. The hashes identify the reference, not hardware correctness.
An existing destination is rejected; invalid reports produce no output.

### Reference reproducibility — 2026-12-31
Independent Mac and Linux-01 fixture generation and simulation produced the
same report and all three PPM hashes:
```
2d16d663e8783c657af295e93afa246c9e2e83201c0a470f32b9fca0dad5d7a8  report.spm
1ae0bc106a612e161a78f62c2f9232931a7967498f858690b84f43bc1f3abd83  view-0.ppm
215853a3402fe88ce47ce786904eb54a1bfaececeaf23b35a73f72888a706456  view-1.ppm
cf0ee0b34422eeefd1f25906f1d9f860eead39939fceb19e3339c5f31d4c0238  view-2.ppm
```
Both hosts rejected a checksum-corrupted report and an existing destination.
No FPGA core or Main was changed; these are simulation references only.
