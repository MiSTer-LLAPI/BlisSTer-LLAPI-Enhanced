# Controller Lab — Quick-start

English | 9 December 2026

**Public package: 1.1.2. Development guide: 1.1.3.** The public download verified on 9 December 2026 is 1.1.2. The new main-menu selectors and `INSERT CONTROLLER` screen belong to 1.1.3, which is not yet a qualified public package. Both menu locations are shown below.

## 1. Install and open Controller Lab

1. Install the public package from the [official distribution](https://github.com/MiSTer-LLAPI/LLAPI_folder_MiSTer) through its Update All channel, or extract the complete SD-root package at the root of the SD card. No game ROM or SDRAM is needed.
2. Open **SNAC+LLAPI Enhanced → Utilities → Controller Lab**.
3. Press `F12` on a USB keyboard to open the menu and choose the connection. Close the menu to observe inputs.

## 2. Choose how your controller is connected

![Logical connection overview: USB into MiSTer USB, LLAPI through BlisSTer or GPA Advanced, and SNAC through the compatible adapter into USER I/O.](../assets/connections-en.png)

Connection overview, not a wiring pinout. LLAPI and SNAC are alternatives on the shared USER I/O port; USB can be selected independently for each player.

| Connection | Setup and available inputs |
| --- | --- |
| **USB** | Use a normal USB port. Choose `USB (MiSTer)` for the player and use `Define joystick buttons` if mapping is needed. |
| **BlisSTer** | Use dedicated USER I/O. Select `LLAPI` and `BlisSTer 2P`. Native P1 and P2 are available. |
| **GamerPro Advanced** | Use the documented level shifter and USER I/O wiring. Select `LLAPI` and `GPA Adv. 1P`. Use native P1; P2 can use USB. |
| **SNAC** | Use a compatible interface on USER I/O. Select `SNAC` and match the system and adapter. Choose `Classic 1P` for a single-port classic adapter; dedicated four-port N64 uses `Ports 1-2` / `Ports 3-4`. |

**One shared native connection:** LLAPI and SNAC cannot run together on USER I/O. USB can run alongside either. A USB-shaped USER I/O connector is not a normal USB port, and an HDMI-shaped controller socket is not an HDMI video connection.

## 3. Find the controls in your version

| Setting | Public 1.1.2 | Development 1.1.3 |
| --- | --- | --- |
| Native mode | `Connections → User port` | `User port mode` on the main menu |
| Player input source | `Controllers → Edit port → Source: User port / MiSTer USB` | `P1 input` / `P2 input` on the main menu |
| Adapter and SNAC system | In `Connections`; SNAC system is `Protocol` | In `LLAPI / SNAC setup`; use `SNAC system` |
| Tests | `Analog` / `Autofire` / `Rumble` | `Analog calibration` / `Autofire tests` / `Rumble tests` |

## 4. Run the tests

1. **Buttons:** press and release each direction and button. If RAW reacts but the label is wrong, check the button map.
2. **Sticks:** move through the full range, then centre the sticks before opening the menu. Use `Capture center` and compare `Display: Calibrated`. This changes the display inside Controller Lab.
3. **Autofire:** select the active `Raw bit`, `Generator: Hold` and a supported `Rate` from 5 to 30 Hz. Release, press again and hold. Return to `Off` afterwards.
4. **Rumble:** use `Test port 1` / `Test port 2` and stop requests with `Stop both tests`. N64 needs a Rumble Pak. USB needs MiSTer Main and device support; native SNAC rumble is not implemented.

## Read the results

**P2 shaded:** check native port capacity or select USB for P2. **No USB activity:** close the menu and check the mapping.

**INSERT CONTROLLER in 1.1.3:** waiting for a valid LLAPI report; check the cable and connection. USB shows a generic picture and passive SNAC shows the selected protocol. Their pictures do not prove physical presence.

**Measurement limits:** report intervals are not button-to-screen latency. A sent rumble request is not motor feedback. Normal tests do not require firmware flashing.

## Full instructions and support

The [complete manual](Controller-Lab-Manual-en.pdf) covers all menus, SNAC limits, mapping and the experimental firmware workflow. For [support](https://ultimatemister.com/contact-us/), include the version, connection, controller and adapter, settings and a photo of the complete screen.

Updated 9 December 2026 for the latest 1.1.3 development revision. The verified public package remains 1.1.2. Menu names stay in English to match the MiSTer screen. Illustrations are labelled previews or simulations; compatibility depends on the exact controller, adapter, cable and firmware.
