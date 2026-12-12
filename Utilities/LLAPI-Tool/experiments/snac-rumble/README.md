# Experimental SNAC Rumble: PlayStation transaction planner

**Simulation only.** This module is deliberately outside rtl/ and files.qip.
No change to the production wire readers, fitter candidate, firmware or RBF.
The baseline is 37322ace23be9fe031aaf3376839989429840110 (1.3-fit).

## Scope

One physical port; explicit opt-in and a fresh user request; pad must already
report native ID 0x73. Only the documented PSX analog pad configuration type
and two matching actuator descriptions are accepted by this first experiment.
Digital mode, native 0x79 pressure reports, unknown accessories, other
actuator descriptions and third-party variants are not qualified here.

Protocol reference:
https://psx-spx.consoledev.net/controllersandmemorycards/#controllers-vibrationrumble-control
and its Configuration Commands section. The 4D reply reports the previous
mapping: a second identical transaction verifies the newly programmed map.
The sequence is enter configuration, identify type and both actuators, set
and verify the mapping, exit configuration, zero-motor poll, finite nonzero
polls, then a confirmed zero-motor poll. It does not force analog mode,
lock the Analog button, or access memory cards.

The default request budget is 250 ms, counted from acceptance of the first
nonzero transaction; no new nonzero request is issued after that budget or
after cancellation. A previously accepted transaction may still be in flight.
Stop, quiesce or opt-in revocation cancels the sequence. Negotiation failure
attempts a config exit and zero poll when appropriate. Failure to complete
or accept a transaction times out into a locked state. Ownership/session
loss prevents further requests and never implies a confirmed stop.
Handoff requires an idle planner without an outstanding/config/motor risk.
A successful zero poll is protocol evidence, not proof of actual motor
motion. An unsuccessful stop remains explicitly unconfirmed.

## Integration contract and remaining work

- Abstract cmd_valid/cmd_ready transfers a complete nine-byte frame
  (least-significant byte first); transport must serialize, verify every
  required ACK, report exact reply length and finish or abort on timeout.
  A pending request can be withdrawn before acceptance. No overlapping or
  late/stale reply may be assigned to another request. Per-port session_ok
  must remain coherent through the F3 configuration replies and invalidate
  on actual connection/ownership loss.
- Cold reset is simulation initialization ONLY; it does not establish a
  physical stop. Before any soft reset or source change, the eventual wire
  integration must request quiescence, drain/stop safely, preserve unresolved
  motor risk across reset or forced bus release and report failures. No
  claim that handoff can always be completed after a cable fault.
- Duration and polling are bounded at the request layer; actual bus timing,
  output isolation, dual-port arbitration, reset/handoff, and motor supply
  must be qualified at the pin/adapter layer. The simulation uses scaled
  clock/time parameters and scripted replies, not a physical DualShock.
- Do not connect this prototype to the USER I/O until independent pin-level
  tests and safe ownership/reset behavior are integrated. Verify the exact
  adapter and controller on hardware before enabling any experimental mode.
- N64 accessory identification/CRC and stop logic are a separate future
  probe. No N64 accessory reads/writes added here; never assume a Controller
  Pak is a Rumble Pak.

## Test

Run ./test.sh. 105 accepted transactions, 14 nonzero polls in synthetic tests.
Covers opt-in, unsupported digital ID, both actuators and mapping verification,
invalid/truncated replies, quiesce/cancel, expiry, opt-in revocation,
in-flight stop, unavailable transport, failed stop, loss of session and held
request not rearming. No production Quartus compilation or hardware test
claimed for the experimental module.
