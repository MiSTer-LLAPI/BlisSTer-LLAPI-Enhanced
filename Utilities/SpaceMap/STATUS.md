# 0.2 experimental status — 2026-12-30
- 0.1 baseline archive preserved, compiled and passed all timing checks; not physically qualified.
- 0.2 report generator, legacy loader, and maximum 21-page SPM2 navigation simulations passed.
- Seed 1 failed HDMI timing (-0.033 ns); seed 2 compiled and passed all timing checks. Exact RBF and checksum in artifacts-0.2.
- FPGA-01 actual core MEMLXDS: temporary test awaits safe release from Memory Lab. No stable publication.

# 0.3 experiment — 2026-12-30
- Mac and Linux-01 host and HDL simulations passed, including nested folders,
  pagination, symlink exclusion, checksums, OSD suppression and timeout/retry.
- ARM EABI5 scanner and adapter objects compiled on Linux-01.
- Full Quartus and patched Main build in progress on Linux-01. No hardware
  qualification or change to installed MiSTer Main yet.
