# Space Map 0.4 — compositor regression, 2026-12-31

Source baseline: 2106dd87e30693f462c0b53a58a532b68f1dedc4.
Tested independently with Icarus Verilog on Linux-01 and macOS.
Both returned PASS: 8,200 pixel checks, all 36 SPM2 tile codes and 9
legacy palette colours, text isolation, donut symmetry (2,356 coloured
pixels), and allocation/list bar thickness. Test SHA-256:
c878fa140c3f67beca90ca1b3b2179441cac4bfb2c67f6fddce1ee611c303b49.

Run from Utilities/SpaceMap in a full checkout:

    iverilog -g2012 -s visual_palette_tb -o /tmp/spacemap-palette.vvp rtl/spacemap_visual.sv tests/visual_palette_tb.sv
    vvp /tmp/spacemap-palette.vvp

Simulation only; this checks the compositor interface, not the physical
video path, report transport or complete Main/RBF navigation.
No production RTL, Main or RBF change. FPGA-01 remained diagnostic and
unavailable for scheduling at 02:42 UTC. No core swap or NAS operation.
