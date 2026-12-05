# BlisSTer LLAPI Enhanced changelog

## v1.3 experimental — qualified idle before every transmit frame

The candidate lives in `rtl/llapi_enhanced_v13.sv`, module `LLAPI_Enhanced_v13`.
A common 3 µs continuous sampled-idle guard prevents starting an opcode or
parameter frame while either line is occupied. Existing bounded recovery and
no-replay command semantics remain. No new firmware opcodes or nominal wire
bit timings are introduced. See [V13.md](V13.md) for precise scope and evidence.

The reviewed 1.2 source and Legacy + Josh source are preserved exactly.
The Tool keeps 1.2 as its default and adds 1.3 EXP independently per port.
The previous release asset and Utilities binary remain available. Driver
versions and adapter firmware versions remain independent.

## Driver v1.2

A core using the optional command interface can retry immediately after a descriptor is rejected with `E1`. The rejection sends no bytes and leaves the post-report command slot available. An accepted request consumes the slot. If the adapter starts replying before the driver has finished sending a payload, the driver reports `E2` for both typed and raw requests. Previously a typed request could appear to succeed despite an incomplete transmission.

## Driver v1.1

Receive-start qualification requires ten consecutive high DATA samples after lead-in. A low sample resets the count. This prevents isolated high pulses from accumulating across gaps while the driver waits for a reply. Poll scheduling, nominal bit timing and the extended ACK window retain their v1.0 settings. No reduction in input latency has been measured for this change.

## Driver v1.0.0

Set `EXTENDED_POLL_ACK=1` on the port connected to a Gamer-Pro adapter. The
initial Poll ACK deadline remains 7 ms. Once ACK starts, the driver allows up
to 40 ms at 50 MHz for the adapter to release it before sending Status. The
standard path remains the default. The 1943 and 1944 Enhanced 2.0 integrations
enable this option on P1 and enable Immediate Repoll on both ports.

On MiSTer, the Gamer-Pro Advanced with the Bliss-Box Level Shifter was verified
in 1943 LLAPI 2P on P1, including identification, movement, firing and button
release. The first measured ACK stayed active for 26.212 ms. Hardware
validation with the original Gamer-Pro and 4-Play Advanced is pending. The
extended ACK handling is available for testing those adapters. Use the
Bliss-Box Level Shifter for the external adapter on the MiSTer USER I/O port.

## Driver v0.5.0 — immediate polling under contention and recovery

A pending auxiliary command can use its post-report slot even when the frame-based poll is due. If the data line stays low before the next poll, the transaction watchdog invalidates the stale report and waits for bus release. Simulations cover mode discovery followed by pressure and resumed polling, plus recovery from a blocked line through a fresh report.

## v0.4.0 — optional immediate re-polling

Enable `IMMEDIATE_REPOLL` per instance to start the next controller poll after a complete report and bus turnaround. Mode discovery and accepted requests take priority. The default retains the previous scheduler for existing integrations. The wire-level regression checks the poll opcode and a 10.0–10.2 µs turnaround window at 50 MHz. See the README for the Contra baseline and the planned 1944 hardware comparison.

## v0.3.1-dev — optional extension transactions

Adds an opt-in command descriptor with bounded parameter and reply sizes. The core can select a firmware-supported extension opcode at runtime. Ordinary polling and typed commands keep their existing interface and deadlines.

## v0.3.0-dev — controller changes and per-port fault history

Each driver instance publishes `TYPE_CHANGED` for one 50 MHz clock alongside
the new complete status report when a valid controller ID replaces a different
valid ID. Initial detection, repeated IDs and reconnection after an observed
loss do not trigger this event. Two controllers reporting the same ID cannot
be distinguished by identity alone. Capture the event in the source clock domain
before transferring it to a different clock.

`LAST_FAULT_REASON[1:0]` retains the most recent reason listed below, including
after successful communication resumes. Sampling `ENABLE=0` clears it to
zero for that port. The existing `FAULT_REASON` still reads zero between fault
events. Each port has independent history.

The first clock after FPGA configuration initializes the port even when ENABLE
is tied high. A scheduled poll waits for an outstanding auxiliary reply or its
timeout. The transaction watchdog gives exactly one outcome at the deadline,
and waiting for bus release does not start another timeout. A new controller ID
invalidates cached modes even when automatic mode queries are disabled.

## v0.2.1-dev — compact fault classification

Adds optional `FAULT_REASON[1:0]`, valid only during `LINK_FAULT`:

| Value | Meaning |
|---|---|
| 0 | No fault event on this cycle |
| 1 | Poll/start/general transaction timeout |
| 2 | Rejected status response (protocol error or complete type-zero status) |
| 3 | Transaction watchdog expired during receive/byte-wait phase |

The code describes the detected condition, not its physical cause. A truncated reply can lead to code 1 or 3 depending on where reception stopped; neither proves unplug. Intentional `ENABLE=0` clears both event and reason. Capture the reason with the fault pulse in `CLK_50M`; use a safe event/mailbox transfer across clock domains.

Two additional RTL register bits; no new timers, counters, receive buffers, opcodes or polling changes. Unused outputs may be optimized away; actual FPGA usage remains a per-core Quartus measurement. Existing complete-packet publication, neutralization and redetection behavior are retained. No reduced-latency or P2 hardware-fix claim.


## v0.2.0-dev — connection telemetry (unreleased)

- Added `STATUS_VALID`: combinational qualification of the existing complete snapshot and link state; no extra validity storage. This is not a physical-presence detector.
- Added single-cycle `STATUS_UPDATE` on complete successful status publication, and `LINK_FAULT` on status errors or transport timeout. Auxiliary-command timeouts may raise LINK_FAULT while STATUS_VALID remains high; cores must not pause on an isolated fault pulse.
- Intentional ENABLE=0 clears telemetry without reporting unplug. Existing per-instance disable/reset remains the supported rediscovery mechanism; no new firmware command or board-reset control was invented.
- Existing atomic snapshots, same-type reconnection mode refresh, timeout neutralization and per-instance recovery retained. No polling schedule or wire timing changes.
- Two event registers added in RTL; unused outputs are eligible for synthesis pruning. No Quartus area or latency improvement claimed. Diagnostic counters deliberately omitted.
- Named-port integrations can leave new outputs open. Positional instantiations must be updated. Telemetry is in CLK_50M; cross-domain consumers must synchronize levels and capture pulses safely.
- 1943 development candidate uses the new source; published cores remain unchanged. P2 hardware issue is not fixed by this change.

The complete version-by-version differences, checksums, compatibility notes and every original commit are recorded in [VERSIONS.md](VERSIONS.md).

## v0.1.0 — 2026-11-02

- Reduced counter widths and redundant snapshot storage, preserving saturation and atomic public outputs.
- Published expanded fault, payload, controller-mode and timing tests; 35 configurations passed in one complete run.
- Optional update for existing integrations; target-core fitting/timing and hardware validation still required. PSX Single RAM remains above capacity. No 1944 P2 fix is claimed.
- Exact snapshot: `5dbb70afa5edea264eb146c5977db53754b869b0`.

## Historical source milestones

Tags below are assigned retrospectively on 2026-11-02. Original code history and v0.1.0 remain unchanged.

- **v0.1.0-alpha.4** (2026-11-01 snapshot): inter-byte receive synchronization fix; no transmit/protocol change.
- **v0.1.0-alpha.3** (2026-10-31 snapshot): automatic modes, optional atomic commands, transport errors and bounded recovery.
- **v0.1.0-alpha.2** (2026-10-31 snapshot): receive-start watchdog and wait-for-release recovery.
- **v0.1.0-alpha.1** (2026-10-31 snapshot): deterministic reset and coherent controller snapshots with original reference/tests.

## Documentation update — 2026-11-02

- Added complete historical version and commit ledger, source comparisons, validation boundaries and future versioning policy.
- Replaced stale local/unpublished follow-up descriptions with version-scoped records. No RTL or test change in this documentation update.
- Driver MIT license and original credits preserved; core integrations retain their own licenses.
