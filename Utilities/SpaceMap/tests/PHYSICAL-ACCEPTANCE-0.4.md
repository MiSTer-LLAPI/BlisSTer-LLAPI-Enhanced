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
