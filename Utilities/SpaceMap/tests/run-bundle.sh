#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/root/Games/SNES" "$t/root/Arcade" "$t/root/Saves"
printf demo > "$t/root/Games/SNES/test"
sh tools/space-bundle.sh "$t/root" "$t/SpaceMap.spm"
python3 - "$t/SpaceMap.spm" <<'PY'
import sys
from pathlib import Path
p=Path(sys.argv[1]).read_bytes()
assert p[:4]==b'SPM2' and p[4]==4 and len(p)==7+2880*p[4]
assert sum(p[4:-2])%65536==int.from_bytes(p[-2:],'little')
assert all(32<=x<=126 for x in p[5:-2])
print('PASS bundle format / root plus three folders')
PY
iverilog -g2012 -s bundle_tb -o "$t/bundle.vvp" rtl/space_report.sv tests/bundle_tb.sv
vvp "$t/bundle.vvp"
iverilog -g2012 -s protocol_atomic_tb -o "$t/protocol.vvp" rtl/space_report.sv tests/protocol_atomic_tb.sv
vvp "$t/protocol.vvp"
