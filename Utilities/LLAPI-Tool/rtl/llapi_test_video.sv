// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// Single-screen, two-slot LLAPI / MiSTer USB diagnostic dashboard.
// All inputs, frame snapshots, text and pixels share the 50 MHz clock.
// 800 x 525 total / 640 x 480 active at 25 MHz = 59.5238 Hz.
module llapi_test_video (
    input wire clk,
    input wire reset,
    input wire [1:0] enabled,
    input wire [1:0] source_usb,
    input wire [1:0] usb_osd_paused,
    input wire [1:0] usb_motors,
    input wire [1:0][1:0] firmware_map,
    input wire [1:0] id_legacy,
    input wire [1:0][191:0] cable_name,
    input wire [1:0][767:0] button_labels,
    input wire [1:0][287:0] axis_labels,
    input wire [1:0] mapping_known,
    input wire [1:0] valid,
    input wire [1:0] report_seen,
    input wire [1:0] interval_valid,
    input wire [1:0] fault_seen,
    input wire [1:0] modes_valid,
    input wire [1:0][7:0] controller_type,
    input wire [1:0][191:0] controller_name,
    input wire [1:0][127:0] profile_name,
    input wire [1:0][127:0] guide_name,
    input wire [1:0] manual_selected,
    input wire [1:0][3:0] layout_kind,
    input wire [1:0][5:0] effective_profile,
    input wire [1:0] legacy_mode,
    input wire [1:0] immediate_mode,
    input wire [1:0] extended_ack_mode,
    input wire [1:0] switch_pending,
    input wire [1:0] sync_mode,
    input wire osd_suspends,
    input wire [1:0][31:0] buttons,
    input wire [1:0][71:0] analog,
    input wire [1:0][71:0] adjusted_analog,
    input wire [1:0][71:0] minimum_analog,
    input wire [1:0][71:0] maximum_analog,
    input wire [1:0] calibrated_mode,
    input wire [1:0] center_valid,
    input wire [1:0] range_valid,
    input wire [1:0][7:0] deadzone,
    input wire [1:0] invert_x,
    input wire [1:0] invert_y,
    input wire [1:0] swap_sticks,
    input wire [1:0][7:0] modes,
    input wire [1:0][31:0] age_us,
    input wire [1:0][31:0] last_interval_us,
    input wire [1:0][31:0] max_interval_us,
    input wire [1:0][31:0] report_count,
    input wire [1:0][31:0] fault_count,
    input wire [1:0][31:0] timeout_count,
    input wire [1:0][31:0] rejected_count,
    input wire [1:0][31:0] receive_timeout_count,
    input wire [1:0][31:0] type_change_count,
    input wire [1:0][1:0] last_fault_reason,
    input wire [1:0] autofire_enabled,
    input wire [1:0] autofire_raw,
    input wire [1:0] autofire_armed,
    input wire [1:0] autofire_running,
    input wire [1:0] autofire_output,
    input wire [1:0][4:0] autofire_button,
    input wire [1:0][7:0] autofire_hz,
    input wire [1:0][31:0] autofire_count,
    input wire [1:0][31:0] input_press_count,
    input wire [1:0] input_interval_valid,
    input wire [1:0][31:0] input_interval_us,
    input wire [1:0] rumble_busy,
    input wire [1:0] rumble_active,
    input wire [1:0] rumble_stop_pending,
    input wire [1:0][3:0] rumble_result,
    input wire [1:0][7:0] rumble_error,
    input wire [1:0][7:0] rumble_duration,
    input wire [1:0][7:0] rumble_level,
    input wire [1:0][31:0] rumble_count,
    input wire [1:0] auto_rumble_notice_active,
    input wire [1:0][1:0] auto_rumble_notice_kind,
    input wire firmware_hold, firmware_linked, firmware_pending,
    input wire [3:0] firmware_state,
    input wire [1:0] firmware_active_port,
    input wire [7:0] firmware_progress, firmware_flags, firmware_error,
    output wire ce_pixel,
    output reg hsync = 1,
    output reg vsync = 1,
    output reg de = 0,
    output wire vblank,
    output wire frame_start,
    output reg [7:0] red = 0,
    output reg [7:0] green = 0,
    output reg [7:0] blue = 0
);
    localparam [23:0] C_BG       = 24'h101923;
    localparam [23:0] C_PANEL    = 24'h182634;
    localparam [23:0] C_EDGE     = 24'h314757;
    localparam [23:0] C_TEXT     = 24'hDFEAF0;
    localparam [23:0] C_DIM      = 24'h7F98AA;
    localparam [23:0] C_CYAN     = 24'h59D8DB;
    localparam [23:0] C_GREEN    = 24'h83DEAC;
    localparam [23:0] C_ORANGE   = 24'hFFC07D;
    localparam [23:0] C_PINK     = 24'hF17FA6;
    localparam integer METRICS = 13;

    reg pixel_phase = 0;
    reg [9:0] hcount = 0;
    reg [9:0] vcount = 0;
    assign ce_pixel = pixel_phase;
    assign vblank = vcount >= 480;
    assign frame_start = pixel_phase && hcount == 0 && vcount == 0;
    // Reset never interrupts raster timing, including during OSD actions.
    always @(posedge clk) begin
        pixel_phase <= ~pixel_phase;
        if (pixel_phase) begin
            if (hcount == 799) begin
                hcount <= 0;
                if (vcount == 524) vcount <= 0;
                else vcount <= vcount + 1'b1;
            end else hcount <= hcount + 1'b1;
        end
    end

    // Capture one coherent display frame. The transport remains live throughout.
    reg [1:0] s_enabled = 0, s_valid = 0, s_report_seen = 0;
    reg [1:0] s_source_usb = 0, s_usb_osd_paused = 0, s_id_legacy = 0, s_mapping_known = 0;
    reg [1:0][1:0] s_firmware_map = 0;
    reg [1:0] s_usb_motors = 0;
    reg [1:0][191:0] s_cable_name = 0;
    reg [1:0][767:0] s_button_labels = 0;
    reg [1:0][287:0] s_axis_labels = 0;
    reg [1:0] s_interval_valid = 0, s_fault_seen = 0, s_modes_valid = 0;
    reg [1:0][7:0] s_type = 0, s_modes = 0;
    reg [1:0][191:0] s_name = 0;
    reg [1:0][127:0] s_profile = 0;
    reg [1:0][127:0] s_guide = 0;
    reg [1:0] s_manual = 0, s_legacy = 0, s_immediate = 0, s_extended = 0, s_switch = 0;
    reg [1:0][3:0] s_layout = 0;
    reg [1:0][5:0] s_effective_profile = 0;
    reg [1:0] s_sync = 0;
    reg s_osd_suspends = 0;
    reg [1:0][31:0] s_buttons = 0;
    reg [1:0][71:0] s_analog = 0;
    reg [1:0][71:0] s_adjusted = 0, s_minimum = 0, s_maximum = 0;
    reg [1:0] s_calibrated = 0, s_center_valid = 0, s_range_valid = 0;
    reg [1:0][7:0] s_deadzone = 0;
    reg [1:0] s_invert_x = 0, s_invert_y = 0, s_swap_sticks = 0;
    reg [1:0][1:0] s_last_fault = 0;
    reg [1:0] s_auto_enable = 0, s_auto_raw = 0, s_auto_armed = 0;
    reg [1:0] s_auto_running = 0, s_auto_output = 0, s_input_interval_valid = 0;
    reg [1:0][4:0] s_auto_button = 0;
    reg [1:0][7:0] s_auto_hz = 0;
    reg [1:0] s_rumble_busy = 0, s_rumble_active = 0, s_rumble_stop = 0;
    reg [1:0][3:0] s_rumble_result = 0;
    reg [1:0][7:0] s_rumble_error = 0, s_rumble_duration = 0, s_rumble_level = 0;
    reg [1:0] s_auto_rumble_notice_active = 0;
    reg [1:0][1:0] s_auto_rumble_notice_kind = 0;
    reg s_firmware_hold = 0, s_firmware_linked = 0, s_firmware_pending = 0;
    reg [3:0] s_firmware_state = 0;
    reg [1:0] s_firmware_active_port = 0;
    reg [7:0] s_firmware_flags = 0, s_firmware_error = 0;
    reg [11:0] s_firmware_percent = 0;
    reg [31:0] metrics [0:2*METRICS-1];
    reg [39:0] decimal [0:2*METRICS-1];
    reg convert_pending = 0;
    reg convert_busy = 0;
    reg [4:0] convert_index = 0;
    reg [5:0] convert_bit = 0;
    reg [71:0] convert_shift = 0;
    reg [71:0] convert_next;
    integer i, p, d;
    initial begin
        for (i = 0; i < 2*METRICS; i = i+1) begin
            metrics[i] = 0;
            decimal[i] = 0;
        end
    end
    // Serial double-dabble: all full 32-bit counters display ten decimal digits.
    // No divider or decimal conversion is in the pixel combinational path.
    always @* begin
        convert_next = convert_shift;
        for (d = 0; d < 10; d = d+1)
            if (convert_next[32+d*4 +: 4] >= 5)
                convert_next[32+d*4 +: 4] = convert_next[32+d*4 +: 4] + 4'd3;
        convert_next = convert_next << 1;
    end
    always @(posedge clk) begin
        if (reset) begin
            s_enabled <= 0; s_valid <= 0; s_report_seen <= 0;
            s_source_usb <= 0; s_usb_osd_paused <= 0; s_id_legacy <= 0; s_mapping_known <= 0;
            s_firmware_map <= 0; s_usb_motors <= 0; s_cable_name <= 0; s_button_labels <= 0; s_axis_labels <= 0;
            s_interval_valid <= 0; s_fault_seen <= 0; s_modes_valid <= 0;
            s_type <= 0; s_modes <= 0; s_name <= 0; s_profile <= 0;
            s_guide <= 0; s_manual <= 0; s_layout <= 0; s_effective_profile <= 0; s_legacy <= 0;
            s_immediate <= 0; s_extended <= 0; s_switch <= 0;
            s_sync <= 0; s_osd_suspends <= 0;
            s_buttons <= 0; s_analog <= 0; s_last_fault <= 0;
            s_adjusted <= 0; s_minimum <= 0; s_maximum <= 0;
            s_calibrated <= 0; s_center_valid <= 0; s_range_valid <= 0;
            s_deadzone <= 0; s_invert_x <= 0; s_invert_y <= 0; s_swap_sticks <= 0;
            s_auto_enable <= 0; s_auto_raw <= 0; s_auto_armed <= 0;
            s_auto_running <= 0; s_auto_output <= 0; s_input_interval_valid <= 0;
            s_auto_button <= 0; s_auto_hz <= 0;
            s_rumble_busy <= 0; s_rumble_active <= 0; s_rumble_stop <= 0;
            s_rumble_result <= 0; s_rumble_error <= 0;
            s_rumble_duration <= 0; s_rumble_level <= 0;
            s_auto_rumble_notice_active <= 0; s_auto_rumble_notice_kind <= 0;
            s_firmware_hold <= 0; s_firmware_linked <= 0; s_firmware_pending <= 0;
            s_firmware_state <= 0; s_firmware_active_port <= 0;
            s_firmware_flags <= 0; s_firmware_error <= 0; s_firmware_percent <= 0;
            convert_pending <= 0; convert_busy <= 0;
            for (p = 0; p < 2*METRICS; p = p+1) begin
                metrics[p] <= 0;
                decimal[p] <= 0;
            end
        end else begin
            if (!pixel_phase && hcount == 0 && vcount == 0) begin
                s_enabled <= enabled; s_valid <= valid; s_report_seen <= report_seen;
                s_source_usb <= source_usb; s_usb_osd_paused <= usb_osd_paused;
                s_firmware_map <= firmware_map; s_usb_motors <= usb_motors; s_id_legacy <= id_legacy;
                s_mapping_known <= mapping_known; s_cable_name <= cable_name;
                s_button_labels <= button_labels; s_axis_labels <= axis_labels;
                s_interval_valid <= interval_valid; s_fault_seen <= fault_seen;
                s_modes_valid <= modes_valid; s_type <= controller_type;
                s_name <= controller_name; s_profile <= profile_name;
                s_guide <= guide_name; s_manual <= manual_selected;
                s_layout <= layout_kind; s_effective_profile <= effective_profile; s_legacy <= legacy_mode;
                s_immediate <= immediate_mode; s_extended <= extended_ack_mode;
                s_switch <= switch_pending; s_sync <= sync_mode; s_osd_suspends <= osd_suspends;
                s_buttons <= buttons; s_analog <= analog; s_modes <= modes;
                s_adjusted <= adjusted_analog; s_minimum <= minimum_analog; s_maximum <= maximum_analog;
                s_calibrated <= calibrated_mode; s_center_valid <= center_valid;
                s_range_valid <= range_valid; s_deadzone <= deadzone;
                s_invert_x <= invert_x; s_invert_y <= invert_y; s_swap_sticks <= swap_sticks;
                s_last_fault <= last_fault_reason;
                s_auto_enable <= autofire_enabled; s_auto_raw <= autofire_raw;
                s_auto_armed <= autofire_armed; s_auto_running <= autofire_running;
                s_auto_output <= autofire_output; s_auto_button <= autofire_button;
                s_auto_hz <= autofire_hz; s_input_interval_valid <= input_interval_valid;
                s_rumble_busy <= rumble_busy; s_rumble_active <= rumble_active;
                s_rumble_stop <= rumble_stop_pending; s_rumble_result <= rumble_result;
                s_rumble_error <= rumble_error; s_rumble_duration <= rumble_duration;
                s_rumble_level <= rumble_level;
                s_auto_rumble_notice_active <= auto_rumble_notice_active;
                s_auto_rumble_notice_kind <= auto_rumble_notice_kind;
                s_firmware_hold <= firmware_hold; s_firmware_linked <= firmware_linked;
                s_firmware_pending <= firmware_pending; s_firmware_state <= firmware_state;
                s_firmware_active_port <= firmware_active_port;
                s_firmware_flags <= firmware_flags; s_firmware_error <= firmware_error;
                // This bounded 0..100 value is converted only for a new frame,
                // outside the pixel path and independently of report counters.
                s_firmware_percent[11:8] <= firmware_progress / 8'd100;
                s_firmware_percent[7:4] <= (firmware_progress / 8'd10) % 8'd10;
                s_firmware_percent[3:0] <= firmware_progress % 8'd10;
                for (p = 0; p < 2; p = p+1) begin
                    metrics[p*METRICS+0] <= age_us[p];
                    metrics[p*METRICS+1] <= last_interval_us[p];
                    metrics[p*METRICS+2] <= max_interval_us[p];
                    metrics[p*METRICS+3] <= report_count[p];
                    metrics[p*METRICS+4] <= fault_count[p];
                    metrics[p*METRICS+5] <= timeout_count[p];
                    metrics[p*METRICS+6] <= rejected_count[p];
                    metrics[p*METRICS+7] <= receive_timeout_count[p];
                    metrics[p*METRICS+8] <= type_change_count[p];
                    metrics[p*METRICS+9] <= autofire_count[p];
                    metrics[p*METRICS+10] <= input_press_count[p];
                    metrics[p*METRICS+11] <= input_interval_us[p];
                    metrics[p*METRICS+12] <= rumble_count[p];
                end
                convert_pending <= 1;
            end
            if (convert_pending && !convert_busy) begin
                convert_pending <= 0;
                convert_busy <= 1;
                convert_index <= 0;
                convert_bit <= 0;
                convert_shift <= {40'd0, metrics[0]};
            end else if (convert_busy) begin
                if (convert_bit == 31) begin
                    decimal[convert_index] <= convert_next[71:32];
                    convert_bit <= 0;
                    if (convert_index == 2*METRICS-1) begin
                        convert_busy <= 0;
                    end else begin
                        convert_index <= convert_index + 1'b1;
                        convert_shift <= {40'd0, metrics[convert_index+1'b1]};
                    end
                end else begin
                    convert_bit <= convert_bit + 1'b1;
                    convert_shift <= convert_next;
                end
            end
        end
    end

    function automatic [7:0] hex_char(input [3:0] digit);
        hex_char = digit < 10 ? 8'd48 + digit : 8'd65 + digit - 8'd10;
    endfunction
    function automatic [7:0] dec_char(input [39:0] bcd, input integer index);
        dec_char = 8'd48 + {4'd0, bcd[(9-index)*4 +: 4]};
    endfunction
    function automatic [7:0] text_char(input [639:0] value,
                                      input integer length,
                                      input integer column);
        if (column < 0 || column >= length) text_char = " ";
        else text_char = value[(length-1-column)*8 +: 8];
    endfunction
    // Adapted from MisterAddons/Porkchop Reflex Adapt (GPL-3.0-or-later):
    // firmware/menu/oled_button_art.h, commit
    // 269a145aed5a434a00832a18a85245c55160bb8e.
    // The following fixed masks evaluate its ellipse/Pill/Arrow + pixel() outline
    // rules exactly offline. No runtime multipliers are needed in the FPGA.
    function automatic [14:0] reflex_round_row(input integer y);
        case(y)
            0: reflex_round_row=15'h03E0;
            1: reflex_round_row=15'h0FF8;
            2: reflex_round_row=15'h1FFC;
            3: reflex_round_row=15'h3FFE;
            4: reflex_round_row=15'h3FFE;
            5: reflex_round_row=15'h7FFF;
            6: reflex_round_row=15'h7FFF;
            7: reflex_round_row=15'h7FFF;
            8: reflex_round_row=15'h7FFF;
            9: reflex_round_row=15'h7FFF;
            10: reflex_round_row=15'h3FFE;
            11: reflex_round_row=15'h3FFE;
            12: reflex_round_row=15'h1FFC;
            13: reflex_round_row=15'h0FF8;
            14: reflex_round_row=15'h03E0;
            default: reflex_round_row=0;
        endcase
    endfunction
    function automatic reflex_round_pixel(input integer x, y, input pressed);
        reg [14:0] this_row, above, below;
        begin
            this_row=reflex_round_row(y);
            above=reflex_round_row(y-1); below=reflex_round_row(y+1);
            if(x<0 || x>=15 || y<0 || y>=15) reflex_round_pixel=0;
            else if(!this_row[x]) reflex_round_pixel=0;
            else if(pressed || x==0 || x==14) reflex_round_pixel=1;
            else reflex_round_pixel=!this_row[x-1] || !this_row[x+1] || !above[x] || !below[x];
        end
    endfunction
    function automatic [14:0] reflex_pill_row(input integer y);
        case(y)
            0: reflex_pill_row=15'h1FFE;
            1: reflex_pill_row=15'h3FFF;
            2: reflex_pill_row=15'h3FFF;
            3: reflex_pill_row=15'h3FFF;
            4: reflex_pill_row=15'h3FFF;
            5: reflex_pill_row=15'h1FFE;
            default: reflex_pill_row=0;
        endcase
    endfunction
    function automatic reflex_pill_pixel(input integer x, y, input pressed);
        reg [14:0] this_row, above, below;
        begin
            this_row=reflex_pill_row(y);
            above=reflex_pill_row(y-1); below=reflex_pill_row(y+1);
            if(x<0 || x>=14 || y<0 || y>=6) reflex_pill_pixel=0;
            else if(!this_row[x]) reflex_pill_pixel=0;
            else if(pressed || x==0 || x==13) reflex_pill_pixel=1;
            else reflex_pill_pixel=!this_row[x-1] || !this_row[x+1] || !above[x] || !below[x];
        end
    endfunction
    function automatic [14:0] reflex_arrow_row(input integer y);
        case(y)
            0: reflex_arrow_row=15'h0020;
            1: reflex_arrow_row=15'h0070;
            2: reflex_arrow_row=15'h00F8;
            3: reflex_arrow_row=15'h01FC;
            4: reflex_arrow_row=15'h03FE;
            5: reflex_arrow_row=15'h07FF;
            6: reflex_arrow_row=15'h0070;
            7: reflex_arrow_row=15'h0070;
            8: reflex_arrow_row=15'h0070;
            9: reflex_arrow_row=15'h0070;
            10: reflex_arrow_row=15'h0070;
            default: reflex_arrow_row=0;
        endcase
    endfunction
    function automatic reflex_arrow_pixel(input integer x, y, input pressed);
        reg [14:0] this_row, above, below;
        begin
            this_row=reflex_arrow_row(y);
            above=reflex_arrow_row(y-1); below=reflex_arrow_row(y+1);
            if(x<0 || x>=11 || y<0 || y>=11) reflex_arrow_pixel=0;
            else if(!this_row[x]) reflex_arrow_pixel=0;
            else if(pressed || x==0 || x==10) reflex_arrow_pixel=1;
            else reflex_arrow_pixel=!this_row[x-1] || !this_row[x+1] || !above[x] || !below[x];
        end
    endfunction

    function automatic in_box(input integer x, y, x0, y0, x1, y1);
        in_box = x >= x0 && x <= x1 && y >= y0 && y <= y1;
    endfunction
    function automatic in_octagon(input integer x, y, cx, cy, radius);
        integer dx, dy;
        begin
            dx = x > cx ? x-cx : cx-x;
            dy = y > cy ? y-cy : cy-y;
            in_octagon = dx <= radius && dy <= radius && dx+dy <= radius+(radius>>1);
        end
    endfunction


    // Decode the stable frame snapshot once, before the visible controller area.
    // No semantic label comparison sits in the pixel combinational path.
    wire [1:0][31:0] diagram_controls, diagram_present;
    wire [1:0][63:0] diagram_axes;
    wire [1:0][7:0] diagram_axes_present;
    genvar diagram_port;
    generate for (diagram_port=0; diagram_port<2; diagram_port=diagram_port+1) begin: diagram
        llapi_diagram_state state (
            .clk(clk), .reset(reset), .start(frame_start),
            .valid(s_valid[diagram_port]), .source_usb(s_source_usb[diagram_port]),
            .effective_profile(s_effective_profile[diagram_port]), .layout_kind(s_layout[diagram_port]),
            .buttons(s_buttons[diagram_port]), .button_labels(s_button_labels[diagram_port]),
            .axis_labels(s_axis_labels[diagram_port]), .adjusted_analog(s_adjusted[diagram_port]),
            .busy(), .controls(diagram_controls[diagram_port]), .present(diagram_present[diagram_port]),
            .axes(diagram_axes[diagram_port]), .axes_present(diagram_axes_present[diagram_port])
        );
    end endgenerate

    // Select a whole packed port first; this is also supported by Icarus.
    wire [7:0] view_type = hcount >= 320 ? s_type[1] : s_type[0];
    wire [191:0] view_name = hcount >= 320 ? s_name[1] : s_name[0];
    wire [127:0] view_profile = hcount >= 320 ? s_profile[1] : s_profile[0];
    wire [127:0] view_guide = hcount >= 320 ? s_guide[1] : s_guide[0];
    wire [3:0] view_layout = hcount >= 320 ? s_layout[1] : s_layout[0];
    wire [31:0] view_buttons = hcount >= 320 ? s_buttons[1] : s_buttons[0];
    wire [71:0] view_analog = hcount >= 320 ? s_analog[1] : s_analog[0];
    wire [71:0] view_adjusted = hcount >= 320 ? s_adjusted[1] : s_adjusted[0];
    wire [71:0] view_minimum = hcount >= 320 ? s_minimum[1] : s_minimum[0];
    wire [71:0] view_maximum = hcount >= 320 ? s_maximum[1] : s_maximum[0];
    wire [7:0] view_deadzone = hcount >= 320 ? s_deadzone[1] : s_deadzone[0];
    wire [7:0] view_modes = hcount >= 320 ? s_modes[1] : s_modes[0];
    wire [1:0] view_last_fault = hcount >= 320 ? s_last_fault[1] : s_last_fault[0];
    wire [4:0] view_auto_button = hcount >= 320 ? s_auto_button[1] : s_auto_button[0];
    wire [7:0] view_auto_hz = hcount >= 320 ? s_auto_hz[1] : s_auto_hz[0];
    wire [3:0] view_rumble_result = hcount >= 320 ? s_rumble_result[1] : s_rumble_result[0];
    wire [7:0] view_rumble_error = hcount >= 320 ? s_rumble_error[1] : s_rumble_error[0];
    wire [7:0] view_rumble_duration = hcount >= 320 ? s_rumble_duration[1] : s_rumble_duration[0];
    wire [7:0] view_rumble_level = hcount >= 320 ? s_rumble_level[1] : s_rumble_level[0];
    wire [1:0] view_auto_rumble_notice_kind = hcount >= 320 ? s_auto_rumble_notice_kind[1] : s_auto_rumble_notice_kind[0];

    wire [191:0] view_cable_name = hcount >= 320 ? s_cable_name[1] : s_cable_name[0];
    wire [767:0] view_button_labels = hcount >= 320 ? s_button_labels[1] : s_button_labels[0];
    wire [287:0] view_axis_labels = hcount >= 320 ? s_axis_labels[1] : s_axis_labels[0];
    wire [1:0] view_firmware_map = hcount >= 320 ? s_firmware_map[1] : s_firmware_map[0];
    wire view_source_usb = hcount >= 320 ? s_source_usb[1] : s_source_usb[0];
    wire view_mapping_known = hcount >= 320 ? s_mapping_known[1] : s_mapping_known[0];
    wire [5:0] view_effective_profile = hcount >= 320 ? s_effective_profile[1] : s_effective_profile[0];
    wire [31:0] view_controls = hcount >= 320 ? diagram_controls[1] : diagram_controls[0];
    wire [31:0] view_present = hcount >= 320 ? diagram_present[1] : diagram_present[0];
    wire [63:0] view_axes = hcount >= 320 ? diagram_axes[1] : diagram_axes[0];
    wire [7:0] view_axes_present = hcount >= 320 ? diagram_axes_present[1] : diagram_axes_present[0];
    wire [3:0] view_direction = view_controls[3:0];
    wire [3:0] view_face = view_controls[7:4];
    wire [1:0] view_select_start = view_controls[11:10];
    wire [1:0] view_shoulders = view_controls[9:8];
    wire [1:0] view_triggers = view_controls[15:14];
    wire view_six_button = !view_source_usb &&
        (view_effective_profile==5 || view_effective_profile==6 ||
         view_effective_profile==8 || view_effective_profile==9 ||
         view_effective_profile==15 || view_effective_profile==28);
    wire view_c_buttons = !view_source_usb &&
        (view_effective_profile==12 || view_effective_profile==32);

    reg [7:0] character;
    reg [23:0] foreground, background;
    reg [2:0] font_row;
    integer player, column, row, x, y, j, metric, index, bit_index, axis_index;
    integer stick_x, stick_y, footer_column;
    reg [7:0] axis_value, adjusted_value, minimum_value, maximum_value;
    reg [639:0] label;
    integer label_length;
    reg [31:0] hex_value;
    reg shape, pressed;
    // Text is intentionally ASCII-only so every firmware/font environment agrees.
    // A generic diagram accompanies all 32 numbered raw bits, including unknown IDs.
    always @* begin
        player = hcount >= 320 ? 1 : 0;
        x = hcount - (player ? 328 : 8);
        y = vcount;
        column = x >>> 3;
        row = vcount >> 3;
        footer_column = (hcount >> 3)-2;
        font_row = vcount[2:0];
        character = " "; foreground = C_TEXT; background = C_BG;
        label = 0; label_length = 0; metric = -1; index = 0; j = 0;
        bit_index = 0; axis_index = 0; axis_value = 0;
        adjusted_value = 0; minimum_value = 0; maximum_value = 0;
        hex_value = 0; shape = 0; pressed = 0; stick_x = 0; stick_y = 0;

        if (vcount >= 40 && vcount < 424 && x >= 0 && x < 304) begin
            background = C_PANEL;
            if (x == 0 || x == 303 || vcount == 40 || vcount == 423)
                background = C_EDGE;
        end
        if (vcount >= 8 && vcount < 24) begin
            font_row = (vcount-8) >> 1;
            character = text_char("CONTROLLER LAB",14, (hcount>>3)-2);
            foreground = C_CYAN;
            if (hcount >= 304)
                character = text_char("ULTIMATEMISTER  /  CONTROLLER LAB",33, (hcount>>3)-38);
        end else if (row == 4) begin
            character = text_char("SYNC",4,(hcount>>3)-2);
            if ((hcount>>3)>=7) begin
                case(s_sync)
                    0: character=text_char("60 HZ",5,(hcount>>3)-7);
                    1: character=text_char("50 HZ",5,(hcount>>3)-7);
                    2: character=text_char("VIDEO 59.52 HZ",14,(hcount>>3)-7);
                    3: character=text_char("NONE",4,(hcount>>3)-7);
                endcase
            end
            if ((hcount>>3)>=27)
                character=text_char(s_osd_suspends?"OSD: SUSPEND":"OSD: LIVE   ",12,(hcount>>3)-27);
            if ((hcount>>3)>=47)
                character=text_char("LLAPI / MISTER USB",18,(hcount>>3)-47);
            foreground = C_DIM;
        end else if (x >= 0 && x < 304) begin
            case (row)
                6, 7: begin
                    font_row = (vcount-48) >> 1;
                    if (column == 1) character = "P";
                    if (column == 2) character = player ? "2" : "1";
                    if (column >= 5 && column < 29)
                        character = view_name[(28-column)*8 +: 8];
                    foreground = s_valid[player] ? C_CYAN : C_DIM;
                end
                8: begin
                    if (column >= 1 && column < 17)
                        character = view_profile[(16-column)*8 +: 8];
                    if (column >= 20) begin
                        if (s_switch[player] && !s_source_usb[player])
                            character = text_char("SWITCH PENDING",14,column-20);
                        else if (s_firmware_hold) character = text_char("FIRMWARE PAUSE",14,column-20);
                        else if (!s_enabled[player]) character = text_char("DISABLED",8,column-20);
                        else if (s_source_usb[player] && s_usb_osd_paused[player])
                            character = text_char("SUSPEND (OSD)",13,column-20);
                        else if (s_source_usb[player] && s_valid[player])
                            character = text_char("STATE OBSERVED",14,column-20);
                        else if (s_valid[player]) character = text_char("LIVE REPORTS",12,column-20);
                        else if (s_report_seen[player]) character = text_char("NO VALID REPORT",15,column-20);
                        else character = text_char("WAITING",7,column-20);
                        foreground = s_valid[player] ? C_GREEN : C_ORANGE;
                    end
                end
                9: begin
                    if (s_source_usb[player])
                        character = text_char("DEVICE ID NOT EXPOSED BY MAIN",29,column-1);
                    else begin
                        character = text_char("ID: 0X00   MODES: 0X00",22,column-1);
                        if (column == 7) character = hex_char(view_type[7:4]);
                        if (column == 8) character = hex_char(view_type[3:0]);
                        if (column == 21) character = s_modes_valid[player] ? hex_char(view_modes[7:4]) : "-";
                        if (column == 22) character = s_modes_valid[player] ? hex_char(view_modes[3:0]) : "-";
                        if (column >= 24) character = text_char(s_id_legacy[player]?"IDS:OLD":"IDS:CUR",7,column-24);
                    end
                    foreground = C_DIM;
                end
                10: begin
                    character=text_char(s_manual[player]?"GUIDE MANUAL ":"GUIDE AUTO   ",13,column-1);
                    if(column>=14 && column<30) character=view_guide[(29-column)*8 +: 8];
                    if(column==31) character=s_source_usb[player]?"U":(s_legacy[player]?"L":(s_immediate[player]?"I":"F"));
                    if(column==32) character="/";
                    if(column==33) character=s_source_usb[player]||s_legacy[player]?"-":(s_extended[player]?"E":"S");
                    foreground=C_DIM;
                end
                20: begin
                    character=text_char(s_source_usb[player]?"GUIDE ":"CABLE ",6,column-1);
                    if(column>=7 && column<31) character=view_cable_name[(30-column)*8 +: 8];
                    foreground=C_DIM;
                end
                21: begin
                    if(s_source_usb[player]) character=text_char("USB HPS MAPPED / NO HID ID",26,column-1);
                    else begin
                        character=text_char("BLISSTER / MAP FW? / RAW",24,column-1);
                        if(column==18) character=view_firmware_map==1?"3":view_firmware_map==2?"4":"?";
                        if(column>=22) character=text_char(s_mapping_known[player]?"LABELS":"RAW   ",6,column-22);
                        if(view_firmware_map==0 && s_mapping_known[player])
                            character=text_char("LLAPI / MAP COMMON / LABELS",27,column-1);
                    end
                    foreground=s_mapping_known[player]?C_CYAN:C_DIM;
                end
                22: begin
                    character = text_char(s_source_usb[player]?"HPS BIT 0X":"BUTTONS 0X",10,column-1);
                    if (column >= 11 && column < 19)
                        character = hex_char(view_buttons[(18-column)*4 +: 4]);
                    if (column >= 22) character = text_char("0-31 BELOW",10,column-22);
                    foreground = C_DIM;
                end
                23, 24, 25, 26: begin
                    // Eight labelled bits per row. The prefix is the raw
                    // first-bit decimal index (00/08/16/24); the hex word remains above.
                    bit_index = (row-23)*8;
                    if(column==1) character=row<25?"0":row==25?"1":"2";
                    if(column==2) character=row==23?"0":row==24?"8":row==25?"6":"4";
                    if(column==3) character=":";
                    if (column >= 4 && column < 36) begin
                        bit_index = (row-23)*8 + ((column-4)>>2);
                        index = (column-4)&3;
                        if(index<3) character=view_button_labels[bit_index*24+(2-index)*8 +: 8];
                        background = view_buttons[bit_index] && s_valid[player] ? C_CYAN : C_EDGE;
                        foreground = view_buttons[bit_index] && s_valid[player] ? C_BG : C_DIM;
                        if(index==3 || vcount[2:0]==7) background=C_PANEL;
                    end
                end
                27: begin
                    character=text_char("RAW>VIEW  CAL0 DZ00 C0 X0 Y0 S0",31,column-1);
                    if(column==14) character=s_calibrated[player]?"1":"0";
                    if(column==18) character=hex_char(view_deadzone[7:4]);
                    if(column==19) character=hex_char(view_deadzone[3:0]);
                    if(column==22) character=s_center_valid[player]?"1":"0";
                    if(column==25) character=s_invert_x[player]?"1":"0";
                    if(column==28) character=s_invert_y[player]?"1":"0";
                    if(column==31) character=s_swap_sticks[player]?"1":"0";
                    foreground=C_DIM;
                end
                28, 29, 30, 31, 32, 33: begin
                    // Three columns x three rows, each with a raw byte and a bar.
                    if (column >= 1 && column < 37) begin
                        // Only columns 1..36 reach this branch. Explicit
                        // boundaries avoid general signed /12 and %12 logic.
                        axis_index = ((row-28)>>1)*3 +
                                     (column < 13 ? 0 : column < 25 ? 1 : 2);
                        index = column - (column < 13 ? 1 : column < 25 ? 13 : 25);
                        axis_value = view_analog[axis_index*8 +: 8];
                        adjusted_value = view_adjusted[axis_index*8 +: 8];
                        minimum_value = view_minimum[axis_index*8 +: 8];
                        maximum_value = view_maximum[axis_index*8 +: 8];
                        if (!row[0]) begin
                            if (index < 4) character = view_axis_labels[axis_index*32+(3-index)*8 +: 8];
                            if (index == 4) character = hex_char(axis_value[7:4]);
                            if (index == 5) character = hex_char(axis_value[3:0]);
                            if (index == 6) character = ">";
                            if (index == 7) character = hex_char(adjusted_value[7:4]);
                            if (index == 8) character = hex_char(adjusted_value[3:0]);
                            if(s_source_usb[player] && axis_index==8 && index>=4 && index<=8) character="-";
                            foreground = s_valid[player] ? C_TEXT : C_DIM;
                        end else begin
                            if(index==0) character=s_range_valid[player]?hex_char(minimum_value[7:4]):"-";
                            if(index==1) character=s_range_valid[player]?hex_char(minimum_value[3:0]):"-";
                            if(index==2) character="-";
                            if(index==3) character=s_range_valid[player]?hex_char(maximum_value[7:4]):"-";
                            if(index==4) character=s_range_valid[player]?hex_char(maximum_value[3:0]):"-";
                            foreground=C_DIM;
                            if(s_source_usb[player] && axis_index==8 && index<5) character="-";
                            if((vcount&7)<3 && index>=6 && index<10 && !(s_source_usb[player] && axis_index==8)) begin
                                // Raw min/max plus a 32-pixel displayed-value bar.
                                background=C_EDGE;
                                if ((((index-6)*8)+(x&7))*8 < adjusted_value)
                                    background=s_valid[player]?C_CYAN:C_DIM;
                            end
                        end
                    end
                end
                35: begin label = s_source_usb[player]?"STATE CHANGES":"REPORTS      "; label_length=13; metric=3; end
                36: begin label = s_source_usb[player]?"CHANGE GAP US":"INTERVAL US  "; label_length=13; metric=1; end
                37: begin label = "MAX GAP US"; label_length=10; metric=2; end
                38: begin label = s_source_usb[player]?"CHANGE AGE US":"AGE US       "; label_length=13; metric=0; end
                39: begin
                    if(s_source_usb[player]) character=text_char("USB LINK FAULTS: NOT EXPOSED",28,column-1);
                    else begin label = "FAULTS"; label_length=6; metric=4; end
                end
                40: begin
                    character = text_char("LAST:",5,column-1);
                    if (column >= 7) begin
                        if (!s_fault_seen[player]) character = text_char("NONE",4,column-7);
                        else case(view_last_fault)
                            1: character = text_char("TIMEOUT",7,column-7);
                            2: character = text_char("REJECTED REPORT",15,column-7);
                            3: character = text_char("RECEIVE WATCHDOG",16,column-7);
                            default: character = text_char("UNKNOWN",7,column-7);
                        endcase
                    end
                    foreground = s_fault_seen[player] ? C_ORANGE : C_DIM;
                    if(s_source_usb[player]) character=text_char("CHANGES ARE NOT HID REPORTS",27,column-1);
                end
                41: begin
                    if(s_source_usb[player]) character=text_char("PRESENCE / HOTPLUG: UNKNOWN",27,column-1);
                    else begin label = "TYPE CHANGES"; label_length=12; metric=8; end
                end
                42: begin
                    // Fault-category counters are hexadecimal, preserving all 32 bits.
                    character=text_char("T/R/S HEX",9,column-1);
                    if(column>=11 && column<19) character=hex_char(metrics[player*METRICS+5][(18-column)*4 +: 4]);
                    if(column>=20 && column<28) character=hex_char(metrics[player*METRICS+6][(27-column)*4 +: 4]);
                    if(column>=29 && column<37) character=hex_char(metrics[player*METRICS+7][(36-column)*4 +: 4]);
                    foreground=C_DIM;
                    if(s_source_usb[player]) character=text_char("DEFINE BUTTONS IN MISTER MAIN",29,column-1);
                end
                43: begin
                    character = text_char("AUTOFIRE",8,column-1);
                    if (column >= 11) character = text_char(s_auto_enable[player] ? "HOLD" : "OFF ",4,column-11);
                    if (column >= 17) character = text_char("HZ",2,column-20);
                    if (column == 17) character = 8'd48 + view_auto_hz/10;
                    if (column == 18) character = 8'd48 + view_auto_hz%10;
                    if (column >= 24) character = text_char("BIT 0X",6,column-24);
                    if (column == 30) character = hex_char({3'd0,view_auto_button[4]});
                    if (column == 31) character = hex_char(view_auto_button[3:0]);
                    foreground = C_CYAN;
                end
                44: begin
                    character = text_char("RAW 0  OUTPUT 0",15,column-1);
                    if (column == 5) character = s_auto_raw[player] ? "1" : "0";
                    if (column == 15) character = s_auto_output[player] ? "1" : "0";
                    if (column >= 19) begin
                        if (!s_auto_enable[player]) character=text_char("MONITOR",7,column-19);
                        else if (s_auto_running[player]) character=text_char("GENERATING",10,column-19);
                        else if (s_auto_armed[player]) character=text_char("ARMED",5,column-19);
                        else character=text_char("RELEASE TO ARM",14,column-19);
                    end
                    foreground = s_auto_output[player] ? C_GREEN : C_DIM;
                end
                45: begin label="PRESSES"; label_length=7; metric=10; end
                46: begin label="OUTPUT PULSES"; label_length=13; metric=9; end
                47: begin label="PRESS GAP US"; label_length=12; metric=11; end
                49: begin
                    character=text_char("RUMBLE",6,column-1);
                    if (column>=10) begin
                        if (s_rumble_stop[player]) character=text_char("STOP REQUEST",12,column-10);
                        else if (s_rumble_active[player]) character=text_char("TEST ACTIVE",11,column-10);
                        else if (s_rumble_busy[player]) character=text_char("COMMAND BUSY",12,column-10);
                        else if (s_firmware_hold) character=text_char("FIRMWARE PAUSE",14,column-10);
                        else character=text_char("READY / OSD CONTROL",19,column-10);
                    end
                    foreground = C_PINK;
                end
                50: begin
                    if(s_source_usb[player]) character=text_char("USB MAIN / 250MS / LEVEL 00",27,column-1);
                    else if(s_legacy[player]) character=text_char("LEGACY FINITE JOLTS / OPCODE 0X1A",33,column-1);
                    else begin
                        character=text_char("RAW DURATION 00  LEVEL 00",25,column-1);
                        if(column==14) character=hex_char(view_rumble_duration[7:4]);
                        if(column==15) character=hex_char(view_rumble_duration[3:0]);
                        if(column==24) character=hex_char(view_rumble_level[7:4]);
                        if(column==25) character=hex_char(view_rumble_level[3:0]);
                    end
                    if(s_source_usb[player]) begin
                        if(column==26) character=hex_char(view_rumble_level[7:4]);
                        if(column==27) character=hex_char(view_rumble_level[3:0]);
                        if(column==30) character="M";
                        if(column==31) character=":";
                        if(column==32) character=s_usb_motors==0?"B":s_usb_motors==1?"L":s_usb_motors==2?"S":"-";
                    end
                end
                51: begin
                    character=text_char("RESULT",6,column-1);
                    if(column>=9) begin
                        case(view_rumble_result)
                            0: character=text_char("IDLE",4,column-9);
                            1: character=text_char(s_source_usb[player]?"REQUESTS ON":"IN PROGRESS",11,column-9);
                            2: character=text_char(s_source_usb[player]||s_legacy[player]?"REQUESTS OFF":"WRITES SENT ",12,column-9);
                            3: character=text_char("UNAVAILABLE",11,column-9);
                            4: character=text_char("ABORTED",7,column-9);
                            5: character=text_char("DRIVER ERROR",12,column-9);
                            6: character=text_char("HOST TIMEOUT",12,column-9);
                            default: character=text_char("UNKNOWN",7,column-9);
                        endcase
                    end
                    if(column==27) character="E";
                    if(column==28) character="=";
                    if(column==29) character=hex_char(view_rumble_error[7:4]);
                    if(column==30) character=hex_char(view_rumble_error[3:0]);
                    if(s_source_usb[player] && column>=27) character=text_char("ACK N/A",7,column-27);
                    foreground = view_rumble_result>=3 ? C_ORANGE : C_DIM;
                end
                52: begin label=s_source_usb[player]?"REQUESTS":"COMMANDS"; label_length=8; metric=12; end
                default: begin end
            endcase
            if (metric >= 0) begin
                character = text_char(label,label_length,column-1);
                if (column >= 17 && column < 27) begin
                    if ((metric==0 && !s_report_seen[player]) ||
                        (metric==1 && !s_interval_valid[player]) ||
                        (metric==11 && !s_input_interval_valid[player])) character="-";
                    else character = dec_char(decimal[player*METRICS+metric],column-17);
                end
                foreground = (metric==4 && s_fault_seen[player]) ? C_ORANGE : C_TEXT;
            end
            if (s_auto_rumble_notice_active[player] && !s_source_usb[player] && !s_firmware_hold) begin
                if (row==49 && view_auto_rumble_notice_kind!=0) begin
                    character=view_auto_rumble_notice_kind==1?
                        text_char("PSX DETECTED / RUMBLE REQUEST",29,column-1):
                        text_char("N64 DETECTED / RUMBLE PAK TEST",30,column-1);
                    foreground=C_PINK;
                end
                if (row==50 && view_auto_rumble_notice_kind!=0) begin
                    character=view_auto_rumble_notice_kind==1?
                        text_char("TEST REQUESTED / CHECK THE MOTORS",33,column-1):
                        text_char("RUMBLE PAK REQUIRED / REQUEST ONLY",34,column-1);
                    foreground=C_ORANGE;
                end
            end

            // The schematic follows the selected reference map. Unknown maps
            // have a live 32-button drawing instead of inert guessed controls.
            if (vcount >= 88 && vcount < 160) begin
                y = (vcount-88) + ((vcount-88)>>2);
                if (!view_mapping_known || view_layout==0 || view_layout==8) begin
                    if (x>=24 && x<280 && vcount<152) begin
                        bit_index=((vcount-88)>>4)*8+((x-24)>>5);
                        index=(x-24)&31;
                        if(index<28 && ((vcount-88)&15)<14) begin
                            background=s_valid[player]&&view_buttons[bit_index]?C_CYAN:C_EDGE;
                            foreground=s_valid[player]&&view_buttons[bit_index]?C_BG:C_DIM;
                        end
                        if(index<24 && ((vcount-88)&15)>=2 && ((vcount-88)&15)<10) begin
                            character=view_button_labels[bit_index*24+(2-(index>>3))*8 +: 8];
                            font_row=(vcount-2)&7;
                        end
                    end
                end else if (view_layout == 1 || view_layout == 2 || view_layout == 9) begin
                    shape = in_box(x,y,60,14,244,56) ||
                            in_octagon(x,y,61,44,37) || in_octagon(x,y,243,44,37);
                    if (shape) background = C_EDGE;
                    shape = in_box(x,y,61,17,243,53) ||
                            in_octagon(x,y,61,44,34) || in_octagon(x,y,243,44,34);
                    if (shape) background = 24'h253745;
                    if (view_present[14] || view_axes_present[2]) begin
                        if (in_box(x,y,42,3,83,8)) background=view_triggers[0]?C_ORANGE:C_DIM;
                        if (view_axes_present[2] && in_box(x,y,43,4,82,7) &&
                            (x-43)<(view_axes[23:16]>>3)) background=C_ORANGE;
                    end
                    if (view_present[15] || view_axes_present[5]) begin
                        if (in_box(x,y,221,3,262,8)) background=view_triggers[1]?C_ORANGE:C_DIM;
                        if (view_axes_present[5] && in_box(x,y,222,4,261,7) &&
                            (x-222)<(view_axes[47:40]>>3)) background=C_ORANGE;
                    end
                    if (view_present[8] && in_box(x,y,43,11,82,16)) background=view_shoulders[0]?C_CYAN:C_EDGE;
                    if (view_present[9] && in_box(x,y,222,11,261,16)) background=view_shoulders[1]?C_CYAN:C_EDGE;
                    if (reflex_arrow_pixel(x-55,y-24,view_direction[3])) background=view_direction[3]?C_CYAN:C_DIM;
                    if (reflex_arrow_pixel(x-55,57-y,view_direction[2])) background=view_direction[2]?C_CYAN:C_DIM;
                    if (reflex_arrow_pixel(y-35,x-43,view_direction[1])) background=view_direction[1]?C_CYAN:C_DIM;
                    if (reflex_arrow_pixel(y-35,77-x,view_direction[0])) background=view_direction[0]?C_CYAN:C_DIM;
                    if (in_box(x,y,55,35,66,46)) background=C_EDGE;
                    if (view_six_button) begin
                        // Three/six-button Sega and PCE families retain all face controls.
                        if(view_present[4] && reflex_round_pixel(x-215,y-45,view_controls[4])) background=view_controls[4]?C_ORANGE:C_DIM;
                        if(view_present[5] && reflex_round_pixel(x-239,y-42,view_controls[5])) background=view_controls[5]?C_PINK:C_DIM;
                        if(view_present[16] && reflex_round_pixel(x-263,y-39,view_controls[16])) background=view_controls[16]?C_CYAN:C_DIM;
                        if(view_present[6] && reflex_round_pixel(x-215,y-22,view_controls[6])) background=view_controls[6]?C_CYAN:C_DIM;
                        if(view_present[7] && reflex_round_pixel(x-239,y-19,view_controls[7])) background=view_controls[7]?C_GREEN:C_DIM;
                        if(view_present[17] && reflex_round_pixel(x-263,y-16,view_controls[17])) background=view_controls[17]?C_PINK:C_DIM;
                    end else if (view_c_buttons) begin
                        if(reflex_round_pixel(x-199,y-44,view_controls[4])) background=view_controls[4]?C_GREEN:C_DIM;
                        if(reflex_round_pixel(x-219,y-55,view_controls[5])) background=view_controls[5]?C_ORANGE:C_DIM;
                        if(reflex_round_pixel(x-247,y-18,view_controls[16])) background=view_controls[16]?C_ORANGE:C_DIM;
                        if(reflex_round_pixel(x-229,y-34,view_controls[6])) background=view_controls[6]?C_ORANGE:C_DIM;
                        if(reflex_round_pixel(x-265,y-34,view_controls[17])) background=view_controls[17]?C_ORANGE:C_DIM;
                        if(reflex_round_pixel(x-247,y-50,view_controls[7])) background=view_controls[7]?C_ORANGE:C_DIM;
                    end else begin
                        if(view_present[7] && reflex_round_pixel(x-237,y-16,view_face[3])) background=view_face[3]?C_GREEN:C_DIM;
                        if(view_present[5] && reflex_round_pixel(x-253,y-32,view_face[1])) background=view_face[1]?C_PINK:C_DIM;
                        if(view_present[6] && reflex_round_pixel(x-221,y-32,view_face[2])) background=view_face[2]?C_CYAN:C_DIM;
                        if(view_present[4] && reflex_round_pixel(x-237,y-48,view_face[0])) background=view_face[0]?C_ORANGE:C_DIM;
                        if(view_present[16] && reflex_pill_pixel(x-205,y-65,view_controls[16])) background=view_controls[16]?C_CYAN:C_DIM;
                        if(view_present[17] && reflex_pill_pixel(x-260,y-65,view_controls[17])) background=view_controls[17]?C_PINK:C_DIM;
                    end
                    if(view_present[10] && reflex_pill_pixel(x-130,y-31,view_select_start[0])) background=view_select_start[0]?C_CYAN:C_DIM;
                    if(view_present[11] && reflex_pill_pixel(x-161,y-31,view_select_start[1])) background=view_select_start[1]?C_CYAN:C_DIM;
                    if(view_present[18] && reflex_pill_pixel(x-130,y-19,view_controls[18])) background=view_controls[18]?C_ORANGE:C_DIM;
                    if(view_present[19] && reflex_pill_pixel(x-161,y-19,view_controls[19])) background=view_controls[19]?C_ORANGE:C_DIM;
                    if (view_layout == 2 || view_layout == 9) begin
                        if (view_axes_present[0] || view_axes_present[1] || view_present[12]) begin
                            if (in_octagon(x,y,108,58,14)) background=C_BG;
                            if (in_octagon(x,y,108,58,12)) background=view_controls[12]?C_GREEN:C_EDGE;
                            stick_x = ($signed({1'b0,view_axes[7:0]})-128)>>>4;
                            stick_y = ($signed({1'b0,view_axes[15:8]})-128)>>>4;
                            if (in_octagon(x,y,108+stick_x,58+stick_y,4)) background=C_CYAN;
                        end
                        if (view_axes_present[3] || view_axes_present[4] || view_present[13]) begin
                            if (in_octagon(x,y,180,58,14)) background=C_BG;
                            if (in_octagon(x,y,180,58,12)) background=view_controls[13]?C_GREEN:C_EDGE;
                            stick_x = ($signed({1'b0,view_axes[31:24]})-128)>>>4;
                            stick_y = ($signed({1'b0,view_axes[39:32]})-128)>>>4;
                            if (in_octagon(x,y,180+stick_x,58+stick_y,4)) background=C_PINK;
                        end
                    end
                end else if (view_layout == 3) begin
                    if(in_box(x,y,107,2,197,77)) background=C_EDGE;
                    if(in_box(x,y,110,5,194,74)) background=24'h253745;
                    if(view_present[10] && reflex_pill_pixel(x-119,y-7,view_controls[10])) background=view_controls[10]?C_CYAN:C_DIM;
                    if(view_present[11] && reflex_pill_pixel(x-171,y-7,view_controls[11])) background=view_controls[11]?C_CYAN:C_DIM;
                    for(j=0;j<12;j=j+1)
                        if(view_present[j+20] && reflex_round_pixel(x-(119+(j%3)*26),y-(21+(j/3)*14),view_controls[j+20]))
                            background=view_controls[j+20]?C_CYAN:C_DIM;
                    for(j=0;j<4;j=j+1)
                        if(view_present[j+4] && reflex_round_pixel(x-(220+(j%2)*23),y-(24+(j/2)*23),view_controls[j+4]))
                            background=view_controls[j+4]?C_PINK:C_DIM;
                    if(view_present[8] && in_box(x,y,42,5,82,11)) background=view_controls[8]?C_CYAN:C_EDGE;
                    if(view_present[9] && in_box(x,y,222,5,262,11)) background=view_controls[9]?C_CYAN:C_EDGE;
                    if(view_present[16] && reflex_round_pixel(x-220,y-66,view_controls[16])) background=view_controls[16]?C_GREEN:C_DIM;
                    if(view_present[17] && reflex_round_pixel(x-243,y-66,view_controls[17])) background=view_controls[17]?C_GREEN:C_DIM;
                    if(view_present[18] && reflex_pill_pixel(x-58,y-67,view_controls[18])) background=view_controls[18]?C_ORANGE:C_DIM;
                    stick_x=view_axes_present[0]?($signed({1'b0,view_axes[7:0]})-128)>>>4:
                        (view_direction[0]?7:0)-(view_direction[1]?7:0);
                    stick_y=view_axes_present[1]?($signed({1'b0,view_axes[15:8]})-128)>>>4:
                        (view_direction[2]?7:0)-(view_direction[3]?7:0);
                    if(in_octagon(x,y,65,41,20)) background=C_EDGE;
                    if(in_octagon(x,y,65+stick_x,41+stick_y,8)) background=C_CYAN;
                end else if (view_layout == 4) begin
                    if(in_box(x,y,40,52,280,76)) background=C_EDGE;
                    stick_x=view_axes_present[0]?($signed({1'b0,view_axes[7:0]})-128)>>>4:
                        (view_direction[0]?7:0)-(view_direction[1]?7:0);
                    stick_y=view_axes_present[1]?($signed({1'b0,view_axes[15:8]})-128)>>>4:
                        (view_direction[2]?7:0)-(view_direction[3]?7:0);
                    if(in_box(x,y,86+stick_x,24+stick_y,94+stick_x,57)) background=C_DIM;
                    if(in_octagon(x,y,90+stick_x,20+stick_y,14)) background=C_CYAN;
                    for(j=0;j<4;j=j+1)
                        if(view_present[j+4] && reflex_round_pixel(x-(185+(j%2)*24),y-(35+(j/2)*23),view_controls[j+4]))
                            background=view_controls[j+4]?C_PINK:C_DIM;
                    if(view_present[16] && reflex_round_pixel(x-233,y-35,view_controls[16])) background=view_controls[16]?C_GREEN:C_DIM;
                    if(view_present[17] && reflex_round_pixel(x-233,y-58,view_controls[17])) background=view_controls[17]?C_GREEN:C_DIM;
                    if(view_present[10] && reflex_pill_pixel(x-137,y-20,view_controls[10])) background=view_controls[10]?C_CYAN:C_DIM;
                    if(view_present[11] && reflex_pill_pixel(x-161,y-20,view_controls[11])) background=view_controls[11]?C_CYAN:C_DIM;
                end else if (view_layout == 5 || view_layout == 7) begin
                    if(in_octagon(x,y,152,42,32)) background=C_DIM;
                    if(in_octagon(x,y,152,42,26)) background=C_PANEL;
                    if(in_box(x,y,146,17,158,70)||in_box(x,y,126,37,178,47)) background=C_EDGE;
                    if(in_octagon(x,y,152,42,10)) background=C_CYAN;
                    stick_x=($signed({1'b0,view_axes[55:48]})-128)>>>3;
                    if(view_axes_present[6] && in_octagon(x,y,152+stick_x,26,4)) background=C_ORANGE;
                    if(view_layout==7) begin
                        if(in_octagon(x,y,68,42,23)||in_octagon(x,y,236,42,23)) background=C_EDGE;
                        if(in_octagon(x,y,68+stick_x,42,4)) background=view_controls[4]?C_GREEN:C_CYAN;
                        stick_x=($signed({1'b0,view_axes[63:56]})-128)>>>3;
                        if(in_octagon(x,y,236+stick_x,42,4)) background=view_controls[5]?C_GREEN:C_CYAN;
                    end
                end else if(view_layout==6) begin
                    if(in_box(x,y,82,17,220,36)||in_box(x,y,102,36,134,75)) background=C_EDGE;
                    if(in_box(x,y,86,20,216,31)) background=C_DIM;
                    if(in_box(x,y,139,36,163,53)) background=C_EDGE;
                    if(in_box(x,y,144,36,158,48)) background=C_PANEL;
                    if(in_box(x,y,137,35,143,45)) background=view_controls[4]?C_ORANGE:C_DIM;
                end
                // All 32 transported bits also have a visible lamp inside the
                // drawing area, including optional/unknown controls above bit15.
                if (y>=82 && y<88 && x>=8 && x<264) begin
                    bit_index=(x-8)>>3;
                    if (((x-8)&7)<6)
                        background=s_valid[player]&&view_buttons[bit_index]?C_CYAN:C_EDGE;
                end
                if(row==19 && column>=34) begin
                    character=text_char("RAW",3,column-34); foreground=C_DIM;
                end
            end
        end
        if (row == 54) begin
            character=text_char("F12 OPTIONS / SOURCE, CABLE GUIDES, FW MAPS, CALIBRATION AND RUMBLE",67,(hcount>>3)-2);
            foreground=C_CYAN;
        end
        if (row == 56) begin
            character=text_char("LLAPI = REPORT TIMING. USB = OBSERVED CHANGES, NOT HID REPORT RATE.",67,(hcount>>3)-2);
            foreground=C_DIM;
        end
        if (row == 57) begin
            character=text_char("USB OBSERVATION PAUSES IN OSD. RUMBLE REQUESTS DO NOT CONFIRM MOTOR MOVEMENT.",77,(hcount>>3)-2);
            foreground=C_DIM;
        end
        // Firmware mode uses the existing footer; both controller panes stay
        // visible. The snapshot reports helper facts, never inferred USB IDs.
        if (s_firmware_hold && row >= 54 && row <= 58) begin
            character = " "; foreground = C_DIM;
            case (row)
                54: begin
                    character=text_char("FIRMWARE BLISSTER | TARGET 3.0.034.1 | INSTALLED UNKNOWN",56,footer_column);
                    foreground=C_CYAN;
                end
                55: begin
                    character=text_char("STATE:                PORT: -   PROGRESS: 000%   P1: -  P2: -",61,footer_column);
                    if(footer_column>=7 && footer_column<22) case(s_firmware_state)
                        0: character=text_char("IDLE",4,footer_column-7);
                        1: character=text_char("CHECKING",8,footer_column-7);
                        2: character=text_char("READY",5,footer_column-7);
                        3: character=text_char("WAIT RESET",10,footer_column-7);
                        4: character=text_char("FLASHING",8,footer_column-7);
                        5: character=text_char("RELEASE RESET",13,footer_column-7);
                        6: character=text_char("DONE",4,footer_column-7);
                        7: character=text_char("ERROR",5,footer_column-7);
                        8: character=text_char("DISABLED",8,footer_column-7);
                        default: character=text_char("UNKNOWN",7,footer_column-7);
                    endcase
                    if(footer_column==28) character=s_firmware_active_port==1 ? "1" :
                        s_firmware_active_port==2 ? "2" : "-";
                    if(footer_column==42) character=hex_char(s_firmware_percent[11:8]);
                    if(footer_column==43) character=hex_char(s_firmware_percent[7:4]);
                    if(footer_column==44) character=hex_char(s_firmware_percent[3:0]);
                    if(footer_column==53) character=s_firmware_flags[4] ? "Y" : "-";
                    if(footer_column==60) character=s_firmware_flags[5] ? "Y" : "-";
                    foreground=s_firmware_state==7 ? C_ORANGE : C_TEXT;
                end
                56: begin
                    if(!s_firmware_linked && s_firmware_state==4)
                        character=text_char("LINK LOST WHILE FLASHING. KEEP POWER ON AND RESET HELD.",55,footer_column);
                    else if(!s_firmware_linked)
                        character=text_char("HELPER REQUIRED. WAIT FOR ITS LINK BEFORE ANY FIRMWARE ACTION.",62,footer_column);
                    else if(s_firmware_state==4)
                        character=text_char("KEEP RESET HELD AND POWER ON. WAIT FOR THE RELEASE MESSAGE.",59,footer_column);
                    else if(s_firmware_pending)
                        character=text_char("WAITING FOR THE HELPER TO ACKNOWLEDGE YOUR ACTION.",50,footer_column);
                    else if(s_firmware_state==3)
                        character=text_char("HOLD ONLY RESET FOR THE CURRENT PORT. THEN CONFIRM IN F12.",58,footer_column);
                    else if(s_firmware_state==5)
                        character=text_char("RELEASE RESET. CONFIRM AGAIN IN F12 WHEN IT IS RELEASED.",56,footer_column);
                    else if(s_firmware_state==6)
                        character=text_char("SELECTED OPERATIONS FINISHED. TEST THE PORTS ON MISTER.",55,footer_column);
                    else if(s_firmware_state==2)
                        character=text_char("PACKAGE CHECKS PASSED. THIS CHECK DID NOT FLASH THE BOARD.",58,footer_column);
                    else character=text_char("F12 FIRMWARE: CHECK, PREPARE, CONFIRM RESET OR CANCEL.",54,footer_column);
                    foreground=C_ORANGE;
                end
                57: begin
                    if(s_firmware_error!=0) begin
                        character=text_char("ERROR 0X00: ",12,footer_column);
                        if(footer_column==8) character=hex_char(s_firmware_error[7:4]);
                        if(footer_column==9) character=hex_char(s_firmware_error[3:0]);
                        if(footer_column>=12) case(s_firmware_error)
                            1: character=text_char("REQUEST NOT ACCEPTED",20,footer_column-12);
                            2: character=text_char("SESSION CHANGED; RETRY FROM THE MENU",36,footer_column-12);
                            3: character=text_char("STEP NOT AVAILABLE",18,footer_column-12);
                            4: character=text_char("FIRMWARE OR PROGRAMMER VALIDATION FAILED",40,footer_column-12);
                            5: character=text_char("NO BOOTLOADER: CHECK THE SELECTED RESET",39,footer_column-12);
                            6: character=text_char("MULTIPLE BOOTLOADERS: HOLD ONLY ONE RESET",41,footer_column-12);
                            7: character=text_char("FLASH FAILED; PORT UPDATE NOT CONFIRMED",39,footer_column-12);
                            8: character=text_char("LINK TIMED OUT; UNCONFIRMED STEPS DISARMED",42,footer_column-12);
                            9: character=text_char("FLASH DISABLED BY HELPER",24,footer_column-12);
                            10: character=text_char("FILE OR DEVICE COMMUNICATION ERROR",34,footer_column-12);
                            11: character=text_char("OPERATION CANCELLED",19,footer_column-12);
                            12: character=text_char("CORE CHANGED; REMAINING STEPS DISARMED",38,footer_column-12);
                            default: character=text_char("UNKNOWN HELPER ERROR",20,footer_column-12);
                        endcase
                        foreground=C_ORANGE;
                    end else if(!s_firmware_linked)
                        character=text_char("INSTALL/START THE FIRMWARE HELPER. HARDWARE VALIDATION PENDING.",63,footer_column);
                    else if(!s_firmware_flags[1])
                        character=text_char("FLASH LOCKED IN HELPER / PACKAGE CHECKS AVAILABLE.",50,footer_column);
                    else if(s_firmware_flags[0])
                        character=text_char("PACKAGE VERIFIED / FLASH ENABLED / HARDWARE VALIDATION PENDING.",63,footer_column);
                    else character=text_char("FLASH ENABLED / CHECK THE FIRMWARE PACKAGE BEFORE PREPARING.",60,footer_column);
                end
                58: character=text_char("PORT LABELS FOLLOW YOUR RESET CHOICE; PHYSICAL PORT IS NOT DETECTED.",68,footer_column);
                default: character=" ";
            endcase
        end

        if (row == 59) begin
            character=text_char("CONTROLLER LAB 1.1 / LEGACY + JOSH / ENHANCED 1.2 / 1.3X EXP / USB",66,(hcount>>3)-2);
            foreground=C_DIM;
        end
    end

    // Two 50 MHz phases per pixel keep the text mux and glyph lookup separated.
    reg [7:0] glyph_character = 0;
    reg [2:0] glyph_row = 0, glyph_x = 0;
    reg [23:0] glyph_foreground = 0, glyph_background = 0;
    reg glyph_hsync = 1, glyph_vsync = 1, glyph_de = 0;
    wire [7:0] glyph_pixels;
    llapi_test_font font (.character(glyph_character), .row(glyph_row), .pixels(glyph_pixels));
    always @(posedge clk) begin
        if (!pixel_phase) begin
            glyph_character <= character;
            glyph_row <= font_row;
            glyph_x <= hcount[2:0];
            glyph_foreground <= foreground;
            glyph_background <= background;
            glyph_hsync <= !(hcount >= 656 && hcount < 752);
            glyph_vsync <= !(vcount >= 490 && vcount < 492);
            glyph_de <= hcount < 640 && vcount < 480;
        end else begin
            hsync <= glyph_hsync; vsync <= glyph_vsync; de <= glyph_de;
            if (!glyph_de) {red,green,blue} <= 0;
            else {red,green,blue} <= glyph_pixels[7-glyph_x] ? glyph_foreground : glyph_background;
        end
    end
endmodule
