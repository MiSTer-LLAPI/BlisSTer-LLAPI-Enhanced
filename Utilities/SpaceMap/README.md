# Space Map Enhanced 0.4 — visual storage explorer

An original MiSTer storage visualizer inspired by our Clean Up Studio Spaces.
0.1–0.3 artifacts remain available. 0.4 is experimental, not in Update All.

## Visual update
- Dark, high-contrast 320x240 interface with persistent Blocks/Radial/List tabs, status bar, selected folder highlight, and chart legend. The existing raster supports 240p, 288p and pixel-doubled 480p.
- Weighted rectangular treemap, pixel-clipped circular ring, and proportional list bars. A colour strip presents the allocation/share across the current scope.
- New host and RBF retain SPM2 wire format and 960 cells per page. The printable marker (!) at cell 0 identifies new pages; Blocks encodes nine colours with two edge bits in A–Z/0–9 tiles. The 0.4 RBF supports older pages without the marker. Pair the new host with the 0.4 RBF; do not send encoded 0.4 pages to 0.3.
- See [simulated blocks](visual-preview/view-0.png), [radial](visual-preview/view-1.png), and [list](visual-preview/view-2.png). These are actual pixel-compositor simulations at native resolution with a synthetic fixture, not physical screenshots.
- Controls: D-pad left/right changes view; up/down chooses a folder. A opens, B backs out, Select/Start move between folder pages. F12 opens the stock MiSTer report loader.
- Visual tests: `sh tests/run-visual.sh /path/to/preview-directory` exercises real report data and RTL compositor, including the ring hole, treemap dividers, selection and defined pixels. Physical HDMI/CRT output is pending hardware test.

## What changed
- The FPGA can request the root, open visible child folders, go back and change
  directory page using the existing MiSTer HPS upload-request mechanism.
- An optional Main integration scans the SD card on demand in a worker thread.
  It sends the current folder's three views (Blocks, Radial and List) as SPM2.
  The UI stays responsive while the scan runs. Each folder page shows up to six
  child directories; next/previous page reaches additional directory entries.
- Navigation uses a dynamic directory stack; scanning is bounded by time, entry
  count and depth. Partial totals are indicated; values are estimates. A folder total includes regular files directly inside it, shown subfolders, and other subfolders reachable within the same scan budget. The @ region represents allocated space not represented by the six visible entries. A folder with no subfolders still displays its own allocated space. Hard links may be counted more than once.
- Read-only live root is /media/fat. Symlinks and other device mounts are excluded.
  No deletion, move, NAS scan or modification is performed by the live scanner.
- Stock Main supports manual SPM1/SPM2 loading; live navigation requires a
  compatible patched Main. Do NOT replace the installed stable Main with this
  experimental integration until hardware validation is complete.

## Build and tests
Quartus Lite 20.1.1, Cyclone V 5CSEBA6U23I7:
`quartus_sh --flow compile SpaceMap`.
Based on the existing Display Lab / Template_MiSTer d6324f239f43d3b357ddcd82326e10533e32af6e infrastructure. Original notices and licenses included.
`sh tests/run.sh`, `sh tests/run-bundle.sh`, `sh tests/run-live.sh`.
Use host/main-user-io.patch against MiSTer Main commit
db3cdf23b786fbd3732e04306dfa773df059f0f5; copy host/spacemap_{main,session}.{cpp,h}
into the Main source root, then cross-compile with its standard toolchain.
Host requests: 0x80 root, 0x81 back, 0x83 next, 0x84 previous, 0x90–0x95 child.
Host returns one scope of SPM2 (three 960-cell ASCII pages with checksum).
Existing report remains visible after a corrupt transfer; SPM1 remains supported.
Exact controls and physical video, input, data transfer, timing and integration
must be tested on FPGA-01 before a qualified release.
