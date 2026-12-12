#!/bin/sh
set -eu
cd "$(dirname "$0")/../../.."
repository=$(pwd)
template=${1:?Usage: Utilities/LLAPI-Tool/tests/run.sh /path/to/pinned/Template_MiSTer [artifact-directory]}
artifacts=${2:-artifacts/simulation}
mkdir -p "$artifacts"
artifacts=$(cd "$artifacts" && pwd)
build=$(mktemp -d)
trap 'rm -rf "$build"' EXIT

python3 -m unittest discover -s Utilities/LLAPI-Tool/tests -p 'test_*.py'
python3 -m unittest discover -s Utilities/LLAPI-Tool/firmware/tests -p 'test_*.py'
python3 Utilities/LLAPI-Tool/tools/generate_controller_maps.py --check
python3 Utilities/LLAPI-Tool/tools/generate_controller_art.py --check

for fixture in diagnostics_tb autofire_tb axis_tb performance_tb smart_map_tb stick_health_tb stick_scan_tb stick_pipeline_tb repeat_tb profiles_tb profile_follow_tb controller_maps_tb art_select_tb art_render_tb art_palette_tb art_axes_tb snac_classic_tb snac_psx_tb snac_n64_tb snac_art_tb diagram_tb usb_input_tb usb_rumble_tb auto_rumble_tb rumble_tb legacy_rumble_tb rumble_wire_tb core_link_tb firmware_gate_tb video_tb; do
    iverilog -g2012 -DLLAPI_TEST_SIMULATION -s "$fixture" -o "$build/$fixture" rtl/llapi_enhanced.sv rtl/llapi_enhanced_v13.sv \
        Utilities/LLAPI-Tool/rtl/*.sv "Utilities/LLAPI-Tool/tests/$fixture.sv" 2>"$artifacts/$fixture.compile.log"
    if [ "$fixture" = video_tb ]; then
        vvp -N "$build/$fixture" +LAB13_MODES
        vvp -N "$build/$fixture" "+CAPTURE=$artifacts/dashboard.ppm"
        vvp -N "$build/$fixture" +ADAPTER_PORTS
        vvp -N "$build/$fixture" +INPUT_BANNER
        vvp -N "$build/$fixture" +CONTROLLER_PRESENCE
        vvp -N "$build/$fixture" +AUTO_MAPS "+CAPTURE=$artifacts/snes-auto.ppm"
    elif [ "$fixture" = stick_pipeline_tb ]; then
        vvp -N "$build/$fixture"
        iverilog -g2012 -s stick_pipeline_tb -Pstick_pipeline_tb.INTERVAL=50000 \
            -o "$build/stick_pipeline_real" Utilities/LLAPI-Tool/rtl/llapi_lab_stick.sv \
            Utilities/LLAPI-Tool/tests/stick_pipeline_tb.sv
        vvp -N "$build/stick_pipeline_real"
    else
        vvp -N "$build/$fixture"
    fi
done

# Exercise the exact default ROM paths used by Quartus, from a self-contained
# staged project without the repository-only simulation path macro. This catches
# an atlas that works in the checkout but disappears from the source archive.
python3 Utilities/LLAPI-Tool/build.py --template "$template" --output "$build/staged" \
    --allow-dirty > "$artifacts/art-staging.log"
(
    cd "$build/staged"
    python3 tools/generate_controller_art.py --check --no-gallery
    iverilog -g2012 -s art_render_tb -o "$build/art_render_staged" rtl/*.sv \
        "$repository/Utilities/LLAPI-Tool/tests/art_render_tb.sv" \
        2>"$artifacts/art_render_staged.compile.log"
    vvp -N "$build/art_render_staged"
)

# Only this simulation uses the HPS stub; Quartus uses the official system.
for fixture in emu_smoke_tb emu_auto_rumble_tb emu_snac_ownership_tb; do
    iverilog -g2012 -DLLAPI_TEST_SIMULATION -I "$template" -I Utilities/LLAPI-Tool/tests/fixtures -s "$fixture" \
        -o "$build/$fixture" rtl/llapi_enhanced.sv rtl/llapi_enhanced_v13.sv Utilities/LLAPI-Tool/rtl/*.sv \
        Utilities/LLAPI-Tool/LLAPITest.sv Utilities/LLAPI-Tool/tests/hps_io_stub.sv "Utilities/LLAPI-Tool/tests/$fixture.sv" \
        2>"$artifacts/$fixture.compile.log"
    vvp -N "$build/$fixture"
done
python3 Utilities/LLAPI-Tool/capture_png.py "$artifacts/dashboard.ppm" "$artifacts/dashboard.png"
python3 Utilities/LLAPI-Tool/capture_png.py "$artifacts/snes-auto.ppm" "$artifacts/snes-auto.png"
printf 'PASS: standalone diagnostic suite and simulated dashboard capture\n'
