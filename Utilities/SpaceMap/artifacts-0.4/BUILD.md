# Experimental Space Map 0.4 — candidate
- Source commit: 18d5eaf15900a2a111a6d74dd25b5ffa47e3ac91.
- Main pin db3cdf23b786fbd3732e04306dfa773df059f0f5; GCC ARM 10.2.1, official toolchain archive verified earlier in 0.3.
- Full build Linux-01, ELF32 ARM EABI5, dynamic loader /lib/ld-linux-armhf.so.3, GLIBC requires up to 2.29.
- Main candidate SHA256: 8f61efc08974af237c4cd785d7b38ab1994b2e8416bcd8e67d61de3f4de6ffbd.
- Linux-01 host, report, live and 320x240 visual compositor tests all passed. Mac video modes 240p/288p/480p and frame-boundary switching passed.
- RBF Quartus 20.1.1 seed1 full compilation passed on Linux-01, 2026-12-30 19:09 WET: 0 errors, 65 warnings. All five timing gate categories passed, see timing-gate-seed1.txt and fitter-seed1.txt.
- RBF SHA256: 3b3b91c7e9cbc852605fb5b9e71dcda10872a76ffe906e5a3f1e993b26a70864. Independently reconstructed on Mac and verified against Linux-01 digest. Pair only with matching 0.4 Main.
- Standalone ARM scanner fixture passed on physical FPGA-01 at 19:06; MEMLXD2 before/after, FPGA manager operating, exit 0. This does not validate the full Main or RBF on hardware.
- FPGA-01 diagnostic-only at 19:42; no core change, no experimental Main installation in scheduled run, no interruption of Memory Lab or NAS. Full physical visual/navigation integration pending separate authorization and node reservation. No merge or release.

## Host identity candidate — 2026-12-30
- Host source pin: 1b2eb81959aedab52dcde34d4888bac780152acb; validation commit d9e9877f25b297332e14447b2507bf26f7160805. Same upstream Main pin and GCC ARM 10.2.1 as above.
- Separate file `MiSTer-SpaceMap-Live-0.4-identity-1b2eb81`, 1646056 bytes, SHA256 9a3e2269216b4f410163f5373f507c4525d7e49040c8f85c96a03a468db47c2a. Reconstructed on Mac from the verified original candidate and Linux-01 zstd patch; final SHA256 and ELF architecture verified independently. Original Main and RBF remain unchanged.
- Pair with the existing timing-qualified `SpaceMap_Live_0.4_seed1.rbf` (SHA256 above); new charts require 0.4 RBF. No HDL changes in host identity fix. Previous reports remain supported by RBF 0.4.
- Identity, root recovery and allocated totals regression evidence in identity-regression-1b2eb81.txt. This new Main has not been run on physical hardware. FPGA-01 status observed 21:43 UTC: diagnostic, schedulable=false, external SDRAM revalidation_required. No hardware takeover, no stable Main or NAS change. Physical tests require free node and explicit authorization.

## Host parent-page candidate — 2026-12-30
- Source pin: b7a53892b6cf86f77f63a413270e3a13a353ef2e. Same upstream Main and GCC ARM 10.2.1 as identity candidate.
- Separate file `MiSTer-SpaceMap-Live-0.4-parentpage-b7a5389`, SHA256 dc40c93175dc02947666849258df5aba367458ca15b3e0e3ac1b26ffe6b68e01. Reconstructed on Mac from the verified identity candidate via zstd delta; exact SHA256 verified.
- Pair with existing timing-qualified SpaceMap_Live_0.4_seed1.rbf. No HDL changes. Linux-01 live suite and ASan/UBSan, Mac native regression passed. Physical Main/RBF test pending free node and specific authorization. Previous binaries preserved.
