# Controller Lab 1.3: post-qualification checkpoint — 2026-12-12

Qualified source: bc1e4d1e1a8c1a82326c85f4024fb818a0da9e84.
Run 48998497109, attempt 1; FPGA artifact 16629493507.
https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/actions/runs/48998497109
RBF SHA256: 0a63570d3d97375647c947f3529d4434adddfd3a6ed9085a0ca1332620cbf925.
Original TimeQuest report SHA256: 62eeaedfb64c54130323e3afc1aa097d045c72c0ca5376c35cf3a5e911949856.
Do not replace this RBF or the 1.2.0 branch. No release, Update All or firmware changes.

## Timing coverage review

The four models and five existing timing gates passed, with all 132 reported
summary rows showing nonnegative slack and TNS zero. The full STA report
was downloaded again and its hash matched. Its Unconstrained Paths Summary
lists the following identical setup/hold counts:

| Item | Count |
|---|---:|
| Illegal clocks | 0 |
| Unconstrained clocks | 0 |
| Unconstrained input ports | 11 |
| Unconstrained input-port paths | 67 |
| Unconstrained output ports | 54 |
| Unconstrained output-port paths | 576 |

All seven USER_IO inputs are unconstrained; outputs 0,1,3,6 have no
output-delay/min-max/false-path/skew assignments, and 2,4,5 are partially
constrained. Other ports include HDMI, I2C, SPDIF, LEDs and SDIO. This is
not proof of full external timing coverage. The core SDC derives PLL clocks,
checks the official MiSTer clock group, and retains the system SDC.
Do not hide warnings with blanket false paths. Review each first-stage
synchronizer, registered output and ownership path against fitted endpoints
and each supported adapter's electrical/timing requirements before adding
specific constraints. No constraint changed here.

## Physical qualification checklist (not yet executed)

- Retain 1.2.0 and the exact qualified 1.3.0-dev RBF separately; verify hashes.
- Boot/reboot and verify displayed version, HDMI and 15/31 kHz analog output
  on compatible hardware. Test Classic, Diagnostic, Performance, OSD and menus.
- Test legacy/1.2/experimental LLAPI and USB, all mappings and supported P1/P2
  layouts, unplug/replug, idle, drift/circularity, polling and autofire.
- Test SNAC read-only PSX/N64 with supported adapters and original controllers,
  all applicable ports/banks, source transitions and disconnects. Check bus
  release and pulse widths with a logic analyzer where possible.
- Record board, IO board, adapter, firmware (read-only), controller, mode,
  RBF digest, expected/observed outcome and evidence per test.
- Do not flash firmware or enable SNAC rumble writes from this candidate.
- Missing/failed tests remain open. No distribution or catalog changes until
  physical validation and explicit release approval.

## Isolated experimental SNAC rumble

PSX prototype f8977a2c52bfa7a87c69b8a7732f29b0fd2636e4 was retrieved at its
exact commit and its standalone Icarus simulation rerun: PASS, 105 frames,
14 nonzero polls. This remains a simulation result, not a physical test.
No PSX probe files are linked into this candidate.

N64: new offline checksum experiment tests 2048 aligned and 2048 unaligned
addresses, plus 1536 32-byte blocks (256 uniform, 256 one-hot and 1024
seeded random). Icarus compares against independent polynomial long division,
including known address vectors 8000->8001 and C000->C01B, exact block length,
stalls, reset and extra bytes. Run python3 test_n64_crc.py in the experiment
directory with Icarus installed. No pins, transaction transport or command
generator exist in this module. No CRC match implies device identity.

The documented generic N64 accessory-detection handshake includes writes
before accessory classification. The motor-control address is also used by
other accessory types. Presence or an isolated 0x80 response is not enough
to authorize writes. Keep the N64 wire reader read-only; do not activate
probe or motor writes without a separately qualified identity mechanism and
approved non-destructive negotiation. Future integration must preserve
session ownership, CRC validation, explicit opt-in, bounded stop, stale
reply rejection and unresolved motor risk across disconnect/reset. No claim
of a complete rumble implementation.

References:
- https://libdragon.dev/ref/group__joybus.html
- https://libdragon.dev/ref/group__joypad.html
- https://github.com/darthcloud/cube64-dx/blob/master/notes/n64-observations
- https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/tree/f8977a2c52bfa7a87c69b8a7732f29b0fd2636e4/Utilities/LLAPI-Tool/experiments/snac-rumble

This branch is documentation and offline experiment only. No production RTL,
QIP, SDC, drivers, workflow, firmware, RBF or Update All entry changed.
