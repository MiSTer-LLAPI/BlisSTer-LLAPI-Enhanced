#!/bin/sh
# Cycle equivalence against immutable development baseline and renderer snapshot
# equivalence against the refined candidate. Requires both Git objects locally.
set -eu
cd "$(dirname "$0")/../../.."
lab=Utilities/LLAPI-Tool
base=e9f7be9ad0805f5162d62638eb5c2cc786ad4c69
video_base=73b6020afcd3cd0964c2acf5b21e592e46a72019
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git show "$base:$lab/rtl/llapi_lab_performance.sv" | sed 's/module llapi_lab_performance /module llapi_lab_performance_ref /' > "$tmp/performance_ref.sv"
git show "$base:$lab/rtl/llapi_lab_stick.sv" | sed 's/module llapi_lab_stick /module llapi_lab_stick_ref /' > "$tmp/stick_ref.sv"
sed 's/CLK_HZ(1000)/CLK_HZ(9000)/g; s/raw_x=i\[7:0\];raw_y=i\[15:8\];update=i%7==0;step();/raw_x=i[7:0];raw_y=i[15:8];update=i%7==0;repeat(9)step();/' "$lab/tests/refine_equiv_tb.sv" > "$tmp/fit_equiv_tb.sv"
iverilog -g2012 -s refine_equiv_tb -o "$tmp/fit-equiv" "$tmp/fit_equiv_tb.sv" "$tmp/performance_ref.sv" "$tmp/stick_ref.sv" "$lab/rtl/llapi_lab_performance.sv" "$lab/rtl/llapi_lab_stick.sv"
vvp -N "$tmp/fit-equiv"
git show "$video_base:$lab/rtl/llapi_test_video.sv" | sed 's/module llapi_test_video (/module llapi_test_video_ref (/' > "$tmp/video_ref.sv"
iverilog -g2012 -DLLAPI_TEST_SIMULATION -s video_fit_equiv_tb -o "$tmp/video-fit-equiv" "$lab"/rtl/*.sv "$tmp/video_ref.sv" "$lab/tests/video_fit_equiv_tb.sv"
vvp -N "$tmp/video-fit-equiv"
