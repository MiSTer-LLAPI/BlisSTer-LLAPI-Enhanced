#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu
cd "$(dirname "$0")/.."
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

# The frozen 1.2 source must still reproduce the fault the candidate corrects.
for frame_case in 0 1 2 3; do
    iverilog -g2012 -DV13_BASELINE -s blocked_bus_v13_tb \
        -Pblocked_bus_v13_tb.CASE="$frame_case" -Pblocked_bus_v13_tb.BASELINE=1 \
        -o "$build/baseline" rtl/llapi_enhanced.sv tests/blocked_bus_v13_tb.sv
    vvp -N "$build/baseline"
done

for immediate in 0 1; do
    for frame_case in 0 1 2 3 4 5; do
        for short_stall in 0 1; do
            iverilog -g2012 -s blocked_bus_v13_tb \
                -Pblocked_bus_v13_tb.CASE="$frame_case" \
                -Pblocked_bus_v13_tb.IMMEDIATE="$immediate" \
                -Pblocked_bus_v13_tb.SHORT_STALL="$short_stall" \
                -o "$build/blocked" rtl/llapi_enhanced_v13.sv tests/blocked_bus_v13_tb.sv
            vvp -N "$build/blocked"
        done
    done
done

# LATCH becoming occupied at acceptance must use the same common guard.
for short_stall in 0 1; do
    iverilog -g2012 -s blocked_bus_v13_tb \
        -Pblocked_bus_v13_tb.CASE=4 -Pblocked_bus_v13_tb.LATCH_STALL=1 \
        -Pblocked_bus_v13_tb.SHORT_STALL="$short_stall" \
        -o "$build/latch" rtl/llapi_enhanced_v13.sv tests/blocked_bus_v13_tb.sv
    vvp -N "$build/latch"
done

# Run the complete, unchanged 1.2 regression against the new implementation.
# Only a temporary module-name adapter changes; the released source/tests stay
# byte-for-byte unchanged. No qualification result is inferred from this alias.
mkdir -p "$build/compat/rtl"
ln -s "$PWD/reference" "$build/compat/reference"
cp -R tests "$build/compat/tests"
python3 - "$build/compat/rtl/llapi_enhanced.sv" <<'PY'
from pathlib import Path
import sys
source = Path('rtl/llapi_enhanced_v13.sv').read_text()
assert source.count('module LLAPI_Enhanced_v13 #(') == 1
Path(sys.argv[1]).write_text(source.replace('module LLAPI_Enhanced_v13 #(', 'module LLAPI_Enhanced #(', 1))
PY
bash "$build/compat/tests/run.sh"
echo "PASS Enhanced 1.3 focused bus-guard cases and unchanged 1.2 compatibility regression"
