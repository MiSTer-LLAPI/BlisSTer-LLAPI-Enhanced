#!/bin/sh
set -eu
cd "$(dirname "$0")/../../.."
template=${1:?Usage: Utilities/LLAPI-Tool/tests/run.sh /path/to/pinned/Template_MiSTer [artifact-directory]}
artifacts=${2:-artifacts/simulation}
mkdir -p "$artifacts"
artifacts=$(cd "$artifacts" && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

python3 -m unittest discover -s Utilities/LLAPI-Tool/tests -p 'test_*.py'
python3 -m unittest discover -s Utilities/LLAPI-Tool/firmware/tests -p 'test_*.py'
python3 Utilities/LLAPI-Tool/tools/generate_controller_maps.py --check

for fixture in diagnostics_tb autofire_tb axis_tb profiles_tb profile_follow_tb controller_maps_tb diagram_tb usb_input_tb usb_rumble_tb auto_rumble_tb rumble_tb legacy_rumble_tb rumble_wire_tb core_link_tb firmware_gate_tb video_tb; do
    iverilog -g2012 -s "$fixture" -o "$build/$fixture" rtl/llapi_enhanced.sv rtl/llapi_enhanced_v13.sv \
        Utilities/LLAPI-Tool/rtl/*.sv "Utilities/LLAPI-Tool/tests/$fixture.sv" 2>"$artifacts/$fixture.compile.log"
    if [ "$fixture" = video_tb ]; then
        vvp -N "$build/$fixture" "+CAPTURE=$artifacts/dashboard.ppm"
    else
        vvp -N "$build/$fixture"
    fi
done

# Only this simulation uses the HPS stub; Quartus uses the official system.
for fixture in emu_smoke_tb emu_auto_rumble_tb; do
    iverilog -g2012 -DLLAPI_TEST_SIMULATION -I "$template" -I Utilities/LLAPI-Tool/tests/fixtures -s "$fixture" \
        -o "$build/$fixture" rtl/llapi_enhanced.sv rtl/llapi_enhanced_v13.sv Utilities/LLAPI-Tool/rtl/*.sv \
        Utilities/LLAPI-Tool/LLAPITest.sv Utilities/LLAPI-Tool/tests/hps_io_stub.sv "Utilities/LLAPI-Tool/tests/$fixture.sv" \
        2>"$artifacts/$fixture.compile.log"
    vvp -N "$build/$fixture"
done
python3 Utilities/LLAPI-Tool/capture_png.py "$artifacts/dashboard.ppm" "$artifacts/dashboard.png"
printf 'PASS: standalone diagnostic suite and simulated dashboard capture\n'
