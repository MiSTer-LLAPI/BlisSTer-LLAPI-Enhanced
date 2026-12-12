#!/bin/sh
# Compare the two diagnostic blocks against the immutable 1.3-dev baseline.
# Run in a checkout with the baseline commit object available.
set -eu
cd "$(dirname "$0")/.."
baseline=e9f7be9ad0805f5162d62638eb5c2cc786ad4c69
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git show "$baseline:Utilities/LLAPI-Tool/rtl/llapi_lab_performance.sv" | sed 's/module llapi_lab_performance /module llapi_lab_performance_ref /' > "$tmp/performance_ref.sv"
git show "$baseline:Utilities/LLAPI-Tool/rtl/llapi_lab_stick.sv" | sed 's/module llapi_lab_stick /module llapi_lab_stick_ref /' > "$tmp/stick_ref.sv"
iverilog -g2012 -s refine_equiv_tb -o "$tmp/equiv" tests/refine_equiv_tb.sv "$tmp/performance_ref.sv" "$tmp/stick_ref.sv" rtl/llapi_lab_performance.sv rtl/llapi_lab_stick.sv
vvp -N "$tmp/equiv"
