# SPM2 chart layout invariants
The live host fixture covers seven reports (21 views, 2,016 treemap tiles) across root, two pages, a hidden-page leaf and an empty folder. It checks frame length, printable encoding, checksum, modern marker, cross-view metadata, tile palette and top/left boundary flags, ring and strip palette, and list-bar identity. A sparse 1 GiB file is created by truncate, not by writing 1 GiB; the folder total must reflect allocated blocks. Names containing reserved glyphs and UTF-8 bytes are sanitised, and symlinks are excluded.

This is a host-side regression only, not a physical FPGA validation. Run via tests/run-live.sh. No RTL, Main or RBF binary is changed.
