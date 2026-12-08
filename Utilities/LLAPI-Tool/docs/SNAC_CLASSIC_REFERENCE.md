# Controller Lab — classic SNAC protocol and wiring reference

Implementation: `Utilities/LLAPI-Tool/rtl/llapi_snac_classic.sv`
Testbench: `Utilities/LLAPI-Tool/tests/snac_classic_tb.sv`

The RTL and BFMs are original implementations (MIT, Ricardo Saraiva, 2026).
Upstream sources were used to establish pin mappings, on-wire behavior and compatibility limits; no upstream RTL was copied into the implementation.
The primary file contents below were fetched again at their pinned commits and compared byte-for-byte with the initially researched contents. All ten comparisons matched.

## Primary sources, pinned

- [MiSTer-devel/NES_MiSTer / NES.sv](https://github.com/MiSTer-devel/NES_MiSTer/blob/26e2efb1688c4cd8e7d200a7e4800308cd2cd230/NES.sv) — commit `26e2efb1688c4cd8e7d200a7e4800308cd2cd230`.
- [MiSTer-devel/SNES_MiSTer / SNES.sv](https://github.com/MiSTer-devel/SNES_MiSTer/blob/3ac236af3013a4c96bdaf11b5a917a117f25dff6/SNES.sv) — commit `3ac236af3013a4c96bdaf11b5a917a117f25dff6`.
- [MiSTer-devel/MegaDrive_MiSTer / MegaDrive.sv](https://github.com/MiSTer-devel/MegaDrive_MiSTer/blob/becbdee78c48e6eb536871cd03c869f43d7afa4d/MegaDrive.sv) — commit `becbdee78c48e6eb536871cd03c869f43d7afa4d`.
- [MiSTer-devel/MegaDrive_MiSTer / rtl/pad_io.sv](https://github.com/MiSTer-devel/MegaDrive_MiSTer/blob/68993d96d5eaf2747899272517e55814edf41179/rtl/pad_io.sv) — commit `68993d96d5eaf2747899272517e55814edf41179`.
- [MiSTer-devel/SMS_MiSTer / SMS.sv](https://github.com/MiSTer-devel/SMS_MiSTer/blob/e8f957bd5286f7405a30605ed184d904a57cf042/SMS.sv) — commit `e8f957bd5286f7405a30605ed184d904a57cf042`.
- [MiSTer-devel/TurboGrafx16_MiSTer / TurboGrafx16.sv](https://github.com/MiSTer-devel/TurboGrafx16_MiSTer/blob/827d45f45799b8ab3a536510847f2108a92e81bd/TurboGrafx16.sv) — commit `827d45f45799b8ab3a536510847f2108a92e81bd`.
- [MiSTer-devel/Atari7800_MiSTer / Atari7800.sv](https://github.com/MiSTer-devel/Atari7800_MiSTer/blob/7bd1fde6a0c17afcbff4c6a22536432bd16d7a29/Atari7800.sv) — commit `7bd1fde6a0c17afcbff4c6a22536432bd16d7a29`.
- [MiSTer-devel/Saturn_MiSTer / Saturn.sv](https://github.com/MiSTer-devel/Saturn_MiSTer/blob/19b929c642b6277535e52049042d16df1b1188cf/Saturn.sv) — commit `19b929c642b6277535e52049042d16df1b1188cf`.
- [MiSTer-devel/Saturn_MiSTer / rtl/hps2pad.sv](https://github.com/MiSTer-devel/Saturn_MiSTer/blob/19b929c642b6277535e52049042d16df1b1188cf/rtl/hps2pad.sv) — commit `19b929c642b6277535e52049042d16df1b1188cf`.
- [pce-devel/PCE_Controller_Info / README.md](https://github.com/pce-devel/PCE_Controller_Info/blob/1d9c76c3ec041d20f959c7a7aaae38aaffe0fdcd/README.md) — commit `1d9c76c3ec041d20f959c7a7aaae38aaffe0fdcd`.
- [PCE-specific SNAC board author, electrical limits](https://github.com/dshadoff/MiSTer_PCE-SNAC/blob/cbb35e9c74377a6dce823895168a48d8889689f7/README.md).
- [Yabause hardware research: Saturn direct I/O and three-line handshake](https://wiki.yabause.org/index.php5?title=SMPC&oldid=1147).
- [RDC's measured Saturn 3D protocol and logic-analyzer traces](https://forums.modretro.com/threads/saturn-controller-protocol-mk80117-and-emulation.11345/).
- [Atari 7800 controller electrical description by adapter designer Retronic Design](https://www.retronicdesign.com/en/specifications/atari-7800-joystick/).

## Connector and protocol selections

All signals below are standard MiSTer `USER_IO[6:0]` indices. This is the seven-pin classic/mini SNAC transport. An eight-signal DB9/SNAC8 transport requires a separate wrapper; an ordinary DB9 controller connector does not imply that transport.

| Protocol | Value | Outputs | Data inputs | Physically supported ports |
| --- | ---: | --- | --- | --- |
| NES/Famicom standard pad | 0 | Latch 0; clocks 1 and 3 | P1=5, P2=6 | 2 with the appropriate dual adapter |
| SNES standard pad | 1 | Latch 0; clocks 1 and 3 | P1=5, P2=6 | 2 with the appropriate dual adapter |
| Mega Drive 3-button | 2 | TH=4 | U,D,L,R,TL,TR = 1,0,5,3,2,6 | 1 |
| Mega Drive 6-button | 3 | TH=4 | U,D,L,R,TL,TR = 1,0,5,3,2,6 | 1 |
| Master System pad | 4 | All released | U,D,L,R,B1,B2 = 1,0,5,3,2,6 | 1 |
| PCE/TG16 2-button | 5 | SEL=2, CLR=4 | D0..D3 = 1,0,5,3 | 1 |
| PCE/TG16 6-button | 6 | SEL=2, CLR=4 | D0..D3 = 1,0,5,3 | 1 |
| Saturn digital pad | 7 | TH=4, TR=6 | D0..D3 = 1,0,5,3; TL=2 | 1 |
| Saturn 3D pad | 8 | TH=4, TR=6 | D0..D3 = 1,0,5,3; ACK/TL=2 | 1 |
| Atari 2600 joystick | 9 | All released | U,D,L,R,Fire = 1,0,5,3,2 | 1 |
| Atari 7800 ProLine | 10 | All released | Directions as Atari2600; A/left=6, B/right=4 | 1 |

A zero in `user_out` drives low; a one releases the pin. Disable or reset releases all seven pins immediately. Only NES/SNES advertise P2. A P2 request on another family produces no P2 sample and no duplicated P1 data.

NES/Famicom means the standard serial joypad protocol. It does not imply support for expansion-keyboard, microphone, disk-system accessories or specialized Famicom peripherals.
SNES here means the standard 16-clock pad report; mouse, multitap, guns and specialty devices are outside this host.

## Timing, ownership and presence

- Internal timing is derived from the existing 50 MHz clock; no new clock is generated.
- Polls begin on a microsecond boundary. NES/SNES latch is at least 12 us; every clock phase is 6 us. Both serial ports are sampled independently.
- Selected-bank protocols wait 10 us before sampling each phase.
- Mega Drive polls retain at least 2000 us of released idle between transactions so the six-button counter can reset. The host checks both the third-low 0000 signature and fourth-low 1111 terminator.
- PCE6 performs two scans and identifies the extension bank by its zero direction nibble. It accepts either order. If both or neither scan has that signature, it rejects the report. Opposing directions that produce 0000 are ambiguous and cannot identify the normal bank.
- Saturn digital checks its fixed low three identification bits, then reads all four TH/TR banks.
- Saturn 3D supports the physical switch in both positions: native header 02 (digital, two data bytes) and 16 (analog, six data bytes). It waits for TL to follow each TR request. Each request gets a 2 us settling guard and a bounded 100 us ACK timeout.
- `quiesce` prevents new polls and drains the current transaction. `quiet` means the host is no longer active and all outputs are released. Disable/reset can abort immediately.
- Reconfiguration cancels an in-flight old-family report; stale buttons/axes/ID are cleared before polling the new selection.
- Buttons, axes, native report and identity commit atomically. Failed transactions publish no partial report and clear stale pressed buttons.
- `valid` means a completed electrical sample/protocol result. It does not prove that a passive pad is present. `presence_known` stays zero except after a complete Saturn3D ACK transaction. No manual family selection is advertised as automatic device detection.
- Native `device_id` is zero for protocols without an ID. Saturn digital reports its standard 02 peripheral class after verifying the digital signature; the actual scan nibbles remain in `native_report`. Saturn3D reports the actual 02/16 header byte.
- Fault codes: 0 none; 1 ACK timeout; 2 failed signature/header/reserved-bit validation; 3 unsupported protocol number. `fault` and `update` pulse for one system clock.

## Canonical report

Button positions are the shared dashboard physical roles:
R=0,L=1,D=2,U=3; South=4,East=5,West=6,North=7; L=8,R=9;Select=10,Start=11; L3=12,R3=13; L2/Z=14,R2=15;extraC=16,extraZ=17,Mode=18,Home=19.

- NES/SNES: B=4,A=5,Y=6,X=7.
- Mega Drive/Saturn: A=4,B=5,X=6,Y=7,C=16,Z=17.
- PCE2: II=4,I=5. PCE6: I=4,II=5,III=16,IV=6,V=7,VI=17.
- Atari7800: A/left=4,B/right=5, active-high electrical button inputs.

Analog bytes are LX,LY,RX,RY,LT,RT,Dial1,Dial2,Hat from least to most significant.
Neutral is `72'hFF_80_80_00_00_80_80_80_80`. Only Saturn3D header16 supplies LX,LY,LT,RT. Its XY values already have unsigned center128, positive right/down; triggers retain unsigned 0..255. Digital mode02 clears those axes to neutral. No synthetic analog movement or hat value is invented.

## Native report packing

The native values preserve active-low wire data; canonical buttons are separately active-high.

| Family | Native packing |
| --- | --- |
| NES/SNES | First serial bit at bit0; 8/16 wire bits, upper bits zero |
| MD3/MD6 | Six-bit U,D,L,R,TL,TR sample per chronological TH phase, first phase in bits5..0 |
| SMS/Atari | Seven console-order bits U,D,L,R,TL,TR,TH in bits6..0 |
| PCE2/PCE6 | Low nibble upward: directions A, buttons A, directions B, buttons B |
| Saturn digital | Low nibble upward: ID+L, Start/A/C/B, R/L/D/U, R/X/Y/Z |
| Saturn3D | Byte0=02/16; byte1=directions+Start/A/C/B; byte2=R/X/Y/Z+L/reserved; byte3=X;byte4=Y;byte5=RT;byte6=LT |

## Electrical and validation limits

- All families require their own correctly wired, voltage-compatible SNAC adapter. This code cannot identify adapter wiring or missing signal pins.
- USER_IO6 must actually be routed for MD C/TR, SMS B2, Saturn TR and the second Nintendo data line. An older six-signal adapter is not equivalent to this seven-pin contract.
- The PCE SNAC board author documents rise-time problems on original open-collector boards, especially for autofire, six-button pads and more complex peripherals. Use the appropriate buffered PCE board; a correct host sequence does not establish universal electrical compatibility.
- Original PCE turbo cadence is coupled to CLR pulses. The configured poll cadence is part of an autofire measurement, not an invariant property of the pad.
- Atari7800 ProLine buttons are active-high on console pins9/5. Its pin6 bias/pull-up and two-button circuitry must be supplied by a compatible adapter. SMS or passive 2600 wiring must not be assumed equivalent.
- Saturn3D needs a one-port cable that exposes TL/ACK; a mux adapter that omits that signal cannot acquire the three-wire report.
- Validation below is simulation with protocol BFMs, not a physical-controller hardware claim.

## Validation completed

Invocation from the repository root:

```sh
mkdir -p build/snac-classic
iverilog -g2012 -s snac_classic_tb -o build/snac-classic/snac_classic_tb \
  Utilities/LLAPI-Tool/rtl/llapi_snac_classic.sv \
  Utilities/LLAPI-Tool/tests/snac_classic_tb.sv
vvp -N build/snac-classic/snac_classic_tb
```

Observed exit 0:
`PASS snac classic: 995 checks, 136 reports, 7 faults, 1715 timing edges; 11 families,2P serial,ACK,cancel,quiesce`

The BFMs exercise every physical button, mixed presses, release, real 50 MHz serial timing, independent Nintendo ports, PCE bank ordering, 6-button identification, Saturn analog/digital switch and all four analog values, ACK stalls, malformed headers/reserved bits, absent peripherals, unsupported selections, atomic publication, quiesce draining, immediate disable/reset and protocol-change cancellation.
An initial timing test caught a 20 ns short first latch caused by launching between microsecond ticks. Launch is now aligned to the tick and the physical-edge assertions pass.

Integration review caught an initially unknown combinational drive when every input remained at its zero default before the first grant. The seven physical outputs are now registered, initialized released, with an immediate reset/disable release mux. This also prevents binary step/state transition hazards from generating physical latch/clock pulses. `quiet` includes the registered connector state. The BFM now starts with an empty zero-port grant and checks that all outputs are known and released before any protocol selection. The complete result above was repeated after this correction; the command above reproduces this output.
The input synchronizers carry the Quartus `FORCED_IF_ASYNCHRONOUS` identification attribute used by the pinned MiSTer system. Physical metastability, signal integrity and FPGA placement remain separate from simulation.
