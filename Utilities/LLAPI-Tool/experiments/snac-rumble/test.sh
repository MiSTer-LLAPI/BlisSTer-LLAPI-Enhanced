#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
iverilog -g2012 -s psx_rumble_probe_tb -o "$tmp/probe" psx_rumble_probe.sv psx_rumble_probe_tb.sv
vvp -N "$tmp/probe"
