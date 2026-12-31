# Space Map 0.4 — report transport regression

2026-12-31: independent Icarus Verilog runs on Linux-01 and macOS passed against source a44483ba90cf85a9b1ea0d03e64d63d55dd5274d.

- 10 malformed stream cases: magic, checksum, truncation, trailing byte, duplicate/skip address, invalid cell, zero/eight scopes, high address alias.
- Active report preserved during incoming writes and frame pulses; pending bank survives an overlapping rejected download.
- Full readback of all 21 pages at seven scopes; SPM1 to SPM2 and back, reset with pending report and post-reset recovery.
- 32,640 explicit readback cell comparisons per run, plus guards during transfer; zero failures.

Reproduce: `sh tests/run-bundle.sh` or compile `rtl/space_report.sv tests/protocol_atomic_tb.sv` with `iverilog -g2012 -s protocol_atomic_tb`, then run with `vvp`.

RTL SHA-256: e6218deab1beef4d62bb94ee3913b52009690cfda88b618da4695db731d5b381.
Test SHA-256: c4d055641bf1a0feede5d2fcfd7910d21fec82c8bea8542d5588487c54c8b27c.

Simulation only. RBF and Main unchanged. FPGA-01 status at 03:43 UTC: diagnostic, schedulable=false. No hardware takeover, no stable merge/release.
