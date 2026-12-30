#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
dest=${1:-$(mktemp -d)}
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/root/GAMES"
set -- AMIGA ARCADE CONSOLES DOS MSX SPECTRUM
n=1
for d in "$@"; do
 mkdir -p "$t/root/GAMES/$d"
 dd if=/dev/zero of="$t/root/GAMES/$d/demo.dat" bs=1024 count=$((n*256)) 2>/dev/null
 n=$((n+1))
done
dd if=/dev/zero of="$t/root/GAMES/other.dat" bs=1024 count=768 2>/dev/null
${CXX:-c++} -std=c++14 -Wall -Wextra -Werror -Ihost host/spacemap_session.cpp tests/visual_fixture.cpp -o "$t/fixture"
"$t/fixture" "$t/root" "$t/report.spm"
xxd -p -c1 "$t/report.spm" > "$t/report.hex"
iverilog -g2012 -s visual_tb -o "$t/visual.vvp" rtl/spacemap_visual.sv rtl/llapi_test_font.sv tests/visual_tb.sv
vvp "$t/visual.vvp" +HEX="$t/report.hex" +DEST="$dest"
echo "Simulated renderer frames: $dest"
