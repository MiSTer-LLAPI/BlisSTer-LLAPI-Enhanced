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
- 0.3 seed 1 FPGA build and timing gate passed: setup +0.448 ns, hold +0.075 ns,
  recovery +3.674 ns, removal +0.263 ns, min pulse +1.122 ns. RBF SHA-256
  2bd1cf4a731da71fc32888103411077f763ab82d899ced197aa6503eceaf1b61.
- Full patched Main cross-build blocked by upstream input_event.time compatibility
  with the Linux-01 toolchain; no patched Main installed.
- 0.2 seed 2 ran on FPGA-01 via stock Main, FPGA manager operating, actual video
  screenshot captured at 320x240. Startup screen confirmed; report navigation
  not yet physically qualified. Memory Lab core was switched with user approval.
- Stock MiSTer BusyBox awk lacked atan2; portable angular approximation fixed
  the scanner, tested on FPGA-01. Real SD report generated successfully:
  7 scopes x 3 views, 20167 bytes, SHA-256
  c1d24fad8afd2e1ec4ca2146bd81ef40d7e4d12b3acea406500087c47c4aae7b.
  Report remains on user's device (private directory metadata not published).
  Opening report via OSD and physical navigation still need confirmation.
- 0.3 RBF and experimental Main built and transferred from Linux-01, hashes
  checked; both retained in artifacts-0.3. Upstream GCC 10.2.1 toolchain
  resolved input_event time64 incompatibility without an upstream code change.
  Main is not installed; physical validation and runtime compatibility pending.
- FPGA-01 stock runtime is glibc 2.31. The experimental Main was staged in
  /tmp, verified by SHA256, and checked with the stock dynamic loader --list.
  All required libraries resolved, exit 0. Temporary file removed. The stable
  Main remained untouched and Space Map Enhanced 0.2 remained operational.
  This is a dependency check, not execution of Main or proof of live navigation.
- Standalone ARM scanner test compiled by GCC 10.2.1 (SHA256
  1d2189a6868fa7dd15d51fae801e6c3d32d1ef1e957aeb338d4554d6b5a763d9)
  ran successfully on physical FPGA-01 using an isolated /tmp synthetic tree.
  PASS nested navigation, pagination, symlink exclusion and checksum; exit 0.
  Core MENU and FPGA manager operating before/after; fixture cleaned up.
  Full Main + RBF 0.3 integration still pending explicit authorization.
- Root recovery correction: clear cached selection, path and page on root access
  failure. Baseline reproduced stale folder opening after root rename/restore
  (exit 3); corrected source passed on Linux-01 with ASan/UBSan and on macOS
  (exit 0). Regression included in tests/run-live.sh. Existing host and HDL
  suites rerun on Mac. ARM GCC 10.2.1 corrected full Main build passed on
  Linux-01, SHA256 0f29f76f69e4ede5e036b18bfa4ec303013054c08c08de81c56304615777ef1f.
  Original 0.3 artifact remains the earlier build. Corrected Main not installed
  or physically executed; FPGA bitstream unchanged. No NAS or FPGA changes.
- Improved live folder accounting: direct regular files, unlisted subfolders,
  and directory allocations now contribute to the folder total; @ represents
  other space. Visible folders are measured first, and remaining folders use
  the same 1.8 s / 100k-entry measurement budget. Partial/estimated totals
  are labelled. New regression covers all three frames, a seven-child folder,
  both pages, standalone files, a leaf, symlink exclusion and checksums.
  All local Mac host and HDL suites passed. FPGA-01 remains reserved for
  Memory Lab diagnosis; no production Main/core or NAS changes.
- Linux-01 ASan/UBSan allocated totals and root recovery tests passed; full
  GCC 10.2.1 Main build for source 7b36b6e passed, new Main SHA256
  5107639adb9a54b89a957c33b1c595dfd0a86a88b2f4376dfe6e3707dd81b93c.
  New candidate retained separately in artifacts-0.3, same timing-qualified
  RBF; no physical integration test while FPGA-01 is diagnostic-only.

# 0.4 visual experiment — 2026-12-30
- Original 0.4 compositor, palette, 3 tabs, selection, grouped charts, true
  weighted treemap with pixel dividers, pixel-clipped donut, allocation strip
  and list bars. Native 320x240 simulated on Mac; screenshots from the actual
  RTL visual module and synthetic host-generated report saved in visual-preview.
- Legacy SPM1/SPM2 loader preserved. New marker and printable tile encoding
  require paired 0.4 host for the enhanced charts. Older reports remain
  viewable with their original data on the new RBF.
- Mac host, HDL loader, live navigation and visual suites passed. Full Quartus
  and GCC ARM build pending; no claim of physical 0.4 validation yet.
- Linux-01 simulation.exit=0; report, live and all three rendered views passed.
- Mac native raster test verified 240p (76800 active pixels/frame), 288p
  (92160), 480p (307200) and safe frame-boundary mode switching.
- Full ARM Main built successfully with GCC 10.2.1; SHA256
  8f61efc08974af237c4cd785d7b38ab1994b2e8416bcd8e67d61de3f4de6ffbd.
  Candidate preserved under artifacts-0.4. Quartus build in progress on
  Linux-01 under the shared GRID hardware compilation lock.
- FPGA-01 diagnostic-only, not schedulable. No physical 0.4 test yet.

- 0.4 seed1 RBF qualified on Linux-01 (2026-12-30 19:09 WET): 0 errors, 65 warnings; all five timing categories passed. RBF SHA256 3b3b91c7e9cbc852605fb5b9e71dcda10872a76ffe906e5a3f1e993b26a70864, verified again on Mac. ARM scanner standalone fixture passed physically at 19:06 without changing MEMLXD2. WINDOWS-01 independently verified the published 0.4 Main hash and three 320x240 PNG dimensions. Artifacts and evidence preserved in artifacts-0.4. FPGA-01 remained diagnostic-only at 19:42. No claim of physical 0.4 RBF or paired Main validation.
- 0.4 host navigation identity regression (2026-12-30): a directory replaced
  at the same name could previously be opened from a stale selection. Root
  and directory identities now include device and inode; changed roots reset
  navigation, replaced selected/active ancestors fall back to their valid
  parent, and measurement checks the listed identity. Existing and new
  regression suites passed on macOS, including all three RTL visual frames.
  Baseline fails the stale selection assertion. No RBF changes; existing
  artifact hashes still refer to the earlier source; rebuilt ARM Main and
  physical integrated testing are separate validation gates.
- Independent Linux-01 ASan/UBSan identity, root recovery and allocated totals
  regression tests passed. GCC 10.2.1 compiled the ARM identity probe and
  rebuilt the complete Main (adapter and session recompiled); maximum referenced
  GLIBC 2.29, SHA256 9a3e2269216b4f410163f5373f507c4525d7e49040c8f85c96a03a468db47c2a.
  Evidence: artifacts-0.4/identity-regression-1b2eb81.txt. New Main remains
  on Linux-01; previous published binary and timing-qualified RBF unchanged.
  No physical integration claim; FPGA-01 remains reserved for diagnosis.
- 2026-12-30: identity-corrected Main candidate transferred from Linux-01 to a separate fresh Mac checkout and verified byte-for-byte by SHA256. Published separately in artifacts-0.4 with source pin and compatibility recorded in BUILD.md; original Main/RBF preserved. FPGA-01 remains diagnostic-only (21:43 UTC); no physical tests attempted. No merge or release.
- 2026-12-30 22:45 UTC: navigation now remembers the originating page at
  each level, including recovery from a vanished/replaced active folder.
  Restored pages clamp to the last available page. Baseline b4397d8 failed
  the new regression; Linux-01 live suite and ASan/UBSan regression passed,
  and Mac native independently passed the parent-page regression. No HDL
  changes. FPGA-01 status 22:41 UTC diagnostic, schedulable=false, external
  SDRAM revalidation_required. No physical load attempted, no NAS change.
