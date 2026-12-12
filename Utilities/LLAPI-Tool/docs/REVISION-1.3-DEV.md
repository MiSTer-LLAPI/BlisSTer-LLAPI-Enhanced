# Controller Lab 1.3.0-dev — first development milestone

Development only. Based on Controller Lab 1.2.0 at
`114ad68064fb8f1f6345573bcd965e9b71ed7c87`. Do not replace the 1.2.0
distribution. A successful simulation is not an FPGA qualification or a physical
controller test.

## Operator controls

- F12 > Display: Diagnostic (default, original detailed layout), Classic
  (2× controller images, 32 raw indicators per port), Performance.
- F12 > Performance tests: Timing or Analog, independent left/right stick
  selection and Start for each port. Leave the stick centered for the 512 ms
  measurement, then rotate around its gate. The eight sectors record coverage;
  compare minimum and maximum sector-peak squared radius in raw units. This is
  not a universal circularity error percentage or a hardware pass/fail.
- F12 > Controller settings: manual USB styles (Generic, PS4, PS5, Xbox, Switch)
  separately per port. These are illustrative logical-input guides, not detected
  USB identities. No new HID capability or hardware presence claim.
- Smart map: in valid native LLAPI Auto mode, explicitly start the guided test.
  Release all buttons; press and hold the requested single button until two
  matching reports arrive; release it. Six profiles have documented
  distinguishing buttons: NES A, SNES X, Mega Drive 3/6 C, PCE6 VI and Virtual Boy
  Select. The suggested map is 3.x or 4.x; never change settings or infer the
  actual adapter firmware automatically. Unsupported profiles do not guess.
- Timing: min, mean, max and peak-to-peak spread of 16 report intervals (USB:
  observed HPS state changes only). The bars saturate at 2048 us. Repeat monitor
  measures four rising-edge intervals of the selected raw autofire bit, with a
  10–500 ms supported period and 12.5% spread criterion. Reported integer Hz
  is rounded. Regular presses suggest repetition, not proof of hardware turbo.
  Generated autofire pulses remain distinct.

## Implementation and resource budget

New options use previously unused bits 100–114. Original options and all legacy,
Enhanced 1.2, Enhanced 1.3 experimental and native SNAC transport implementations
remain unchanged. Classic uses shifts to double native pixels without another
texture ROM; timing and repeat windows use power-of-two averaging, a shared
per-port timestamp, and bounded serial rate calculation outside the pixel path.
The atlas grows from 84 to 88 slots (87 illustrations plus RAW). The first 84
slots are byte-for-byte identical in both texel and metadata data. Four new
manual USB illustrations add 204,800 bits of texture storage plus metadata.
The full fitter report must quantify the trade-off; no ALM, BRAM or timing
improvement is claimed before measuring it.

![Manual USB guide artwork rendered from native ROM](controller-lab-1.3-usb-profiles.png)

## SNAC rumble — independent experimental phase, not enabled

The existing PSX and N64 readers still report rumble_supported=0. Do not send
motor or accessory commands from this milestone. Qualification requires:
- PSX controller identification, documented motor mapping negotiation, ACK and
  timeout handling, and verified zero-motor stop on shutdown or ownership change.
- N64 accessory identification that distinguishes Rumble Pak from memory and
  other accessories; validate address/data CRC and responses before any motor
  operation, and verify a stop transaction before handing off the bus.
- Explicit opt-in; no automatic rumble on insertion, bounded duration, ownership
  interlock, loss/reconnect invalidation, stop and fault behavior. Simulate
  unsupported devices, corrupt replies, timeout, switching and multiport
  isolation. Confirm on physical adapters and controllers before enabling.

## Release gate

Run all existing and new simulation fixtures, pinned Linux host tests, full
Quartus build and all existing timing gates. Compare fitter utilization and
timing against 1.2.0, check VGA/HDMI and representative physical controllers.
Additional refinements of legacy artwork and a time-series graph remain future
work. No release artifact is qualified by this milestone alone.
