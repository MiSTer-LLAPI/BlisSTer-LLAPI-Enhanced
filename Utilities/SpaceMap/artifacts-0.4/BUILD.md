# Experimental Space Map 0.4 — candidate
- Source commit: 18d5eaf15900a2a111a6d74dd25b5ffa47e3ac91.
- Main pin db3cdf23b786fbd3732e04306dfa773df059f0f5; GCC ARM 10.2.1, official toolchain archive verified earlier in 0.3.
- Full build Linux-01, ELF32 ARM EABI5, dynamic loader /lib/ld-linux-armhf.so.3, GLIBC requires up to 2.29.
- Main candidate SHA256: 8f61efc08974af237c4cd785d7b38ab1994b2e8416bcd8e67d61de3f4de6ffbd.
- Linux-01 host, report, live and 320x240 visual compositor tests all passed. Mac video modes 240p/288p/480p and frame-boundary switching passed.
- RBF Quartus seed1 build ongoing. Do not deploy the 0.4 Main with older RTL.
- No stable Main replacement or physical test. FPGA-01 is reserved for Memory Lab.
