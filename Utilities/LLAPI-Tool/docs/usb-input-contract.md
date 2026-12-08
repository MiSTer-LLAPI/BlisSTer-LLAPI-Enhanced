# Controller Lab 1.1.1: generic MiSTer USB/HPS input contract

This path observes the two player slots supplied by the existing MiSTer Main
and `hps_io`. It requires no change to Main or the system HDL. It also covers
devices or keyboard emulation routed by Main into those slots; the core cannot
prove that their physical transport is USB.

## Audited sources

- [Template hps_io, pinned d6324f2](https://github.com/MiSTer-devel/Template_MiSTer/blob/d6324f239f43d3b357ddcd82326e10533e32af6e/sys/hps_io.sv)
- [Main user_io, revision 6e943e5](https://github.com/MiSTer-devel/Main_MiSTer/blob/6e943e565776eef92f198bf2d60fae41c66c1cf7/user_io.cpp)
- [Main input processing, same revision](https://github.com/MiSTer-devel/Main_MiSTer/blob/6e943e565776eef92f198bf2d60fae41c66c1cf7/input.cpp)
- [Main command and direction definitions](https://github.com/MiSTer-devel/Main_MiSTer/blob/6e943e565776eef92f198bf2d60fae41c66c1cf7/user_io.h)

## Available signals

| hps_io signal per slot | Meaning |
| --- | --- |
| `joystick_N[31:0]` | Mapped Main button bits; directions are Right, Left, Down, Up in bits 0–3, configured actions start at bit 4 |
| `joystick_l_analog_N[15:0]` | Signed left-stick Y in the high byte, X in the low byte |
| `joystick_r_analog_N[15:0]` | Signed right-stick Y in the high byte, X in the low byte |
| `joystick_lt_analog_N`, `joystick_rt_analog_N` | Unsigned triggers, 0–255; requires Main supporting command `0x46` |
| `paddle_N[7:0]` | Unsigned paddle, 0–255 |
| `spinner_N[8:0]` | Signed delta in bits 7–0; bit 8 toggles for each spinner update |
| `joystick_N_rumble[15:0]` | Core request to Main: large motor in the high byte, small motor in the low byte |

These are already mapped/processed Main values, not the original USB HID report.
The helper shifts the four signed stick bytes to center 128; it preserves all
32 button bits, trigger and paddle values, and the spinner delta. Its nine-byte
axis order is LX, LY, LT, RX, RY, RT, paddle, spinner delta, neutral hat `08`.
The last byte is a placeholder, not a received HID hat.

## Generic controller diagram

The USB input path always presents `USB / GENERIC INPUT` and `USB GENERIC PAD`.
Previously saved brand-specific guide selections do not change this display.
The physical controller is configured through Main's **Define joystick buttons**
using this core's logical contract:

| Bits | Displayed role |
| --- | --- |
| 0–3 | Right, Left, Down, Up |
| 4–7 | South, East, West, North |
| 8–9 | L1, R1 |
| 10–11 | Select, Start |
| 12–13 | L3, R3 |
| 14–15 | L2, R2 |
| 16–31 | Independent numbered RAW bits |

The generic dual-stick drawing responds to these roles, including stick clicks
and trigger values. All 32 bits remain visible in the drawing's lamp bank and
the labelled grid. The analog display follows the normalized order above.
A displayed logical role does not prove that the physical controller has that
control. The LLAPI firmware-map selector does not alter USB logical labels.

## State and measurements

`state_valid` means that the helper has sampled the enabled HPS register slot.
It does **not** mean that a physical device is connected. `state_update` marks
the initial baseline or a subsequent register change, so calibration and
button monitors can consume the initial state without inventing a press.
`state_seen` indicates that a cached state exists even while observation is
paused. This allows explicit center capture from the last observed position
while using the OSD, without capturing Main's synthetic neutral values.

Only subsequent changes increment `change_count`. Spinner toggle changes count
even when the delta repeats. Identical ordinary values have no observable
event. Intervals and age describe changes observed at the FPGA, not USB polling
rate, HID report frequency, or device latency. Button halves and analog fields
can update separately; these events are not coherent physical HID packets.
History survives disabling the slot; enabling it establishes a new baseline.
Inactivity never changes a claimed connection status.

Standard `hps_io` provides no device name, VID/PID, connection flag, per-device
capability flags, or input timestamp. The helper keeps `identity_known` and
`presence_known` false. Main knows Linux device identity internally, but does
not send it through these joystick signals. `TIMESTAMP` is the Unix clock and
cannot be used as a controller-report timestamp. Controller Lab 1.1.1 always
uses a generic USB pad; it does not select or infer a USB brand/model profile.
The user still configures the core's `J1` assignments in Main.

Main neutralizes digital input and analog triggers while the OSD is visible.
The core's LLAPI Continue policy cannot override this USB/HPS input behavior.
Main also skips normal stick/paddle and spinner forwarding in its OSD event
paths, so the HPS stick registers do not guarantee a current physical position.
USB center capture therefore uses the explicitly described cached position:
center the sticks before opening the OSD. Calibration survives opening and
closing the OSD; no paused input is counted as a new controller change.

## Rumble

Automatic profile following and the PSX/N64 detection-triggered rumble test
apply only to LLAPI. USB has no identity or plug event through this ABI, so it
never starts that automatic test. Its rumble test remains an explicit action.

`llapi_usb_rumble_test` captures the selected large/small magnitudes on an
explicit Test edge. It exposes the request for at most 250 ms of core time.
Stop, disabling the USB source, and reset force the request to zero. A held
Test control is not replayed after reset or source changes. Pass the original
Test control to the helper and gate operation with `enabled`.

Main polls the request when its rumble option is enabled and a routed Linux
device advertises `FF_RUMBLE`. The core receives no acknowledgement or
capability response. Results mean Requests On/Off, and the counter measures
explicit host test requests. They do not confirm physical movement or stop;
Main must read and deliver the zero request for the device to receive it.
