# Controller Lab — Tutorials & Support

Tutorial language: **English** · [Português](Tutorial-pt.md) · [Español](Tutorial-es.md) · [Français](Tutorial-fr.md) · [Deutsch](Tutorial-de.md) · [Italiano](Tutorial-it.md) · [日本語](Tutorial-ja.md)

**MISTER FPGA · CONTROLLER LAB**

## Connect your controller. See every input.

Choose USB, LLAPI or SNAC, check buttons and sticks, and understand what the test results mean. Start with your connection type, then work through the tests you need.

[Quick start](#1-install-and-open-controller-lab) · [Choose a connection](#2-choose-how-your-controller-is-connected) · [Run the tests](#5-test-buttons-sticks-autofire-and-rumble) · [Troubleshooting](#troubleshooting)

<strong>Updated for the 1.1.3 development revision.</strong> The public download verified on 9 December 2026 is still <strong>1.1.2</strong>. The main-menu source selectors, <code>INSERT CONTROLLER</code> screen and revised N64 drawing shown in this guide belong to 1.1.3, which is not yet available as a qualified public package. If you have 1.1.2, use the menu-name table below.

## What changes in 1.1.3?

<ul><li><strong>Choose inputs on the main menu:</strong> <code>User port mode</code>, <code>P1 input</code> and <code>P2 input</code> make USB, LLAPI and SNAC selection visible.</li><li><strong>Read the selected sources on the dashboard:</strong> the header identifies each player's input and the native adapter where relevant.</li><li><strong>Wait for an LLAPI controller:</strong> <code>INSERT CONTROLLER</code> replaces the drawing while an enabled LLAPI input has no valid report.</li><li><strong>See the revised N64 drawing:</strong> a longer centre grip, shorter outer grips and an octagonal stick gate make the controller easier to recognise. The button and axis tests keep their existing meanings.</li></ul><p>The latest revision refines the N64 illustration. The Saturn drawings and the USB, LLAPI and SNAC test behaviour are unchanged.</p>

### Using the available 1.1.2 package?

<p>The public 1.1.2 package uses the earlier menu names below. Its input selections are inside <code>Connections</code> and <code>Controllers</code>; the new main-menu selectors and <code>INSERT CONTROLLER</code> screen require 1.1.3.</p><div class="cl-table-wrap"><table><thead><tr><th>In the installed 1.1.2 menu</th><th>In this 1.1.3 guide</th></tr></thead><tbody><tr><td><code>Connections</code></td><td><code>LLAPI / SNAC setup</code></td></tr><tr><td><code>Connections → User port</code></td><td><code>User port mode</code> on the main menu</td></tr><tr><td><code>Controllers → Edit port → Source: User port / MiSTer USB</code></td><td><code>P1 input</code> / <code>P2 input</code> on the main menu, with <code>LLAPI</code> or <code>SNAC</code> and <code>USB (MiSTer)</code></td></tr><tr><td><code>Connections → Protocol</code></td><td><code>SNAC system</code></td></tr><tr><td><code>Controllers</code></td><td><code>Controller settings</code></td></tr><tr><td><code>Guide</code></td><td><code>Diagram</code></td></tr><tr><td><code>Driver</code></td><td><code>LLAPI driver</code></td></tr><tr><td><code>Version</code></td><td><code>Driver version</code></td></tr><tr><td><code>Polling</code></td><td><code>Polling mode</code></td></tr><tr><td><code>ACK</code></td><td><code>ACK mode</code></td></tr><tr><td><code>Autofire</code></td><td><code>Autofire tests</code></td></tr><tr><td><code>Analog</code></td><td><code>Analog calibration</code></td></tr><tr><td><code>Rumble</code></td><td><code>Rumble tests</code></td></tr><tr><td><code>Options</code></td><td><code>General options</code></td></tr><tr><td><code>Firmware</code></td><td><code>BlisSTer firmware</code></td></tr></tbody></table></div>

## 1. Install and open Controller Lab

<p>Controller Lab is an experimental, standalone MiSTer core with two on-screen controller slots. It does not need a game ROM or SDRAM.</p><ol><li>Install the latest qualified Controller Lab package from the <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">official distribution</a>. The verified public package is currently <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">1.1.2</a>. If you already use its Update All channel, update that channel. For manual installation, extract the complete <a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/1.1.2/Controller_Lab_MiSTer_20261209.zip">1.1.2 SD-root package</a> at the root of the MiSTer SD card, preserving its folders.</li><li>Open <strong>SNAC+LLAPI Enhanced → Utilities → Controller Lab</strong>.</li><li>Keep a normal USB keyboard connected. Press <kbd>F12</kbd> to open the MiSTer menu.</li><li>Choose the connection below. Close the menu to watch button and stick activity.</li></ol><p>The core file is installed under <code>_SNAC+LLAPI Enhanced/_Utilities/</code>. Installing or opening Controller Lab does not update adapter firmware.</p>

## 2. Choose how your controller is connected

The first menu group is USB / LLAPI / SNAC. User port mode chooses the native connection; P1 input and P2 input choose the source for each on-screen slot. USB remains available independently for either player.

![Logical connection overview: USB into MiSTer USB, LLAPI through BlisSTer or GPA Advanced, and SNAC through the compatible adapter into USER I/O.](assets/connections-en.png)

*Connection overview, not a wiring pinout. LLAPI and SNAC are alternatives on the shared USER I/O port; USB can be selected independently for each player.*

### USB controller or USB adapter

<ol><li>Connect your USB controller or adapter to a normal MiSTer USB port or hub.</li><li>Set <code>P1 input</code> or <code>P2 input</code> to <code>USB (MiSTer)</code>.</li><li>Use <code>Define joystick buttons</code> in MiSTer to configure the logical controls if needed.</li><li>Close the menu and press each button.</li></ol><p>USB always shows a generic gamepad. Controller Lab receives MiSTer's mapped input values, so it cannot identify the USB model or confirm whether an idle USB controller is connected. USB input observation pauses while the menu is open.</p>

### LLAPI with BlisSTer

<ol><li>Connect BlisSTer to the dedicated MiSTer USER I/O connection, following its hardware guide. Attach the controller with the correct BlisSTer controller cable.</li><li>Set <code>User port mode: LLAPI</code> and the required <code>P1 input</code> and/or <code>P2 input</code> to <code>LLAPI</code>.</li><li>Open <code>LLAPI / SNAC setup</code> and select <code>LLAPI adapter: BlisSTer 2P</code>.</li><li>Start with <code>Diagram: Auto</code> and the default Enhanced 1.2 settings. Close the menu and check the detected family and input activity.</li></ol><p>BlisSTer provides two native LLAPI slots. You can also use one LLAPI slot and one USB slot.</p>

### LLAPI with GamerPro Advanced

<ol><li>Use the documented <a href="https://ultimatemister.com/product/gamerpro-level-shifter/">LLAPI level shifter</a> and matching wiring between GPA and MiSTer's dedicated USER I/O connection.</li><li>Set <code>User port mode: LLAPI</code> and <code>P1 input: LLAPI</code>.</li><li>In <code>LLAPI / SNAC setup</code>, choose <code>LLAPI adapter: GPA Adv. 1P</code>.</li><li>Use P1 for the native controller. If you also need a USB controller, set <code>P2 input: USB (MiSTer)</code>.</li></ol><p>GPA uses one native LLAPI port here. A native P2 is shaded because that port is unavailable. Enhanced mode uses Extended ACK for this connection. The normal USB mode of GPA is tested using the USB instructions above.</p>

### Native SNAC

<ol><li>Connect the correct SNAC interface and controller adapter to USER I/O, following that adapter's wiring guide.</li><li>Set <code>User port mode: SNAC</code> and the required player input to <code>SNAC</code>.</li><li>Open <code>LLAPI / SNAC setup</code>. Choose the matching <code>SNAC system</code> and <code>Adapter</code>.</li><li>For a single-port classic adapter, choose <code>Classic 1P</code>. For dedicated four-port N64 wiring, choose the required <code>N64 bank</code>: <code>Ports 1-2</code> or <code>Ports 3-4</code>.</li><li>Close the menu and test the controls.</li></ol><p>Reader selections cover NES/Famicom, SNES, Mega Drive 3/6-button, Master System, PC Engine 2/6-button, Saturn Digital/3D, Atari 2600/7800, PlayStation and Nintendo 64. Use the <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/SNAC.md">protocol and adapter table</a> to check wiring and port limits; an available profile is not certification of every physical adapter.</p><p>Native SNAC is experimental. This version has no native SNAC rumble, memory-card/Pak operations, lightgun position tests, multitap operations or eight-signal SNAC8 mode. Protocols outside the table, including GameCube and Dreamcast, are not SNAC options in this core.</p>

<strong>One shared native connection:</strong> LLAPI and SNAC cannot run together on USER I/O. USB can run alongside either. A USB-shaped USER I/O connector is not a normal USB port, and an HDMI-shaped controller socket is not an HDMI video connection.

## 3. Find the setting you need

![Controller Lab 1.1.3 menu showing the USB, LLAPI and SNAC source controls](assets/menu.png)

*Menu preview generated from the 1.1.3 menu definitions over simulated controller data; not a photograph of hardware.*

<div class="cl-table-wrap"><table><thead><tr><th>Menu</th><th>Use it for</th></tr></thead><tbody><tr><td><code>LLAPI / SNAC setup</code></td><td>Adapter type, SNAC system, wiring and N64 port bank.</td></tr><tr><td><code>Controller settings</code></td><td>Choose <code>Edit port</code>, enable the port, select its diagram and adjust LLAPI driver or button-map settings.</td></tr><tr><td><code>Autofire tests</code></td><td>Choose a raw button bit, generator mode and test rate.</td></tr><tr><td><code>Analog calibration</code></td><td>Capture stick centres and adjust the displayed deadzone, inversion or stick order.</td></tr><tr><td><code>Rumble tests</code></td><td>Request a short vibration test or stop both tests.</td></tr><tr><td><code>General options</code></td><td>Input enable, native behaviour while the menu is open, LLAPI test sync and statistics reset.</td></tr><tr><td><code>BlisSTer firmware</code></td><td>Check the companion firmware package and access its separate controlled update workflow.</td></tr></tbody></table></div><p><code>Edit port</code> changes which player's detailed settings you are editing. Select USB, LLAPI or SNAC using <code>P1 input</code> and <code>P2 input</code> on the main menu.</p>

## 4. Read the controller screen

<p>Each panel shows its selected source, controller illustration, button activity, analog values and test results. Pressed controls light up where the selected mapping has a documented assignment. The RAW strip keeps the input bits visible when a physical button label is unknown.</p><ul><li><strong>LLAPI:</strong> Auto follows the controller family reported by the adapter. The cable description indicates a compatible family; the passive cable does not identify itself.</li><li><strong>USB:</strong> the picture represents MiSTer's logical gamepad controls.</li><li><strong>SNAC:</strong> the picture follows the selected protocol. A picture alone does not confirm that a passive controller is connected.</li><li><strong>Shaded P2:</strong> the selected native setup only provides one usable port. Selecting <code>P2 input: USB (MiSTer)</code> makes that logical USB slot available.</li></ul><p><strong>Timing values describe input reports.</strong> LLAPI intervals and age describe adapter communication. USB intervals describe changes observed in MiSTer's logical input values. They are not button-to-screen latency measurements or USB polling-rate measurements.</p>

![Simulated Controller Lab 1.1.3 dashboard with the revised N64 illustration and valid LLAPI reports for both players.](assets/dashboard.png)

*Synthetic RTL simulation of the latest 1.1.3 revision: both LLAPI slots have valid reports and show the revised N64 drawing. This is a preview, not a physical MiSTer test.*

### What does INSERT CONTROLLER mean?

<p>In 1.1.3, an enabled LLAPI slot without a valid controller report hides the previous controller picture and displays <code>INSERT CONTROLLER</code>. When valid reports return, the detected illustration returns.</p><p>This means the core is waiting for a valid LLAPI report. A loose cable, interrupted link or unplugged controller can produce that state. Intentional disable, switching, suspended tests and unavailable ports have their own states. USB and passive SNAC do not use this as a physical connection detector.</p>

![LLAPI player 1 waiting for a controller report with its previous picture removed](assets/unplug.png)

*Simulated 1.1.3 waiting state: the old drawing disappears while P1 awaits a valid LLAPI report.*

### Understanding the revised N64 drawing

<p>The N64 illustration now has a narrower body, a longer centre grip and shorter outer grips. The stick uses an octagonal gate and a small grey cap. The small <code>Z</code> indicator represents the rear trigger.</p><p>The illustration keeps all fourteen canonical button roles and the existing <code>ST-X</code> / <code>ST-Y</code> axes. The revised proportions do not change button mapping, calibration or compatibility. The Saturn drawings are unchanged.</p>

![Source-derived artwork preview of the revised N64 controller beside the unchanged Saturn Digital controller.](assets/n64.png)

*Artwork preview generated from the 1.1.3 source: revised N64 on the left, unchanged Saturn Digital on the right. Not a photograph or a physical MiSTer capture.*

## 5. Test buttons, sticks, autofire and rumble

### Buttons and directions

<p>Press each direction and button separately, then try combinations. Check that the corresponding indicator activates and clears on release. If a button moves a RAW bit but the label is wrong, review the mapping before assuming the controller is faulty.</p><p>For LLAPI, <code>Diagram</code>, <code>Button map</code> and <code>LLAPI driver</code> are separate settings. A matching picture does not establish a correct firmware map. Choose a 3.x or 4.x map only when you know it matches the adapter; <code>Unknown</code> retains raw indicators for uncertain assignments. Changing the map does not flash firmware.</p>

### Analog sticks and calibration

<ol><li>Move each stick slowly through its range, then let it return to centre. Observe the raw values and range.</li><li>Leave the sticks centred <strong>before opening the menu</strong>, especially for USB.</li><li>Open <code>Analog calibration</code> and use <code>Capture center</code> for the correct player.</li><li>Choose <code>Display: Calibrated</code>. Start with a small <code>Deadzone</code>; available values are 0, 2, 4, 8 and 16.</li><li>Use <code>Invert X</code>, <code>Invert Y</code> or <code>Swap sticks</code> only as needed. Close the menu and compare the results.</li></ol><p>USB captures the last observed stick values before the menu opened. Calibration changes the displayed stick X/Y values inside Controller Lab; it does not calibrate the adapter or other cores. Raw values remain available.</p>

### Autofire

<ol><li>Watch RAW activity and identify the button bit you want to test.</li><li>In <code>Autofire tests</code>, choose that <code>Raw bit</code> and set <code>Generator: Hold</code>.</li><li>Select <code>Rate</code>: 5, 10, 15, 20 or 30 Hz.</li><li>Release the button, then press and hold it again. Compare raw input, generated output and the pulse counters.</li><li>Set the generator to <code>Off</code> when finished.</li></ol><p>A fresh release and press is required after enabling the test, changing settings or reconnecting. This is a visible laboratory test signal; it does not write a turbo setting to the controller or enable autofire in another core.</p>

### Rumble

<p>Open <code>Rumble tests</code> and use <code>Test port 1</code> or <code>Test port 2</code>. Use <code>Stop both tests</code> to stop the core's test requests. Manual exercises use a short host window of about 250 ms.</p><ul><li><strong>LLAPI:</strong> the automatic <code>LLAPI auto PSX-N64</code> option is on by default and requests one brief test after a stable supported identity is received. N64 needs a Rumble Pak.</li><li><strong>USB:</strong> choose <code>USB motors: Both</code>, <code>Large</code> or <code>Small</code>. MiSTer Main, its rumble option and the connected device must support the request.</li><li><strong>SNAC:</strong> native rumble is not implemented in this version.</li></ul><p>A displayed request or sent status does not confirm physical motor movement. <code>Duration byte</code> and <code>Level byte</code> are firmware parameter values, not calibrated physical units.</p>

## 6. Advanced LLAPI options

<p>Keep the default <strong>Enhanced 1.2 / Immediate / Extended ACK / Auto</strong> settings for a first check. Change one option at a time when comparing behaviour.</p><ul><li><code>Legacy + Josh</code> preserves the original LLAPI transport and Josh's rumble path.</li><li><code>Enhanced 1.2</code> is the preserved enhanced driver; <code>Enhanced 1.3 EXP</code> is a separate experimental transport option.</li><li>Driver selection is independent of adapter firmware. Legacy does not mean firmware 3.x, and Enhanced does not mean firmware 4.x.</li><li><code>LLAPI sync</code> selects a test synchronisation source. It does not change the video output to 50 Hz or create a 15 kHz CRT mode.</li><li><code>User port OSD</code> controls whether native tests continue or suspend while the menu is open. USB observation has its own menu pause.</li></ul><p>Use <code>Clear statistics</code> to begin a fresh measurement after checking the configuration. The profile catalogue and illustrations describe available test references; they are not a list of physically certified controllers.</p>

## 7. BlisSTer firmware: package checks

<p>Ordinary controller testing does not require opening the firmware section. The optional firmware companion is <strong>BlisSTer-only</strong>; GPA firmware programming is not included.</p><p>With the complete package installed, the companion installer is under <strong>Scripts → llapi_tool_firmware_install</strong>. The helper starts in <code>CHECK-ONLY</code> mode. Opening the core, entering firmware mode or choosing <code>Check package</code> does not flash the adapter.</p><p>The documented package contains firmware image <code>3.0.034.1</code>; it does not establish the version already installed on your adapter. Actual programming is a separate experimental procedure with an explicitly enabled helper and RESET confirmations. Physical flashing validation remains pending. Use the <a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/firmware/README.md">detailed firmware companion guide</a> before considering an update.</p>

## Troubleshooting

<div class="cl-table-wrap"><table><thead><tr><th>What you see</th><th>What to check</th></tr></thead><tbody><tr><td>No button activity</td><td>Check P1/P2 input, the adapter setting and the cable. For USB, check MiSTer's mapping and close the menu.</td></tr><tr><td>P2 is shaded</td><td>Check native port capacity. GPA and classic 1P setups use P1. Choose USB for P2 if required.</td></tr><tr><td>The picture is correct but labels are wrong</td><td>Check the LLAPI button map. Use RAW activity to identify which input is arriving.</td></tr><tr><td>INSERT CONTROLLER remains visible</td><td>Check controller seating, the correct cable, adapter mode and USER I/O connection. It means no valid LLAPI report has arrived.</td></tr><tr><td>The SNAC picture remains with no controller</td><td>It represents the selected protocol. Passive SNAC cannot reliably infer controller presence.</td></tr><tr><td>USB sticks do not respond in the menu</td><td>Close the menu. Centre the sticks before reopening it to capture the centre.</td></tr><tr><td>Autofire does not start</td><td>Select the active raw bit, enable Hold, then release and press the button again.</td></tr><tr><td>Rumble is requested but there is no vibration</td><td>Check device support, accessory, power and USB rumble settings as applicable. A request is not motor feedback; native SNAC rumble is unavailable.</td></tr><tr><td>Menus look different</td><td>Check the Controller Lab version shown on screen. This guide describes 1.1.3.</td></tr></tbody></table></div>

## Download the manuals

Download the complete manual and quick-start guide in English. Use the language selector to choose another language. The same manuals in all seven languages are also available on GitHub.

- [Complete manual — English (PDF)](manuals/Controller-Lab-Manual-en.pdf) · [Markdown](manuals/Controller-Lab-Manual-en.md)
- [Quick-start guide — English (PDF)](manuals/Controller-Lab-Quick-Start-en.pdf) · [Markdown](manuals/Controller-Lab-Quick-Start-en.md)
- [All manuals on GitHub](README.md)

## Downloads and reference guides

<ul><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer">Official Controller Lab distribution and release information</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/README.md">Complete Controller Lab 1.1.3 reference</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/ADAPTERS.md">Adapters and native player limits</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/CABLE_PROFILE_COVERAGE.md">Controller, cable and profile coverage</a></li><li><a href="https://ultimatemister.com/tutorials/snac/">SNAC Tutorials &amp; Support</a></li><li><a href="https://ultimatemister.com/how-to-use-daemonbite-usb-controller-adapters-on-mister-fpga/">DaemonBite USB setup guide</a></li><li><a href="https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/blob/28bf50853a9aae0611c938edeebf9d6e17409bf6/Utilities/LLAPI-Tool/docs/REVISION-1.1.3.md">Latest 1.1.3 revision notes and N64 changes</a></li><li><a href="https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer/blob/5a8fc03785967d9b88554752eec709d12b3b12ea/.github/releases/Controller-Lab-1.1.2-20261209.md">Public 1.1.2 release notes and installation packages</a></li></ul>

## Need help with a test?

<p><a href="https://ultimatemister.com/contact-us/">Contact Ultimate MiSTer support</a> with the Controller Lab version, connection type, adapter and controller model, cable, selected P1/P2 input and a photo of the complete screen. For an LLAPI mapping issue, also include the selected driver, ID table and button map. Describe what you pressed and what appeared.</p>

Updated 9 December 2026 for the latest 1.1.3 development revision. The verified public package remains 1.1.2. Menu names stay in English to match the MiSTer screen. Illustrations are labelled previews or simulations; compatibility depends on the exact controller, adapter, cable and firmware.

[Back to the top](#controller-lab--tutorials--support)
