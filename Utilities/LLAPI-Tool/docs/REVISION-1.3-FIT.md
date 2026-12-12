# Controller Lab 1.3 — FPGA fit iteration

On 2026-12-12, run 48978095346 (73b6020) passed simulation and synthesis but failed
Quartus 20.1.1 Fitter error 170012: 4339/4191 LABs, 43175/41910 ALMs, 4934400/5662720
RAM bits and 38/112 DSP blocks. No RBF, no timing report; failed fitter's RAM block
count is not a valid placement result. Prior candidate needed 4325 LABs.

This iteration changes only stick extrema and the video character/decimal read
path. At 50 MHz, eight previously visited sector peaks are scanned between 1 ms
samples; two minima and their index permit the same result on the next sample
edge, including ties. Maximum peak is monotonic. The parallel reduction is
retained for sample intervals shorter than nine clocks. No diagnostic function
or sample rate is removed. Video selects the same BCD metric by display mode and
row once, shares its ten-digit read path, and bounds the text character shift
to the actual raster column/length range. The original modes, labels, artwork,
input paths, firmware protections, pinned template and CI gates remain.

Local evidence:
- Original-reference fallback: 92,249 cycles identical.
- Serial path at shortest supported 9-clock interval: 616,537 cycles identical,
  including all 65,536 X/Y pairs, invalidation, pause, timestamp wrap and bounds.
- Renderer reference: 211,200 character/color/font probes across four views
  and eight states, both ports, distinct 32-bit counters, all raster cell
  locations (including blanking); identical.
- New standalone serial fixture checks ties, minimum re-selection, pause,
  validity and config/type invalidation. Existing targeted 1.3 video tests,
  stick/performance, 31 Python tests and art/map generation passed.
- Mac Icarus elaboration errors for snac_classic_tb and core_link_tb are
  identical on 73b6020 and this revision; Linux CI is authoritative.
- Reproduce reference checks with tools/test_fit_equivalence.sh and
  tools/test_refine_equivalence.sh (baseline Git objects required).
- Fit and multicorner timing remain unproven until the new CI completes.
  No native SNAC motor commands, driver changes, hardware installation,
  release or Update All changes. 1.2.0 remains untouched.
