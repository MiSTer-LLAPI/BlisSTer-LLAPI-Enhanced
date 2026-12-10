# Controller Lab: experimental native SNAC inputs

This document describes the experimental native-reader integration in
Controller Lab 1.2.0. A menu entry, illustration or passing simulation does not
qualify a physical adapter. The final source, full FPGA build and hardware tests
must be recorded separately; physical validation is pending.

SNAC uses the MiSTer **USER I/O** signals. It is separate from the LLAPI protocol
used by BlisSTer and from USB input supplied by Main. The socket's USB-shaped
connector does not make it an ordinary USB port. See the [official I/O-board
description][io-boards] and [controller documentation][mister-input].

## Reader coverage

The [classic protocol reference](SNAC_CLASSIC_REFERENCE.md) records the pinned
sources, full seven-pin routing, timing, native report packing and electrical
limits for the eleven classic selections, with portable test commands.

Set **User port mode** to **SNAC**, then open **SNAC setup**. Choose the
system and the adapter that matches the wiring. The menu offers **Classic / Mini**,
**PSX 2P**, **N64 4P** and **Classic 1P**. If the native player shows
**Unavailable**, that player's input can still be switched to **USB (MiSTer)**.

The illustration follows the selected protocol. **SAMPLING ONLY** indicates
valid samples without presence evidence. **VALID SAMPLES** indicates that the
reader also has presence evidence. LLAPI button maps do not affect SNAC.
Only a completed native reply or protocol-specific handshake can provide
connection evidence. A valid sample from a simple switch or shift register may
be indistinguishable from an idle or disconnected controller.

| Selection | Reader | Dashboard slots | Inputs within this integration | Boundary |
| --- | --- | --- | --- | --- |
| NES | Classic seven-pin wiring | P1 with Classic 1P; P1/P2 with compatible dual wiring | Eight serial button bits | Standard pads; no Zapper or other peripherals |
| SNES | Classic seven-pin wiring | P1 with Classic 1P; P1/P2 with compatible dual wiring | Standard twelve-button report | No mouse, multitap or Super Scope |
| Mega Drive 3-button | Classic seven-pin wiring | P1 | Directions, A/B/C and Start | Explicit selected protocol; no controller identity |
| Mega Drive 6-button | Classic seven-pin wiring | P1 | Extended button handshake | No multitap; extension must be validated before its buttons are used |
| Master System | Classic seven-pin wiring | P1 | Directions and two action buttons | No console Pause line or lightgun test |
| PC Engine 2-button | Classic seven-pin wiring | P1 | Directions, I/II, Select and Run | No multitap |
| PC Engine 6-button | Compatible dedicated wiring | P1 | Extended button scan | The SNAC mini guide requires the dedicated PCE adapter for six-button play |
| Saturn digital | Compatible seven-pin Saturn wiring | P1 | Standard digital-pad scan | No multitap, mouse or lightgun |
| Saturn 3D | Compatible seven-pin Saturn wiring | P1 | Three-wire pad handshake and analog report | Does not imply support for every Saturn peripheral |
| Atari 2600 | Compatible seven-pin Atari wiring | P1 | Directions and fire | No paddle timing or controller identification |
| Atari 7800 | Compatible seven-pin Atari wiring | P1 | Directions and two-button input | Correct adapter wiring is required; connector shape alone is insufficient |
| PlayStation | Dedicated SNAC-PSX pinout | P1 and P2 | Native IDs `41`, `73`, `79`: digital, analog and DS2 pressure reports | Reads the current mode; no Analog/pressure-mode configuration, memory cards, multitap, neGcon, mouse, lightgun sync or motors |
| Nintendo 64 | Dedicated four-port pinout, or mini P1 | Two at a time on the four-port adapter; one on mini | Identity `05 00`, buttons and stick; select physical ports 1/2 or 3/4 on the dedicated adapter | No mouse, GameCube, Controller Pak, Rumble Pak, Transfer Pak, VRU or microphone transactions |

These are reader targets, not a count of physically verified controllers. The
individual protocol testbenches and the integrated ownership test determine the
software validation status. This document will not turn an untested accessory
into a supported one because it shares a connector or an illustration.

## Adapter compatibility

The [Ultimate SNAC mini guide][mini] specifies up to two NES/SNES pads, a single
direct N64 pad and the separate PCE adapter for six-button use. It also directs
PlayStation users to a dedicated PSX adapter. The mini's second socket therefore
does not imply a second player for every protocol, and an N64 bank selector
cannot create additional physical ports.

The OSD also offers **Classic 1P** for a classic adapter with one physical
controller port. This selection uses the same P1 pins but limits the native
mask to P1, including for NES/SNES. P2 is shaded and its clock/report path is
inactive. MiSTer USB can still occupy the P2 slot. Classic 1P accepts the eleven
classic protocols only; use the existing mini/dedicated choices for N64 and
the dedicated choice for PSX. It is an explicit wiring selection, not automatic
detection of a connector or a connected pad.

The reference [SNAC-PSX][psx-adapter] provides two controller connectors. The
reference [SNAC-N64][n64-adapter] provides four. Both are standalone 3.3 V designs;
their authors explicitly distinguish them from the generic SNAC level-shifter
board. Their hardware capabilities exceed this diagnostic reader's implemented
operations: a board supporting rumble or a memory-card socket does not mean
Controller Lab sends those commands.

Other products named SNAC, SNAX or SNAX64 require a matching electrical pinout
and supported port routing. A shared product-family name or HDMI-shaped cable
plug is not a compatibility test. This core uses the standard **seven-bit**
MiSTer USER interface. An eight-bit SNAC8/DB9 implementation is not claimed;
neither is the separate IEC interface for Commodore peripherals. GameCube,
Dreamcast and other protocols outside the table are not implemented here.

Classic wiring must expose USER6 where the protocol needs it: the second
Nintendo data line, Sega TR/second button and Saturn TR use that signal. A
six-signal adapter is not equivalent. Saturn 3D also needs its TL/ACK line.
Atari 7800 ProLine buttons are electrically **active-high** and require their
own bias/two-button circuit; do not assume Master System or passive Atari 2600
wiring. The [Atari adapter designer's specification][atari-electrical] records
that difference.

The [PCE SNAC board author][pce-adapter] documents electrical rise-time limits
of earlier open-collector boards, particularly for six-button pads and autofire.
Use the corresponding buffered interface. Original PCE turbo cadence also
depends on the host's CLR pulses, so a turbo measurement includes the selected
poll cadence. A correct digital sequence alone cannot establish electrical
compatibility with every PCE controller.

## Shared USER I/O ownership

LLAPI and SNAC cannot drive USER I/O simultaneously. Selecting native SNAC
requires both LLAPI hosts to stop, release their pins and complete the handoff
before the chosen native reader runs. A protocol or N64-bank change must likewise
pass through a released interval. The old report must not remain a live button
highlight for a new selection. USB input uses Main and can remain independent of
the physical USER I/O owner.

Reset, disabled inputs, the configured OSD pause policy and firmware-update
interlocks must be handled without leaving two owners or a stale driven line.
Firmware preparation cannot treat the ports as quiet while a native transaction
is still active. The integration test exercises the real top-level arbitration;
reader unit tests do not establish this property on their own.

## Explicit PSX and N64 pinouts

Numbers below are **USER indices**, not physical connector pin numbers. A `1`
on `USER_OUT` releases that signal for input; it is not an actively driven high.
The assignments follow the pinned official core sources linked below.

| USER index | Dedicated PSX routing | Dedicated N64 routing |
| --- | --- | --- |
| 0 | Port 2 select | Port 2 data |
| 1 | Port 1 select | Port 1 data |
| 2 | Shared command | Released |
| 3 | Shared ACK input | Released |
| 4 | Shared data input | Port 4 data |
| 5 | Shared clock | Port 3 data |
| 6 | Released; gun IRQ/sync is not implemented | Released |

PSX's native pad ID belongs to its serial reply and is separate from a
BlisSTer/LLAPI controller ID. N64's read report contains buttons and signed stick
values; it does not identify a Rumble Pak. Simple classic protocols generally
provide no manufacturer or model identifier at all.

### Classic seven-pin routing

These are also USER indices. NES/SNES share a latch and have independent clocks
and data lines in dual mode. Classic 1P disables the P2 clock/report path and
keeps the existing P1 pins. Other classic selections expose one pad, with no
duplicated P1 report in P2.

| Protocol | Outputs | Inputs |
| --- | --- | --- |
| NES / SNES | Latch 0; clocks P1=1, P2=3 | Data P1=5, P2=6 |
| Mega Drive 3/6-button | TH=4 | U,D,L,R,TL,TR = 1,0,5,3,2,6 |
| Master System | All released | U,D,L,R,B1,B2 = 1,0,5,3,2,6 |
| PC Engine 2/6-button | SEL=2, CLR=4 | D0..D3 = 1,0,5,3 |
| Saturn digital / 3D | TH=4, TR=6 | D0..D3 = 1,0,5,3; TL/ACK=2 |
| Atari 2600 | All released | U,D,L,R,fire = 1,0,5,3,2 |
| Atari 7800 ProLine | All released | Directions as Atari 2600; left/A=6, right/B=4, active-high |

The classic host qualifies extended Mega Drive and PCE banks and the Saturn
digital signature before committing their inputs. Only Saturn 3D's complete
three-wire ACK exchange sets `presence_known` in this reader. The physical switch
may return native header `02` for digital or `16` for analog mode. A PCE six-button
report needs exactly one extended-bank signature across its two scans; ambiguous
or malformed combinations are rejected.

### Normalized controls, axes and native reports

The native readers publish active-high canonical controls for the common drawing
roles. They do not reuse BlisSTer firmware offsets. `NORMALIZED`/`NORM BIT` in the
dashboard names that converted word; `native_report` preserves the separate wire
representation. NES/SNES put the first serial bit at native bit 0. Banked classic
protocols retain their chronological samples. PSX retains the first eight payload
bytes, while N64 retains its four input bytes. DS2 trigger values are taken from
pressure bytes 19/20 of a complete `79` response; those are outside the eight-byte
raw preview and are exposed separately as trigger axes.

There is an explicit conversion at the diagnostic boundary because the established
display/calibration layout predates the new native readers:

| Control | Native reader byte | Display/calibration byte |
| --- | ---: | ---: |
| Left X | 0 | 0 |
| Left Y | 1 | 1 |
| Right X | 2 | 3 |
| Right Y | 3 | 4 |
| Left trigger | 4 | 2 |
| Right trigger | 5 | 5 |
| Dial 1 / Dial 2 / Hat | 6 / 7 / 8 | 6 / 7 / 8 |

Only the diagnostic copy is reordered; the reader's wire contract and
`native_report` remain unchanged. Protocol, adapter, bank or native-slot changes
discard stale samples before the new selection becomes actionable. Ordinary
OSD/firmware pauses preserve the selected configuration and measurement history.

The **Test sync** menu supplies the LLAPI timing stimulus. Native SNAC readers
poll independently, using their own protocol timing and a default `POLL_US=2000`
delay; it is not a native 50/60 Hz selector. Transaction duration, enabled ports
and recovery also affect the observed sample interval. These measurements do
not establish button-to-screen latency.

## Rumble, displays and validation limits

**Native SNAC rumble is unavailable in this integration.** PSX and N64 readers
advertise no motor support and do not send speculative configuration or Pak-write
commands. The existing LLAPI automatic PSX/N64 test remains an LLAPI feature;
USB motor tests still use Main. Selecting the PSX or N64 SNAC illustration must
not start an LLAPI rumble request.

The dashboard continues to use its existing 640 × 480 video timing. This work
does not add a 15 kHz video mode. Native CRT lightguns require their own optical,
sync and display conditions; viewing buttons over HDMI does not validate their
position sensing. They are outside the reader coverage above.

Validation records must distinguish:

- Protocol simulations: complete replies, rejected/truncated transactions,
  button release, bounded recovery and released pins on shutdown.
- Top-level ownership: no overlapping LLAPI/SNAC drive, a quiet handoff, bank and
  protocol changes, firmware interlock and independent USB input.
- Build evidence: every reader in the Quartus QIP and archived source inventory,
  a successful full fit and nonnegative multicorner timing for the exact source.
- Physical tests: the actual adapter, I/O board, cable, controller and accessory
  combination. These remain pending until measured and recorded.

The previous local source suite completed successfully on 8 December 2026. Its classic
reader BFM passed 995 checks with 136 reports, seven deliberately injected
faults and 1,715 timing-edge checks. The PSX and N64 wire BFMs also passed. The
native drawing test passed 715 checks across all thirteen selections, and the
top-level ownership test passed 46 checks including fourteen released handoff
guards, SNES wire-to-drawing input, axis conversion, LLAPI draining, USB
independence and firmware/OSD pauses. The same run passed the existing LLAPI,
USB, rumble and firmware regressions, plus source staging and the real atlas
renderer. These local results do not replace the exact published source's CI
build, Quartus fit/timing evidence or physical adapter tests.

## Visual evidence

These archived examples use synthetic inputs and the earlier menu labels.

- [SNES/classic on P1 and generic USB on P2](controller-lab-1.1.1-snac-snes-usb.png).
- [Dedicated PSX, digital and DualShock](controller-lab-1.1.1-snac-psx.png).
- [Dedicated N64, physical ports 3/4](controller-lab-1.1.1-snac-n64.png).
- [Earlier SNAC OSD selection](osd-snac.png).

They demonstrate the presentation of a selected protocol and its inputs, not a
physical controller connection. [Preview provenance](OSD_PREVIEWS.md) separates
these rasters from protocol simulations and hardware evidence.

## Source references

The native readers are new code. The external sources below document protocol
and wiring facts; this list does not relicense third-party HDL or board designs.

- [Official PSX USER routing][psx-top], commit
  `94c0dec69e6c062b0790851d1ea0e68974f80726`.
- [Official N64 USER routing][n64-top] and [native serial transport][n64-serial],
  commit `5725381706e0710c1eb6d38b46f6675fc05a12ce`.
- [Official NES routing][nes-top], commit `26e2efb1688c4cd8e7d200a7e4800308cd2cd230`,
  and [official SNES routing][snes-top], commit `3ac236af3013a4c96bdaf11b5a917a117f25dff6`.
- [Official Mega Drive routing][md-top], commit `becbdee78c48e6eb536871cd03c869f43d7afa4d`,
  and [pad protocol][md-pad], commit `68993d96d5eaf2747899272517e55814edf41179`.
- [Official Master System routing][sms-top], commit `e8f957bd5286f7405a30605ed184d904a57cf042`.
- [Official PC Engine routing][pce-top], commit `827d45f45799b8ab3a536510847f2108a92e81bd`,
  [controller protocol research][pce-protocol], commit `1d9c76c3ec041d20f959c7a7aaae38aaffe0fdcd`,
  and [buffered adapter design notes][pce-adapter], commit `cbb35e9c74377a6dce823895168a48d8889689f7`.
- [Official Atari 7800 routing][atari-top], commit `7bd1fde6a0c17afcbff4c6a22536432bd16d7a29`,
  and [Retronic Design's electrical description][atari-electrical].
- [Official Saturn routing][saturn-top] and [three-wire pad protocol][saturn-pad],
  commit `19b929c642b6277535e52049042d16df1b1188cf`.
- [SNAC-PSX hardware description][psx-adapter], commit
  `0eb6437aefb491fde42f5b67ba2b8c830cc92ea0`.
- [SNAC-N64 hardware description][n64-adapter], commit
  `d9ce1e69cafeddbd9b37d71e2590207b92d8839b`.
- [Ultimate SNAC mini setup and port limits][mini], consulted 8 December 2026.
- [MiSTer input documentation][mister-input] and [I/O-board descriptions][io-boards],
  consulted 8 December 2026.

[mister-input]: https://mister-devel.github.io/MkDocs_MiSTer/basics/input/
[io-boards]: https://mister-devel.github.io/MkDocs_MiSTer/basics/addons/
[mini]: https://ultimatemister.com/how-to-use-snac-on-mister-fpga-ultimate-snac-mini-setup-guide/
[psx-top]: https://github.com/MiSTer-devel/PSX_MiSTer/blob/94c0dec69e6c062b0790851d1ea0e68974f80726/PSX.sv
[n64-top]: https://github.com/MiSTer-devel/N64_MiSTer/blob/5725381706e0710c1eb6d38b46f6675fc05a12ce/N64.sv
[n64-serial]: https://github.com/MiSTer-devel/N64_MiSTer/blob/5725381706e0710c1eb6d38b46f6675fc05a12ce/rtl/N64_SNAC.v
[psx-adapter]: https://github.com/blue212/SNAC-PSX/blob/0eb6437aefb491fde42f5b67ba2b8c830cc92ea0/README.md
[n64-adapter]: https://github.com/blue212/SNAC-N64/blob/d9ce1e69cafeddbd9b37d71e2590207b92d8839b/README.md
[nes-top]: https://github.com/MiSTer-devel/NES_MiSTer/blob/26e2efb1688c4cd8e7d200a7e4800308cd2cd230/NES.sv
[snes-top]: https://github.com/MiSTer-devel/SNES_MiSTer/blob/3ac236af3013a4c96bdaf11b5a917a117f25dff6/SNES.sv
[md-top]: https://github.com/MiSTer-devel/MegaDrive_MiSTer/blob/becbdee78c48e6eb536871cd03c869f43d7afa4d/MegaDrive.sv
[md-pad]: https://github.com/MiSTer-devel/MegaDrive_MiSTer/blob/68993d96d5eaf2747899272517e55814edf41179/rtl/pad_io.sv
[sms-top]: https://github.com/MiSTer-devel/SMS_MiSTer/blob/e8f957bd5286f7405a30605ed184d904a57cf042/SMS.sv
[pce-top]: https://github.com/MiSTer-devel/TurboGrafx16_MiSTer/blob/827d45f45799b8ab3a536510847f2108a92e81bd/TurboGrafx16.sv
[pce-protocol]: https://github.com/pce-devel/PCE_Controller_Info/blob/1d9c76c3ec041d20f959c7a7aaae38aaffe0fdcd/README.md
[pce-adapter]: https://github.com/dshadoff/MiSTer_PCE-SNAC/blob/cbb35e9c74377a6dce823895168a48d8889689f7/README.md
[atari-top]: https://github.com/MiSTer-devel/Atari7800_MiSTer/blob/7bd1fde6a0c17afcbff4c6a22536432bd16d7a29/Atari7800.sv
[atari-electrical]: https://www.retronicdesign.com/en/specifications/atari-7800-joystick/
[saturn-top]: https://github.com/MiSTer-devel/Saturn_MiSTer/blob/19b929c642b6277535e52049042d16df1b1188cf/Saturn.sv
[saturn-pad]: https://github.com/MiSTer-devel/Saturn_MiSTer/blob/19b929c642b6277535e52049042d16df1b1188cf/rtl/hps2pad.sv
