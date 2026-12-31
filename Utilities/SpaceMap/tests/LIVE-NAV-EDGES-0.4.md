# Live navigation edge regression (0.4, experimental)

31 December 2026: Icarus Verilog simulation on Linux-01 and MacBook Pro, independently, both exit 0.
RTL live_nav.sv SHA-256: e287c8715a3c614c269e3e7b4cc1eaa6b9b3b92f0c0de4a02f017882ba3cc04d (identical on both).
Test: 102ab9e237687ddf18f520b2e366b35ab7d26a29ff06fb17dd84502d4696a4ab.

Both runs: PASS live nav edges: 6 single-cycle requests, 959 frame boundaries, 36 selection steps, exact timeout, held keys, OSD and reset.

Checks: boot only at a frame boundary; opposite keys suppressed; OSD-held keys do not replay; held selection and page keys do not repeat; timeout at exactly 300 non-download frames; 350 in-progress download frames do not consume timeout; response clears waiting at frame boundary; invalid-report enter/page suppression; retry and reset while waiting.

Standalone: iverilog -g2012 -s live_nav_edges_tb -o /tmp/nav-edges.vvp rtl/live_nav.sv tests/live_nav_edges_tb.sv; vvp /tmp/nav-edges.vvp
Integrated in tests/run-live.sh. No RTL, ARM Main, RBF, timing or release change. FPGA-01 status observed 04:41 UTC: diagnostic, schedulable=false. This is simulation evidence, not physical validation or a live transport test.
