#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
export LC_ALL=C
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
printf '500000\tGAMES\n200000\tARCADE\n100000\tCORES\n50000\tSAVES\n10000\tSCREENSHOTS\n1000\tSCRIPTS\n' > "$t/dirs"
for mode in blocks radial list; do
 awk -v total=2000000 -v used=1000000 -v free=900000 -v label=DEMO -v errors=0 -v mode="$mode" -f tools/spaces-layout.awk "$t/dirs" > "$t/$mode.cells"
 python3 - "$t/$mode.cells" "$t/$mode.spm" <<'PY'
import sys
from pathlib import Path
c=Path(sys.argv[1]).read_bytes(); assert len(c)==960 and all(32<=x<=126 for x in c)
assert b'GAMES' in c and b'RESERVED' in c
Path(sys.argv[2]).write_bytes(b'SPM1'+c+(sum(c)%65536).to_bytes(2,'little'))
print('PASS',Path(sys.argv[2]).name)
PY
done
cp "$t/blocks.spm" tests/sample.spm
iverilog -g2012 -s report_tb -o "$t/report.vvp" rtl/space_report.sv tests/report_tb.sv
vvp "$t/report.vvp"
