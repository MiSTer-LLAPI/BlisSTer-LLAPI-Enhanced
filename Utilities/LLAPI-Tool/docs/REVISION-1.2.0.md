# Controller Lab 1.2.0 candidate

This revision builds on [1.1.3](https://github.com/MiSTer-LLAPI/BlisSTer-LLAPI-Enhanced/commit/b1b12bb6d4f5fa47a94aea1ed0a31580387a1526). Existing per-player settings, including manual 3.x and 4.x button maps, keep their original bit positions. The configuration schema remains v1.

## Choose the connection in F12

**User port mode** sets one protocol for the physical USER I/O socket. The next line opens the setup for that protocol. **P1 input** and **P2 input** select a native slot or its corresponding MiSTer USB input. Changing a source to USB does not switch the USER I/O protocol for the other player.

| Hardware | Setup | Available native slots |
| --- | --- | --- |
| BlisSTer | LLAPI setup → BlisSTer 2P | P1 and P2 |
| GPA Advanced | LLAPI setup → GPA Adv. 1P | P1 |
| Single NES or SNES adapter | SNAC setup → matching system → Classic 1P | P1 |
| Dual NES or SNES adapter | SNAC setup → matching system → Classic / Mini | P1 and P2, same system |
| PlayStation dual adapter | SNAC setup → PlayStation → PSX 2P | P1 and P2 |
| Nintendo 64 Mini | SNAC setup → Nintendo 64 → Classic / Mini | P1 |
| Nintendo 64 four-port adapter | SNAC setup → Nintendo 64 → N64 4P | One selected pair at a time |

A slot marked **Unavailable** can still be switched to **USB (MiSTer)**. When a passive reader cannot verify physical presence, **SAMPLING ONLY** describes the reader activity. A diagram or successful sample alone cannot establish that a controller is connected. See the [SNAC adapter guide](SNAC.md) for the remaining systems and wiring restrictions.

The following previews reconstruct the menu from the core's configuration string over simulated video. They use synthetic inputs. Hardware captures and menu styling may differ.

| LLAPI with BlisSTer | SNAC with Classic 1P | SNAC with PSX 2P |
| --- | --- | --- |
| [![LLAPI setup](controller-lab-1.2.0-llapi.png)](controller-lab-1.2.0-llapi.png) | [![SNAC setup with P2 unavailable](controller-lab-1.2.0-snac-1p.png)](controller-lab-1.2.0-snac-1p.png) | [![SNAC setup with two native slots](controller-lab-1.2.0-snac-2p.png)](controller-lab-1.2.0-snac-2p.png) |

## Check the SNES X button

Open **F12 → Controller settings → Edit port** and choose the player. **Button map** is next to **Diagram**. With the current SNES ID, press X alone and read the highlighted raw bit. Select **3.x** for B03 or **4.x** for B02. Hold X to check that its highlight persists, then release it. If neither bit matches, keep the raw data visible and investigate the adapter mapping.

Auto compares each raw bit and axis against both references. Across 55 profiles, 20 have matching references, 12 share a subset and 23 have no common fields. See the [profile matrix](CABLE_PROFILE_COVERAGE.md). A matching reference does not establish physical compatibility.

On SNES, Auto can show B, A, L, R, Select, Start and the directional pad. A single X or Y is ambiguous until a map is selected. With both pressed, both maps agree on the pair of lit buttons. The diagram can therefore light both while the grid retains the raw labels for these two bits. The firmware version is never inferred from an isolated press. Raw mode remains available.

![Simulated SNES Auto on P1 with 0x8F and manual 3.x on P2 with X held](controller-lab-1.2.0-auto.png)

The video regression checks P1 with 0x8F, an isolated disputed B03, P2 with 3.x X held and released, and player isolation.

## Before distribution

Check Linux regressions, synthesis, the Quartus build and all timing results for this commit. Test the F12 menu on Main, the two SNAC adapter settings and SNES press, hold and release on physical hardware. The images above provide simulation evidence only. This candidate does not update a MiSTer or the published catalogue.
