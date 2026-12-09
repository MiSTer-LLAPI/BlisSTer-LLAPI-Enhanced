# Controller Lab — Complete manual

English | 9 December 2026

Choose USB, LLAPI or SNAC, check buttons and sticks, and understand what the test results mean. Start with your connection type, then work through the tests you need.

**Updated for the 1.1.3 development revision.** The public download verified on 9 December 2026 is still **1.1.2**. The main-menu source selectors, `INSERT CONTROLLER` screen and revised N64 drawing shown in this guide belong to 1.1.3, which is not yet available as a qualified public package. If you have 1.1.2, use the menu-name table below.

## What changes in 1.1.3?

- **Choose inputs on the main menu:** `User port mode`, `P1 input` and `P2 input` make USB, LLAPI and SNAC selection visible.
- **Read the selected sources on the dashboard:** the header identifies each player's input and the native adapter where relevant.
- **Wait for an LLAPI controller:** `INSERT CONTROLLER` replaces the drawing while an enabled LLAPI input has no valid report.
- **See the revised N64 drawing:** a longer centre grip, shorter outer grips and an octagonal stick gate make the controller easier to recognise. The button and axis tests keep their existing meanings.

The latest revision refines the N64 illustration. The Saturn drawings and the USB, LLAPI and SNAC test behaviour are unchanged.

## 1. Install and open Controller Lab

Controller Lab is an experimental, standalone MiSTer core with two on-screen controller slots. It does not need a game ROM or SDRAM.

1. Install the latest qualified Controller Lab package from the [official distribution](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer). The verified public package is currently [1.1.2](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md). If you already use its Update All channel, update that channel. For manual installation, extract the complete [1.1.2 SD-root package](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip) at the root of the MiSTer SD card, preserving its folders.
2. Open **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Keep a normal USB keyboard connected. Press `F12` to open the MiSTer menu.
4. Choose the connection below. Close the menu to watch button and stick activity.

The core file is installed under `_SNAC+LLAPI Enhanced/_Utilities/`. Installing or opening Controller Lab does not update adapter firmware.

## Using the available 1.1.2 package?

The public 1.1.2 package uses the earlier menu names below. Its input selections are inside `Connections` and `Controllers`; the new main-menu selectors and `INSERT CONTROLLER` screen require 1.1.3.

| In the installed 1.1.2 menu | In this 1.1.3 guide |
| --- | --- |
| `Connections` | `LLAPI / SNAC setup` |
| `Connections → User port` | `User port mode` on the main menu |
| `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` on the main menu, with `LLAPI` or `SNAC` and `USB (MiSTer)` |
| `Connections → Protocol` | `SNAC system` |
| `Controllers` | `Controller settings` |
| `Guide` | `Diagram` |
| `Driver` | `LLAPI driver` |
| `Version` | `Driver version` |
| `Polling` | `Polling mode` |
| `ACK` | `ACK mode` |
| `Autofire` | `Autofire tests` |
| `Analog` | `Analog calibration` |
| `Rumble` | `Rumble tests` |
| `Options` | `General options` |
| `Firmware` | `BlisSTer firmware` |

## 2. Choose how your controller is connected

The first menu group is USB / LLAPI / SNAC. User port mode chooses the native connection; P1 input and P2 input choose the source for each on-screen slot. USB remains available independently for either player.

**One shared native connection:** LLAPI and SNAC cannot run together on USER I/O. USB can run alongside either. A USB-shaped USER I/O connector is not a normal USB port, and an HDMI-shaped controller socket is not an HDMI video connection.

![Logical connection overview: USB into MiSTer USB, LLAPI through BlisSTer or GPA Advanced, and SNAC through the compatible adapter into USER I/O.](../assets/connections-en.png)

Connection overview, not a wiring pinout. LLAPI and SNAC are alternatives on the shared USER I/O port; USB can be selected independently for each player.

## USB controller or USB adapter

1. Connect your USB controller or adapter to a normal MiSTer USB port or hub.
2. Set `P1 input` or `P2 input` to `USB (MiSTer)`.
3. Use `Define joystick buttons` in MiSTer to configure the logical controls if needed.
4. Close the menu and press each button.

USB always shows a generic gamepad. Controller Lab receives MiSTer's mapped input values, so it cannot identify the USB model or confirm whether an idle USB controller is connected. USB input observation pauses while the menu is open.

## LLAPI with BlisSTer

1. Connect BlisSTer to the dedicated MiSTer USER I/O connection, following its hardware guide. Attach the controller with the correct BlisSTer controller cable.
2. Set `User port mode: LLAPI` and the required `P1 input` and/or `P2 input` to `LLAPI`.
3. Open `LLAPI / SNAC setup` and select `LLAPI adapter: BlisSTer 2P`.
4. Start with `Diagram: Auto` and the default Enhanced 1.2 settings. Close the menu and check the detected family and input activity.

BlisSTer provides two native LLAPI slots. You can also use one LLAPI slot and one USB slot.

## LLAPI with GamerPro Advanced

1. Use the documented [LLAPI level shifter](https://ultimatemister.com/product/gamerpro-level-shifter/) and matching wiring between GPA and MiSTer's dedicated USER I/O connection.
2. Set `User port mode: LLAPI` and `P1 input: LLAPI`.
3. In `LLAPI / SNAC setup`, choose `LLAPI adapter: GPA Adv. 1P`.
4. Use P1 for the native controller. If you also need a USB controller, set `P2 input: USB (MiSTer)`.

GPA uses one native LLAPI port here. A native P2 is shaded because that port is unavailable. Enhanced mode uses Extended ACK for this connection. The normal USB mode of GPA is tested using the USB instructions above.

## Native SNAC

1. Connect the correct SNAC interface and controller adapter to USER I/O, following that adapter's wiring guide.
2. Set `User port mode: SNAC` and the required player input to `SNAC`.
3. Open `LLAPI / SNAC setup`. Choose the matching `SNAC system` and `Adapter`.
4. For a single-port classic adapter, choose `Classic 1P`. For dedicated four-port N64 wiring, choose the required `N64 bank`: `Ports 1-2` or `Ports 3-4`.
5. Close the menu and test the controls.

Reader selections cover NES/Famicom, SNES, Mega Drive 3/6-button, Master System, PC Engine 2/6-button, Saturn Digital/3D, Atari 2600/7800, PlayStation and Nintendo 64. Use the [protocol and adapter table](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md) to check wiring and port limits; an available profile is not certification of every physical adapter.

Native SNAC is experimental. This version has no native SNAC rumble, memory-card/Pak operations, lightgun position tests, multitap operations or eight-signal SNAC8 mode. Protocols outside the table, including GameCube and Dreamcast, are not SNAC options in this core.

## 3. Find the setting you need

| Menu | Use it for |
| --- | --- |
| `LLAPI / SNAC setup` | Adapter type, SNAC system, wiring and N64 port bank. |
| `Controller settings` | Choose `Edit port`, enable the port, select its diagram and adjust LLAPI driver or button-map settings. |
| `Autofire tests` | Choose a raw button bit, generator mode and test rate. |
| `Analog calibration` | Capture stick centres and adjust the displayed deadzone, inversion or stick order. |
| `Rumble tests` | Request a short vibration test or stop both tests. |
| `General options` | Input enable, native behaviour while the menu is open, LLAPI test sync and statistics reset. |
| `BlisSTer firmware` | Check the companion firmware package and access its separate controlled update workflow. |

`Edit port` changes which player's detailed settings you are editing. Select USB, LLAPI or SNAC using `P1 input` and `P2 input` on the main menu.

![Controller Lab 1.1.3 menu showing the USB, LLAPI and SNAC source controls](../assets/menu.png)

Menu preview generated from the 1.1.3 menu definitions over simulated controller data; not a photograph of hardware.

## 4. Read the controller screen

Each panel shows its selected source, controller illustration, button activity, analog values and test results. Pressed controls light up where the selected mapping has a documented assignment. The RAW strip keeps the input bits visible when a physical button label is unknown.

- **LLAPI:** Auto follows the controller family reported by the adapter. The cable description indicates a compatible family; the passive cable does not identify itself.
- **USB:** the picture represents MiSTer's logical gamepad controls.
- **SNAC:** the picture follows the selected protocol. A picture alone does not confirm that a passive controller is connected.
- **Shaded P2:** the selected native setup only provides one usable port. Selecting `P2 input: USB (MiSTer)` makes that logical USB slot available.

**Timing values describe input reports.** LLAPI intervals and age describe adapter communication. USB intervals describe changes observed in MiSTer's logical input values. They are not button-to-screen latency measurements or USB polling-rate measurements.

![Simulated Controller Lab 1.1.3 dashboard with the revised N64 illustration and valid LLAPI reports for both players.](../assets/dashboard.png)

Synthetic RTL simulation of the latest 1.1.3 revision: both LLAPI slots have valid reports and show the revised N64 drawing. This is a preview, not a physical MiSTer test.

## What does INSERT CONTROLLER mean?

In 1.1.3, an enabled LLAPI slot without a valid controller report hides the previous controller picture and displays `INSERT CONTROLLER`. When valid reports return, the detected illustration returns.

This means the core is waiting for a valid LLAPI report. A loose cable, interrupted link or unplugged controller can produce that state. Intentional disable, switching, suspended tests and unavailable ports have their own states. USB and passive SNAC do not use this as a physical connection detector.

![LLAPI player 1 waiting for a controller report with its previous picture removed](../assets/unplug.png)

Simulated 1.1.3 waiting state: the old drawing disappears while P1 awaits a valid LLAPI report.

## Understanding the revised N64 drawing

The N64 illustration now has a narrower body, a longer centre grip and shorter outer grips. The stick uses an octagonal gate and a small grey cap. The small `Z` indicator represents the rear trigger.

The illustration keeps all fourteen canonical button roles and the existing `ST-X` / `ST-Y` axes. The revised proportions do not change button mapping, calibration or compatibility. The Saturn drawings are unchanged.

![Source-derived artwork preview of the revised N64 controller beside the unchanged Saturn Digital controller.](../assets/n64.png)

Artwork preview generated from the 1.1.3 source: revised N64 on the left, unchanged Saturn Digital on the right. Not a photograph or a physical MiSTer capture.

## 5. Test buttons, sticks, autofire and rumble

## Buttons and directions

Press each direction and button separately, then try combinations. Check that the corresponding indicator activates and clears on release. If a button moves a RAW bit but the label is wrong, review the mapping before assuming the controller is faulty.

For LLAPI, `Diagram`, `Button map` and `LLAPI driver` are separate settings. A matching picture does not establish a correct firmware map. Choose a 3.x or 4.x map only when you know it matches the adapter; `Unknown` retains raw indicators for uncertain assignments. Changing the map does not flash firmware.

## Analog sticks and calibration

1. Move each stick slowly through its range, then let it return to centre. Observe the raw values and range.
2. Leave the sticks centred **before opening the menu**, especially for USB.
3. Open `Analog calibration` and use `Capture center` for the correct player.
4. Choose `Display: Calibrated`. Start with a small `Deadzone`; available values are 0, 2, 4, 8 and 16.
5. Use `Invert X`, `Invert Y` or `Swap sticks` only as needed. Close the menu and compare the results.

USB captures the last observed stick values before the menu opened. Calibration changes the displayed stick X/Y values inside Controller Lab; it does not calibrate the adapter or other cores. Raw values remain available.

## Autofire

1. Watch RAW activity and identify the button bit you want to test.
2. In `Autofire tests`, choose that `Raw bit` and set `Generator: Hold`.
3. Select `Rate`: 5, 10, 15, 20 or 30 Hz.
4. Release the button, then press and hold it again. Compare raw input, generated output and the pulse counters.
5. Set the generator to `Off` when finished.

A fresh release and press is required after enabling the test, changing settings or reconnecting. This is a visible laboratory test signal; it does not write a turbo setting to the controller or enable autofire in another core.

## Rumble

Open `Rumble tests` and use `Test port 1` or `Test port 2`. Use `Stop both tests` to stop the core's test requests. Manual exercises use a short host window of about 250 ms.

- **LLAPI:** the automatic `LLAPI auto PSX-N64` option is on by default and requests one brief test after a stable supported identity is received. N64 needs a Rumble Pak.
- **USB:** choose `USB motors: Both`, `Large` or `Small`. MiSTer Main, its rumble option and the connected device must support the request.
- **SNAC:** native rumble is not implemented in this version.

A displayed request or sent status does not confirm physical motor movement. `Duration byte` and `Level byte` are firmware parameter values, not calibrated physical units.

## 6. Advanced LLAPI options

Keep the default **Enhanced 1.2 / Immediate / Extended ACK / Auto** settings for a first check. Change one option at a time when comparing behaviour.

- `Legacy + Josh` preserves the original LLAPI transport and Josh's rumble path.
- `Enhanced 1.2` is the preserved enhanced driver; `Enhanced 1.3 EXP` is a separate experimental transport option.
- Driver selection is independent of adapter firmware. Legacy does not mean firmware 3.x, and Enhanced does not mean firmware 4.x.
- `LLAPI sync` selects a test synchronisation source. It does not change the video output to 50 Hz or create a 15 kHz CRT mode.
- `User port OSD` controls whether native tests continue or suspend while the menu is open. USB observation has its own menu pause.

Use `Clear statistics` to begin a fresh measurement after checking the configuration. The profile catalogue and illustrations describe available test references; they are not a list of physically certified controllers.

## 7. BlisSTer firmware: package checks

Ordinary controller testing does not require opening the firmware section. The optional firmware companion is **BlisSTer-only**; GPA firmware programming is not included.

With the complete package installed, the companion installer is under **Scripts → llapi_tool_firmware_install**. The helper starts in `CHECK-ONLY` mode. Opening the core, entering firmware mode or choosing `Check package` does not flash the adapter.

The documented package contains firmware image `3.0.034.1`; it does not establish the version already installed on your adapter. Actual programming is a separate experimental procedure with an explicitly enabled helper and RESET confirmations. Physical flashing validation remains pending. Use the [detailed firmware companion guide](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md) before considering an update.

## Troubleshooting

| What you see | What to check |
| --- | --- |
| No button activity | Check P1/P2 input, the adapter setting and the cable. For USB, check MiSTer's mapping and close the menu. |
| P2 is shaded | Check native port capacity. GPA and classic 1P setups use P1. Choose USB for P2 if required. |
| The picture is correct but labels are wrong | Check the LLAPI button map. Use RAW activity to identify which input is arriving. |
| INSERT CONTROLLER remains visible | Check controller seating, the correct cable, adapter mode and USER I/O connection. It means no valid LLAPI report has arrived. |
| The SNAC picture remains with no controller | It represents the selected protocol. Passive SNAC cannot reliably infer controller presence. |
| USB sticks do not respond in the menu | Close the menu. Centre the sticks before reopening it to capture the centre. |
| Autofire does not start | Select the active raw bit, enable Hold, then release and press the button again. |
| Rumble is requested but there is no vibration | Check device support, accessory, power and USB rumble settings as applicable. A request is not motor feedback; native SNAC rumble is unavailable. |
| Menus look different | Check the Controller Lab version shown on screen. This guide describes 1.1.3. |

## Downloads and reference guides

- [Official Controller Lab distribution and release information](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer)
- [Complete Controller Lab 1.1.3 reference](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md)
- [Adapters and native player limits](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md)
- [Controller, cable and profile coverage](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md)
- [SNAC Tutorials & Support](https://ultimatemister.com/tutorials/snac/)
- [DaemonBite USB setup guide](https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/)
- [Latest 1.1.3 revision notes and N64 changes](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md)
- [Public 1.1.2 release notes and installation packages](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md)

## Need help with a test?

[Contact Ultimate MiSTer support](https://ultimatemister.com/contact-us/) with the Controller Lab version, connection type, adapter and controller model, cable, selected P1/P2 input and a photo of the complete screen. For an LLAPI mapping issue, also include the selected driver, ID table and button map. Describe what you pressed and what appeared.

---

Updated 9 December 2026 for the latest 1.1.3 development revision. The verified public package remains 1.1.2. Menu names stay in English to match the MiSTer screen. Illustrations are labelled previews or simulations; compatibility depends on the exact controller, adapter, cable and firmware.
