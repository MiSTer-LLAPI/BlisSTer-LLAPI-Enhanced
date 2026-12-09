// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
// One shared, synchronous block-ROM atlas for both dashboard ports. Identity
// selects the body independently of the verified button/axis mapping. Metadata
// is prepared once per frame, outside the pixel path and after label decoding.
`ifdef LLAPI_TEST_SIMULATION
`include "Utilities/LLAPI-Tool/rtl/llapi_controller_art_catalog.svh"
`else
`include "rtl/llapi_controller_art_catalog.svh"
`endif
module llapi_controller_art #(
    parameter integer ART_COUNT = `LLAPI_CONTROLLER_ART_COUNT,
`ifdef LLAPI_TEST_SIMULATION
    parameter PIXEL_FILE = "Utilities/LLAPI-Tool/rtl/controller_art_pixels.mem",
    parameter METADATA_FILE = "Utilities/LLAPI-Tool/rtl/controller_art_metadata.hex"
`else
    parameter PIXEL_FILE = "rtl/controller_art_pixels.mem",
    parameter METADATA_FILE = "rtl/controller_art_metadata.hex"
`endif
) (
    input wire clk, reset, start,
    input wire [1:0][6:0] art_id,
    input wire [1:0] valid, mapping_known,
    input wire [1:0][31:0] controls, present,
    input wire [1:0][63:0] axes,
    input wire [1:0][7:0] axes_present,
    // Request on the text-capture half of the 50 MHz/25 MHz pixel cycle.
    // The corresponding pixel is available on the following clock edge.
    input wire request, enable, port_select,
    input wire [7:0] pixel_x,
    input wire [5:0] pixel_y,
    output reg opaque,
    output reg [23:0] color,
    output wire busy
);
    localparam integer PIXELS_PER_ART = 160*64;
    localparam integer PIXEL_ADDRESS_BITS = $clog2(ART_COUNT*PIXELS_PER_ART);
    localparam integer META_ADDRESS_BITS = $clog2(ART_COUNT*32);
    // Synthesis consumes an equivalent MIF without elaborating every texel
    // into an HDL initial assignment. Simulators retain the exact MEM path.
    // Use Cyclone V's native 2048 x 5 M10K layout. Deeper, one-bit slices
    // waste a fifth of each block and displace the system's inferred RAMs.
    (* romstyle = "M10K", max_depth = 2048,
       ram_init_file = "rtl/controller_art_pixels.mif" *)
    reg [4:0] pixels [0:ART_COUNT*PIXELS_PER_ART-1];
    (* romstyle = "M10K" *) reg [15:0] metadata [0:ART_COUNT*32-1];
    initial begin
        // synthesis translate_off
        $readmemb(PIXEL_FILE, pixels);
        // synthesis translate_on
        $readmemh(METADATA_FILE, metadata);
    end

    reg [1:0][399:0] frame_metadata = 0;
    // Schema 2 uses 72 formerly reserved metadata bits for resting colors.
    // Bit 472 is an explicit enable flag; old zero padding retains palette[7].
    // Keep this separate so the original 400-bit control/axis cache is intact.
    reg [1:0][71:0] frame_idle_palette = {2{{24{3'd7}}}};
    reg [1:0][6:0] frame_art = 0;
    reg [1:0][23:0] frame_pressed = 0;
    reg [1:0][23:0] frame_analog_active = 0;
    reg [1:0][1:0] marker_enabled = 0;
    reg [1:0][1:0][7:0] marker_x = 0;
    reg [1:0][1:0][6:0] marker_y = 0;
    reg [1:0] metadata_ready = 0;
    reg [3:0] state = 0;
    reg loading_port = 0;
    reg [4:0] word_index = 0, slot_index = 0;
    reg marker_index = 0;
    reg [META_ADDRESS_BITS-1:0] metadata_address = 0;
    reg [15:0] metadata_word = 0;
    assign busy = state != 0;
    always @(posedge clk) metadata_word <= metadata[metadata_address];

    // Select packed arrays before variable indexing for Icarus and Quartus.
    wire [399:0] loading_metadata = loading_port ? frame_metadata[1] : frame_metadata[0];
    wire [31:0] loading_controls = loading_port ? controls[1] : controls[0];
    wire [31:0] loading_present = loading_port ? present[1] : present[0];
    wire [63:0] loading_axes = loading_port ? axes[1] : axes[0];
    wire [7:0] loading_axes_present = loading_port ? axes_present[1] : axes_present[0];
    wire [5:0] canonical_control = loading_metadata[192+slot_index*6 +: 6];
    wire [6:0] loading_art = loading_port ? frame_art[1] : frame_art[0];
    // The verified maps bind LT/RT to physical L/R on these four families.
    // USB's generic logical pad instead binds them to L2/R2. In particular,
    // Wii Classic's ZL/ZR must not light up when its analog L/R are squeezed.
    wire analog_trigger_art = loading_art == 1 || loading_art == 9 || loading_art == 11 ||
        loading_art == 13 || loading_art == 29 || loading_art == 30;
    wire [5:0] left_trigger_control = loading_art == 1 || loading_art == 11 ? 6'd14 : 6'd8;
    wire [5:0] right_trigger_control = loading_art == 1 || loading_art == 11 ? 6'd15 : 6'd9;
    wire analog_trigger_active = analog_trigger_art &&
        ((canonical_control == left_trigger_control && loading_axes_present[2] && loading_axes[23:16] != 0) ||
         (canonical_control == right_trigger_control && loading_axes_present[5] && loading_axes[47:40] != 0));
    wire [31:0] marker = marker_index ? loading_metadata[399:368] : loading_metadata[367:336];
    wire [3:0] marker_x_axis = marker[21:18], marker_y_axis = marker[25:22];
    wire marker_has_x = marker_x_axis < 8 && loading_axes_present[marker_x_axis[2:0]];
    wire marker_has_y = marker_y_axis < 8 && loading_axes_present[marker_y_axis[2:0]];
    wire [7:0] marker_x_value = marker_has_x ? loading_axes[marker_x_axis[2:0]*8 +: 8] : 8'd128;
    wire [7:0] marker_y_value = marker_has_y ? loading_axes[marker_y_axis[2:0]*8 +: 8] : 8'd128;

    function automatic signed [8:0] displacement(input [7:0] value, input [3:0] radius);
        reg signed [8:0] centered;
        reg signed [13:0] scaled;
        begin
            centered = $signed({1'b0,value}) - 9'sd128;
            scaled = centered * $signed({1'b0,radius});
            displacement = scaled >>> 7;
        end
    endfunction

    always @(posedge clk) begin
        if (reset) begin
            state <= 0; frame_metadata <= 0; frame_art <= 0;
            frame_idle_palette <= {2{{24{3'd7}}}};
            frame_pressed <= 0; frame_analog_active <= 0; marker_enabled <= 0;
            marker_x <= 0; marker_y <= 0; metadata_ready <= 0;
            loading_port <= 0; word_index <= 0; slot_index <= 0;
            marker_index <= 0; metadata_address <= 0;
        end else if (start) begin
            // The caller captures its frame on this edge. Wait one cycle
            // before selecting its new identity; no previous ID leaks through.
            state <= 1; metadata_ready <= 0;
            frame_pressed <= 0; frame_analog_active <= 0; marker_enabled <= 0;
        end else case (state)
            1: begin
                frame_art[0] <= art_id[0] < ART_COUNT ? art_id[0] : 7'd0;
                frame_art[1] <= art_id[1] < ART_COUNT ? art_id[1] : 7'd0;
                loading_port <= 0; word_index <= 0; state <= 2;
            end
            2: begin
                metadata_address <= {loading_art,5'b0} + word_index;
                state <= 3;
            end
            3: state <= 4;
            4: begin
                if (word_index < 25) begin
                    if (loading_port) frame_metadata[1][word_index*16 +: 16] <= metadata_word;
                    else frame_metadata[0][word_index*16 +: 16] <= metadata_word;
                end else if (word_index < 29) begin
                    if (loading_port) frame_idle_palette[1][(word_index-25)*16 +: 16] <= metadata_word;
                    else frame_idle_palette[0][(word_index-25)*16 +: 16] <= metadata_word;
                end else begin
                    if (loading_port) begin
                        if (metadata_word[8]) frame_idle_palette[1][71:64] <= metadata_word[7:0];
                        else frame_idle_palette[1] <= {24{3'd7}};
                    end else begin
                        if (metadata_word[8]) frame_idle_palette[0][71:64] <= metadata_word[7:0];
                        else frame_idle_palette[0] <= {24{3'd7}};
                    end
                end
                if (word_index == 29) begin
                    if (!loading_port) begin loading_port <= 1; word_index <= 0; state <= 2; end
                    else begin loading_port <= 0; slot_index <= 0; state <= 5; end
                end else begin word_index <= word_index + 1'b1; state <= 2; end
            end
            5: begin
                if (loading_port)
                    frame_pressed[1][slot_index] <= valid[1] && mapping_known[1] &&
                        canonical_control < 32 && loading_present[canonical_control[4:0]] &&
                        loading_controls[canonical_control[4:0]];
                else
                    frame_pressed[0][slot_index] <= valid[0] && mapping_known[0] &&
                        canonical_control < 32 && loading_present[canonical_control[4:0]] &&
                        loading_controls[canonical_control[4:0]];
                if (loading_port)
                    frame_analog_active[1][slot_index] <= valid[1] && mapping_known[1] && analog_trigger_active;
                else
                    frame_analog_active[0][slot_index] <= valid[0] && mapping_known[0] && analog_trigger_active;
                if (slot_index == 23) begin marker_index <= 0; state <= 6; end
                else slot_index <= slot_index + 1'b1;
            end
            6: begin
                if (loading_port) begin
                    marker_enabled[1][marker_index] <= valid[1] && mapping_known[1] &&
                        marker[17:14] != 0 && (marker_has_x || marker_has_y);
                    marker_x[1][marker_index] <= $signed({1'b0,marker[7:0]}) + displacement(marker_x_value,marker[17:14]);
                    marker_y[1][marker_index] <= $signed({1'b0,marker[13:8]}) + displacement(marker_y_value,marker[17:14]);
                end else begin
                    marker_enabled[0][marker_index] <= valid[0] && mapping_known[0] &&
                        marker[17:14] != 0 && (marker_has_x || marker_has_y);
                    marker_x[0][marker_index] <= $signed({1'b0,marker[7:0]}) + displacement(marker_x_value,marker[17:14]);
                    marker_y[0][marker_index] <= $signed({1'b0,marker[13:8]}) + displacement(marker_y_value,marker[17:14]);
                end
                if (!marker_index) marker_index <= 1;
                else if (!loading_port) begin loading_port <= 1; slot_index <= 0; state <= 5; end
                else begin metadata_ready <= 3; state <= 0; end
            end
            default: state <= 0;
        endcase
    end

    wire [6:0] selected_art = port_select ? frame_art[1] : frame_art[0];
    // 10240 = 8192+2048; 160 = 128+32. Constant shifts avoid DSPs.
    wire [PIXEL_ADDRESS_BITS-1:0] pixel_address =
        ({{(PIXEL_ADDRESS_BITS-7){1'b0}},selected_art} << 13) +
        ({{(PIXEL_ADDRESS_BITS-7){1'b0}},selected_art} << 11) +
        ({{(PIXEL_ADDRESS_BITS-6){1'b0}},pixel_y} << 7) +
        ({{(PIXEL_ADDRESS_BITS-6){1'b0}},pixel_y} << 5) + pixel_x;
    reg [4:0] texel = 0;
    reg pixel_enabled = 0, pixel_port = 0;
    reg [7:0] sampled_x = 0;
    reg [5:0] sampled_y = 0;
    always @(posedge clk) begin
        if (request) begin
            pixel_enabled <= enable && !reset && selected_art != 0 &&
                metadata_ready[port_select] && pixel_x < 160;
            pixel_port <= port_select; sampled_x <= pixel_x; sampled_y <= pixel_y;
            if (enable && pixel_x < 160) texel <= pixels[pixel_address];
        end
    end

    wire [191:0] palette = pixel_port ? frame_metadata[1][191:0] : frame_metadata[0][191:0];
    wire [71:0] idle_palette = pixel_port ? frame_idle_palette[1] : frame_idle_palette[0];
    wire [4:0] zone_index = texel - 5'd8;
    // Reuse the existing RGB palette mux; only its three-bit index changes.
    wire [2:0] base_palette_index = texel < 8 ? texel[2:0] : idle_palette[zone_index*3 +: 3];
    wire [23:0] pressed_slots = pixel_port ? frame_pressed[1] : frame_pressed[0];
    wire [23:0] analog_slots = pixel_port ? frame_analog_active[1] : frame_analog_active[0];
    wire [1:0] visible_markers = pixel_port ? marker_enabled[1] : marker_enabled[0];
    wire [15:0] marker_x_pair = pixel_port ? marker_x[1] : marker_x[0];
    wire [13:0] marker_y_pair = pixel_port ? marker_y[1] : marker_y[0];
    reg [7:0] mx;
    reg [6:0] my;
    integer axis;
    always @* begin
        opaque = pixel_enabled && texel != 0;
        color = palette[base_palette_index*24 +: 24];
        if (texel >= 8) begin
            if (pressed_slots[zone_index]) color = 24'h59D8DB;
            else if (analog_slots[zone_index]) color = 24'hFFC07D;
        end
        mx = 0; my = 0;
        // Moving stick/dial markers are overlaid on their own physical bodies.
        // All arithmetic for centers/displacement was done during blanking.
        for (axis=0;axis<2;axis=axis+1) begin
            mx = marker_x_pair[axis*8 +: 8];
            my = marker_y_pair[axis*7 +: 7];
            if (pixel_enabled && visible_markers[axis] &&
                {1'b0,sampled_x}+1 >= {1'b0,mx} && {1'b0,sampled_x} <= {1'b0,mx}+1 &&
                {1'b0,sampled_y}+1 >= my && {1'b0,sampled_y} <= my+1) begin
                opaque = 1;
                color = axis == 0 ? 24'h59D8DB : 24'hF17FA6;
            end
        end
    end
endmodule
