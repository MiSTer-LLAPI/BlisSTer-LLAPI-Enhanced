# Space Map Enhanced 0.2 — experimental MiSTer FPGA utility

An original storage visualizer based on our Clean Up Studio Spaces ideas.
Version 0.1 remains separately available. 0.2 is a development candidate,
not a stable release and not distributed through Update All.

## What changed
- One SPM2 report with up to 7 filesystem locations (volume + 6 largest direct folders), each with Blocks, Radial and List pages.
- D-pad left/right switches visualization; up/down switches location, wrapping to the root. Changes take effect at frame boundaries; held buttons do not repeat and OSD input is suppressed.
- The scanner traverses each selected folder one level for its largest contained directories. Folder charts use allocated folder size rather than whole-volume capacity. This is snapshot navigation, not unlimited recursive drill-down.
- SPM1 reports from 0.1 remain supported as a single page.
- Existing report remains visible after a corrupt transfer; checksum covers the scope count and all pages. No SDRAM module required.

## Use after hardware validation
Copy the RBF to the chosen Enhanced Experimental folder. Copy tools/space-map.sh, tools/spaces-layout.awk and tools/space-bundle.sh together into a directory on the card. From a MiSTer shell:
`sh /media/fat/Scripts/SpaceMap/space-bundle.sh /media/fat /media/fat/games/SpaceMap/SpaceMap.spm`
Then open the core, F12 / OSD, Load storage report and choose SpaceMap.spm.
For USB/NAS, supply its mounted absolute directory instead of /media/fat.
Do not scan a recovering NAS. The scans write only temporary files and the
explicit report destination; they do not clean, delete or move scanned data.
Separate du measurements may double-count hard links; bind mounts on the same
device may not be detectable. Inconsistencies fall back to aggregate statistics.
Scanning large folders can take time, and all values are estimates of allocated
space, quantized to low-resolution tiles. No dynamic on-core folder access yet.

## Build and verification
Quartus Lite 20.1.1, Cyclone V 5CSEBA6U23I7:
`quartus_sh --flow compile SpaceMap`.
Based on the existing Display Lab / Template_MiSTer d6324f239f43d3b357ddcd82326e10533e32af6e infrastructure. Original notices and licenses included.
`sh tests/run.sh` exercises the SPM1 format, `sh tests/run-bundle.sh` exercises
SPM2 generator and loader, 21 pages, navigation edge behavior, corruption and reset.
SPM2 binary format: ASCII SPM2, one unsigned byte scope count 1–7, 3×960
printable ASCII cells per scope (blocks, radial, list), little-endian 16-bit
additive checksum of scope count and all payload bytes. No authentication.
Timing gate and actual physical FPGA-01 video, HPS transfer, D-pad and shell
validation must pass before treating a build as qualified.
