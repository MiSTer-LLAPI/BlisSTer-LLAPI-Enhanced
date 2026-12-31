#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Build a synthetic modern SPM2 report for stock-Main manual loading.
set -eu
[ "$#" -eq 1 ] || { echo "Usage: $0 /path/to/new-report.spm" >&2; exit 2; }
out=$1
case "$out" in /*) ;; *) out="$(pwd)/$out";; esac
[ ! -e "$out" ] && [ ! -L "$out" ] || { echo "Refusing to overwrite: $out" >&2; exit 2; }
cd "$(dirname "$0")/.."
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/root/GAMES"
n=1
for d in AMIGA ARCADE CONSOLES DOS MSX SPECTRUM; do
 mkdir "$t/root/GAMES/$d"
 dd if=/dev/zero of="$t/root/GAMES/$d/demo.dat" bs=1024 count=$((n*256)) 2>/dev/null
 n=$((n+1))
done
dd if=/dev/zero of="$t/root/GAMES/other.dat" bs=1024 count=768 2>/dev/null
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/visual_fixture.cpp -o "$t/fixture"
"$t/fixture" "$t/root" "$t/report.spm"
python3 - "$t/report.spm" <<'PY'
from pathlib import Path
import sys
p=Path(sys.argv[1]).read_bytes()
assert len(p)==2887 and p[:5]==b'SPM2\x01'
assert sum(p[4:-2])%65536==int.from_bytes(p[-2:],'little')
for i in range(3):
    page=p[5+i*960:5+(i+1)*960]
    assert page[:40]==b'!'+b' '*39
    assert b'GAMES' in page[80:120]
    assert all(32<=c<=126 for c in page)
    for name in (b'AMIGA',b'ARCADE',b'CONSOLES',b'DOS',b'MSX',b'SPECTRUM'):
        assert name in page[600:840]
print('PASS synthetic SPM2: 2887 bytes, three modern views, labels and checksum')
PY
# Noclobber protects a previous fixture even if another process created it.
(set -C; cat "$t/report.spm" > "$out")
echo "Created $out"
