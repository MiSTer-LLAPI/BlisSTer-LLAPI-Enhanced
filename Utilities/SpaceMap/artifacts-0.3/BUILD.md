# Experimental artifacts, 2026-12-30
- Core: Quartus Lite 20.1.1, seed 1, all timing checks passed; no physical 0.3 test yet.
- Main: stock upstream db3cdf23b786fbd3732e04306dfa773df059f0f5 plus the supplied host adapter and user_io patch.
- GNU Arm GCC 10.2.1 (10.2-2020.11) x86_64 arm-none-linux-gnueabihf, as expected by upstream Makefile.
- Official toolchain archive MD5 published by Arm: 14f706db78cfb43aafed9056174572b0; downloaded SHA256 102825ae56c9e00142d06f35d2bdd3299edb6060e84a275a25b095e66fd3fc2a.
- Build uses upstream Makefile with the official compiler bin directory first on PATH. The GCC 15.2 cross-build was rejected due to the newer input_event time64 API.
- Main ELF32 ARM EABI5, dynamic linker /lib/ld-linux-armhf.so.3; requires GLIBC through 2.29 and GLIBCXX through 3.4.22.
- Do NOT overwrite stock Main. No runtime qualification, no stable release, no Update All integration.
- Source under GPL-3.0-or-later for new host components; upstream licensing retained. Upstream source can be retrieved at the pinned commit.

## Candidate 7b36b6e — folder totals
- Latest host candidate source commit 7b36b6eaebd4d406025e428edf2b985b606cca64.
- Binary: MiSTer-SpaceMap-Live-0.3-total-7b36b6e, SHA256
  5107639adb9a54b89a957c33b1c595dfd0a86a88b2f4376dfe6e3707dd81b93c.
- Same GCC 10.2.1 / upstream Main pin. Same 0.3 seed1 RBF and protocol.
- Linux-01 native ASan/UBSan tests passed for allocated totals and root
  recovery. Mac host and HDL suites passed. Full ARM Main build passed.
- Original Main candidate retained for comparison. New Main NOT installed or
  physically exercised; FPGA-01 reserved for Memory Lab diagnosis.
