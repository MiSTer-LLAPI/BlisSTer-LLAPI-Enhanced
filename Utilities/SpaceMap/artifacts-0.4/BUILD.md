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
