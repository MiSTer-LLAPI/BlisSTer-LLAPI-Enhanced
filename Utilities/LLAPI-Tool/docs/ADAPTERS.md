# Controller Lab: adapter selection and available ports

On the main menu, select **User port mode: LLAPI** or **SNAC**. The adjacent
**P1 input** and **P2 input** selectors choose that native source or **USB (MiSTer)**
independently. In **LLAPI / SNAC setup**, **LLAPI adapter** selects
**BlisSTer 2P** or **GPA Adv. 1P**. This describes the physical connection;
the independent driver selection still offers Legacy + Josh, Enhanced 1.2 and
Enhanced 1.3 EXP. The new adapter option uses status bit 98, so older saved
settings retain their meanings and default to BlisSTer.

The [Bliss-Box accessories documentation][level-shifter] specifies that the
level-shifter connection exposes player one. The [GPA/4-Play Advanced
manual][gpa-manual] likewise distinguishes single-player LLAPI from the
four-player USB mode. Selecting GPA does not create a second physical LLAPI
channel. Use the documented level shifter and corresponding wiring.

## Availability on the main screen

| Physical selection | Available native slots | Display and tests |
| --- | --- | --- |
| LLAPI / BlisSTer | P1 and P2 | Both slots can run independently |
| LLAPI / GPA Advanced with level shifter | P1 | P2 is shaded and labelled unavailable |
| SNAC / NES or SNES, Classic 7pin-mini with compatible dual wiring | P1 and P2 | Both slots available |
| SNAC / Classic 1P, including NES or SNES single-port adapters | P1 | P2 is shaded; no native P2 clocks or reports |
| SNAC / MD 3/6, SMS, PCE 2/6, Saturn digital/3D, Atari 2600/7800 | P1 | P2 is shaded and labelled unavailable |
| SNAC / dedicated PlayStation dual adapter | P1 and P2 | Both slots available |
| SNAC / Nintendo 64 on mini wiring | P1 | P2 is shaded and labelled unavailable |
| SNAC / dedicated four-port N64 adapter | Two at a time | Select physical ports 1–2 or 3–4 |
| SNAC / incompatible protocol and adapter selection | Neither | Shaded panels explain the adapter mismatch; USER outputs remain released |
| MiSTer USB in either slot | That logical USB slot | Independent of native adapter capacity; always uses the generic USB diagram |

The [SNAC guide](SNAC.md) specifies the exact readers, seven-bit USER routing
and experimental hardware limits. A selected picture or a port-capacity flag
does not establish that a controller is connected.

For a classic adapter with only one physical controller port, select **Classic
1P**. It uses adapter code 3 and the existing P1 wiring for classic protocols
0–10; the original codes 0–2 are unchanged. Select **Classic 7pin-mini** for
NES/SNES dual wiring or N64 mini. Classic 1P does not select dedicated PSX or
N64 wiring: those combinations remain unavailable. A dual adapter with only
one pad connected still has two available ports; empty ports are not inferred
from passive controller samples.

An unavailable panel contains no live controller highlights or old measurements.
Its autofire, calibration and motor actions are disabled in the OSD and blocked
in the input path. Its **P1 input** or **P2 input** selector remains available on
the main menu so that the slot can be used
with MiSTer USB. Returning to a supported two-player configuration restores the
panel after the existing bus handoff. Previously enabled tests still require
their ordinary input qualification; changing the adapter does not generate a
new button press or motor action.

GPA uses the Extended ACK path on P1 when Enhanced is selected. Its OSD displays
**GPA ACK: Extended** instead of an ineffective Standard/Extended choice. The
BlisSTer setting retains the user's stored ACK selection. The separate Legacy
driver remains unchanged; selecting GPA does not silently replace Legacy with
Enhanced. The repository [driver notes](../../../README.md#driver-v100) record
the measured GPA ACK behavior and the earlier P1 hardware exercise.

## Firmware target boundary

The included Linux firmware helper and firmware image are for **BlisSTer**.
They are not a GPA firmware package. The core permits new package-check,
prepare and start-flash actions only for the LLAPI/BlisSTer selection. The
adapter and USER-mode selectors are locked while firmware mode holds the
ports. Cancellation and the acknowledgement that RESET has been released remain
available to finish a previously started session.

GPA firmware updating is not implemented by this revision. The footer explains
the missing target-specific programmer/package when an incompatible selection
enters firmware mode. The helper's existing check-only default and explicit
RESET procedure are retained; no controller test automatically flashes firmware.

## Validation boundary

The integration tests exercise adapter changes, physical-port masks, independent
USB input, disabled actions and the shaded display. Full FPGA compilation and
all timing gates must qualify the exact release source. Physical testing with
each adapter/controller combination remains a separate requirement.

[level-shifter]: https://bliss-box.com/pages/accessories
[gpa-manual]: https://bliss-box.com/pages/manual_gpa
