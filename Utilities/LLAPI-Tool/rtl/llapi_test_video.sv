// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// Single-screen, two-slot LLAPI / MiSTer USB diagnostic dashboard.
// All inputs, frame snapshots, text and pixels share the 50 MHz clock.
// 800 x 525 total / 640 x 480 active at 25 MHz = 59.5238 Hz.
module llapi_test_video (
    input wire clk,
    input wire reset,
    input wire [1:0] display_mode, performance_ready,
    input wire [1:0] repeat_ready,repeat_regular,
    input wire [1:0][31:0] repeat_period,
    input wire [1:0][7:0] repeat_rate,
    input wire [1:0][2:0] smart_map_state, usb_visual,
    input wire performance_analog,
    input wire [1:0] stick_right,
    input wire [1:0][1:0] stick_state,
    input wire [1:0][7:0] stick_dx,stick_dy,stick_sectors,
    input wire [1:0][15:0] stick_min_sq,stick_max_sq,
    input wire [1:0][31:0] performance_min,performance_mean,performance_max,performance_jitter,
    input wire [1:0] enabled,
    input wire [1:0] port_unavailable,
    input wire llapi_gpa, user_mode_snac,
    input wire [1:0] source_usb, source_snac,
    input wire [1:0][6:0] snac_art_id,
    input wire [1:0] snac_presence_known, snac_supported_ports,
    input wire snac_configuration_ok,
    input wire [1:0][63:0] snac_native_report,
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
    localparam integer METRICS = 23;

    reg [1:0] s_display_mode=0, s_performance_ready=0;
    reg [1:0] s_repeat_ready=0,s_repeat_regular=0;
    reg [1:0][2:0] s_smart_map=0,s_usb_visual=0;
    reg s_performance_analog=0;
    reg [1:0] s_stick_right=0;
    reg [1:0][1:0] s_stick_state=0;
    reg [1:0][7:0] s_stick_sectors=0;
    wire classic_view=s_display_mode==1;
    wire performance_view=s_display_mode==2;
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
    reg [1:0] s_unavailable = 0;
    reg s_llapi_gpa = 0, s_user_mode_snac = 0;
    reg [1:0] s_source_usb = 0, s_usb_osd_paused = 0, s_id_legacy = 0, s_mapping_known = 0;
    reg [1:0] s_source_snac=0, s_snac_presence=0, s_snac_supported=0;
    reg s_snac_configuration_ok=0;
    reg [1:0][6:0] s_snac_art_id=0;
    reg [1:0][63:0] s_snac_native=0;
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
    reg [5:0] convert_index = 0;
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
            s_performance_analog<=0;s_stick_right<=0;s_stick_state<=0;s_stick_sectors<=0;
            s_display_mode<=0; s_performance_ready<=0; s_repeat_ready<=0; s_repeat_regular<=0; s_smart_map<=0; s_usb_visual<=0;
            s_enabled <= 0; s_valid <= 0; s_report_seen <= 0;
            s_unavailable <= 0; s_llapi_gpa <= 0; s_user_mode_snac <= 0;
            s_source_usb <= 0; s_usb_osd_paused <= 0; s_id_legacy <= 0; s_mapping_known <= 0;
            s_source_snac<=0; s_snac_presence<=0; s_snac_supported<=0;
            s_snac_configuration_ok<=0; s_snac_art_id<=0; s_snac_native<=0;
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
                s_display_mode<=display_mode==3 ? 2'd0 : display_mode;
                s_smart_map<=smart_map_state; s_usb_visual<=usb_visual;
                s_performance_analog<=performance_analog;s_stick_right<=stick_right;
                s_stick_state<=stick_state;s_stick_sectors<=stick_sectors;
                s_performance_ready<=performance_ready & valid & ~port_unavailable;
                s_repeat_ready<=repeat_ready & valid & ~port_unavailable;
                s_repeat_regular<=repeat_regular;
                s_enabled <= enabled & ~port_unavailable; s_valid <= valid & ~port_unavailable;
                s_report_seen <= report_seen;
                s_unavailable <= port_unavailable; s_llapi_gpa <= llapi_gpa;
                s_user_mode_snac <= user_mode_snac;
                s_source_usb <= source_usb; s_usb_osd_paused <= usb_osd_paused;
                s_source_snac<=source_snac; s_snac_presence<=snac_presence_known;
                s_snac_supported<=snac_supported_ports; s_snac_configuration_ok<=snac_configuration_ok;
                s_snac_art_id<=snac_art_id; s_snac_native<=snac_native_report;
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
                    metrics[p*METRICS+13] <= performance_min[p];
                    metrics[p*METRICS+14] <= performance_mean[p];
                    metrics[p*METRICS+15] <= performance_max[p];
                    metrics[p*METRICS+16] <= performance_jitter[p];
                    metrics[p*METRICS+17] <= {24'd0,stick_dx[p]};
                    metrics[p*METRICS+18] <= {24'd0,stick_dy[p]};
                    metrics[p*METRICS+19] <= {16'd0,stick_min_sq[p]};
                    metrics[p*METRICS+20] <= {16'd0,stick_max_sq[p]};
                    metrics[p*METRICS+21] <= repeat_period[p];
                    metrics[p*METRICS+22] <= {24'd0,repeat_rate[p]};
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
    // Every call uses a length <=80 and a raster column in -64..99.
    // Constrain the index explicitly instead of synthesizing an integer shift.
    function automatic [7:0] text_char(input [639:0] value,
                                      input [6:0] length,
                                      input signed [7:0] column);
        reg [6:0] offset;
        begin
            offset=length-7'd1-column[6:0];
            if (column < 0 || column >= $signed({1'b0,length})) text_char = " ";
            else text_char = value[{offset,3'b000} +: 8];
        end
    endfunction
    // Five fixed columns keep both selected inputs visible on the status line.
    // A USB input remains usable even when the native adapter lacks that port.
    function automatic [39:0] input_label(input is_usb, input is_snac,
                                         input unavailable);
        input_label = is_usb ? "USB  " : unavailable ? "N/A  " :
                      is_snac ? "SNAC " : "LLAPI";
    endfunction
    // Original 7x7 block lettering for the wordmark only. Two-column stems,
    // broad chrome faces and clipped outer corners survive the small header.
    // Constant character/row cases use the existing two-phase pixel pipeline.
    function automatic [7:0] title_pixels(input [7:0] value, input [2:0] line);
        reg [48:0] face;
        begin
            case (value)
                "C": face = {7'b0111111,7'b1111111,7'b1100000,7'b1100000,
                             7'b1100000,7'b1111111,7'b0111111};
                "O": face = {7'b0111110,7'b1111111,7'b1100011,7'b1100011,
                             7'b1100011,7'b1111111,7'b0111110};
                "N": face = {7'b1100011,7'b1110011,7'b1111011,7'b1101111,
                             7'b1100111,7'b1100011,7'b1100011};
                "T": face = {7'b1111111,7'b1111111,7'b0011100,7'b0011100,
                             7'b0011100,7'b0011100,7'b0011100};
                "R": face = {7'b1111110,7'b1111111,7'b1100011,7'b1111110,
                             7'b1111100,7'b1101110,7'b1100111};
                "L": face = {7'b1100000,7'b1100000,7'b1100000,7'b1100000,
                             7'b1100000,7'b1111111,7'b1111111};
                "E": face = {7'b1111111,7'b1111111,7'b1100000,7'b1111110,
                             7'b1100000,7'b1111111,7'b1111111};
                "A": face = {7'b0111110,7'b1111111,7'b1100011,7'b1111111,
                             7'b1111111,7'b1100011,7'b1100011};
                "B": face = {7'b1111110,7'b1111111,7'b1100011,7'b1111110,
                             7'b1100011,7'b1111111,7'b1111110};
                default: face = 49'd0;
            endcase
            case (line)
                0: title_pixels = {face[48:42],1'b0};
                1: title_pixels = {face[41:35],1'b0};
                2: title_pixels = {face[34:28],1'b0};
                3: title_pixels = {face[27:21],1'b0};
                4: title_pixels = {face[20:14],1'b0};
                5: title_pixels = {face[13:7],1'b0};
                6: title_pixels = {face[6:0],1'b0};
                default: title_pixels = 8'd0;
            endcase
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
            .source_snac(s_source_snac[diagram_port]),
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
    wire [63:0] view_snac_native = hcount >= 320 ? s_snac_native[1] : s_snac_native[0];
    wire view_source_usb = hcount >= 320 ? s_source_usb[1] : s_source_usb[0];
    wire view_mapping_known = hcount >= 320 ? s_mapping_known[1] : s_mapping_known[0];
    wire [5:0] view_effective_profile = hcount >= 320 ? s_effective_profile[1] : s_effective_profile[0];
    wire [31:0] view_controls = hcount >= 320 ? diagram_controls[1] : diagram_controls[0];
    wire [31:0] view_present = hcount >= 320 ? diagram_present[1] : diagram_present[0];
    wire [63:0] view_axes = hcount >= 320 ? diagram_axes[1] : diagram_axes[0];
    wire [7:0] view_axes_present = hcount >= 320 ? diagram_axes_present[1] : diagram_axes_present[0];
    // LLAPI validity is qualified by the real transport. A saved/manual guide
    // is useful history, but must not look like a currently connected pad when
    // an enabled native port is waiting for its next valid report. Intentional
    // pauses, driver handoffs and USB/SNAC observation retain their own views.
    wire [1:0] awaiting_controller = s_enabled & ~s_valid & ~s_source_usb &
        ~s_source_snac & ~s_switch & ~s_unavailable & {2{!s_firmware_hold}};
    // Identity chooses a distinct body. Map availability only gates highlights.
    wire [1:0][6:0] art_id, llapi_art_id;
    // A whole permutation pressed together is unambiguous even when its
    // individual labels differ. These display bits never reach the raw grid,
    // diagnostics, autofire, or the adapter. Do not infer a firmware version.
    function automatic [31:0] agreed_chord(input [5:0] guide, input [31:0] raw);
        begin
            agreed_chord = 0;
            case (guide)
                2:  if (&raw[1:0]) agreed_chord = 32'h030;   // NES A+B
                3:  if (&raw[3:2]) agreed_chord = 32'h0c0;   // SNES X+Y
                6:  if (&raw[7:6]) agreed_chord = 32'h30000; // MD6 C+Z
                15: if (&{raw[7:6],raw[3]}) agreed_chord = 32'h30040; // III+IV+VI
                32: if (&raw[5:4]) agreed_chord = 32'hc00;   // Virtual Boy Select+Start
                default: ;
            endcase
        end
    endfunction
    // See controller_maps.json. Only offer a choice for guides where
    // switching to a documented reference can reveal additional fields.
    function automatic has_map_choice(input [5:0] guide);
        case (guide)
            2,3,5,6,13,15,16,21,29,30,32,35,36,38,39,40,41,42,43,44,45:
                has_map_choice = 1'b1;
            default: has_map_choice = 1'b0;
        endcase
    endfunction
    wire [1:0][31:0] artwork_controls, artwork_present;
    wire [1:0] auto_help;
    genvar art_port;
    generate for (art_port=0; art_port<2; art_port=art_port+1) begin: artwork_identity
        wire [2:0] style=s_usb_visual[art_port];
        assign art_id[art_port] = s_source_snac[art_port] ? s_snac_art_id[art_port] :
            s_source_usb[art_port] && style>=1 && style<=4 ? 7'd83+{4'd0,style} : llapi_art_id[art_port];
        wire auto_llapi = s_enabled[art_port] && s_valid[art_port] &&
            !s_source_snac[art_port] && !s_source_usb[art_port] &&
            s_firmware_map[art_port]==0 && !s_switch[art_port] && !s_firmware_hold;
        wire [5:0] guide = s_effective_profile[art_port];
        wire [31:0] chord = auto_llapi && s_mapping_known[art_port] ?
            agreed_chord(guide, s_buttons[art_port]) : 32'd0;
        assign artwork_controls[art_port] = diagram_controls[art_port] | chord;
        assign artwork_present[art_port] = diagram_present[art_port] | chord;
        assign auto_help[art_port] = auto_llapi && has_map_choice(guide) &&
            art_id[art_port]!=7'd76; // Dreamcast ASCII Pad has no trigger zones.
        llapi_controller_art_select choose (
            .source_usb(s_source_usb[art_port]), .id_legacy(s_id_legacy[art_port]),
            .manual_selected(s_manual[art_port]), .controller_type(s_type[art_port]),
            .effective_profile(s_effective_profile[art_port]), .art_id(llapi_art_id[art_port])
        );
    end endgenerate
    wire [6:0] view_art_id = hcount >= 320 ? art_id[1] : art_id[0];
    wire art_port_select = hcount >= 320;
    // Classic magnifies the existing texture 2x; no additional atlas or RAM.
    wire [9:0] art_half_x = hcount - (art_port_select ? 10'd320 : 10'd0);
    wire [9:0] art_large_y = vcount - 10'd96;
    wire [9:0] art_local_x = classic_view ? (art_half_x >> 1) :
                             hcount - (art_port_select ? 10'd400 : 10'd80);
    wire art_region = (classic_view ? (hcount<640 && vcount>=96 && vcount<224) :
                          (vcount>=88 && vcount<152 && art_local_x<160)) &&
                      !s_unavailable[art_port_select] && !awaiting_controller[art_port_select];
    wire [5:0] art_local_y = classic_view ? art_large_y[6:1] : vcount - 10'd88;
    wire art_opaque;
    wire [23:0] art_color;
    // One instance, one texture ROM: both cards share the same pixel pipeline.
    llapi_controller_art artwork (
        .clk(clk), .reset(reset), .start(frame_start), .art_id(art_id),
        .valid(s_valid), .mapping_known(s_mapping_known),
        .controls(artwork_controls), .present(artwork_present),
        .axes(diagram_axes), .axes_present(diagram_axes_present),
        .request(!pixel_phase), .enable(art_region), .port_select(art_port_select),
        .pixel_x(art_local_x[7:0]), .pixel_y(art_local_y),
        .opaque(art_opaque), .color(art_color), .busy()
    );

    // All numeric rows use the same ten digit positions. Select the metric
    // directly by raster row/view, then read the BCD array only once. The
    // original view-specific validity, colors, labels and overlays are intact.
    reg [4:0] decimal_metric;
    wire [6:0] decimal_row=vcount[9:3];
    always @* begin
        decimal_metric=0;
        if(performance_view && s_performance_analog) begin
            case(decimal_row)
                31:decimal_metric=17;
                33:decimal_metric=18;
                39:decimal_metric=19;
                41:decimal_metric=20;
                default:decimal_metric=0;
            endcase
        end else if(performance_view) begin
            case(decimal_row)
                29:decimal_metric=13;
                31:decimal_metric=14;
                33:decimal_metric=15;
                35:decimal_metric=16;
                43:decimal_metric=22;
                45:decimal_metric=21;
                47:decimal_metric=9;
                default:decimal_metric=0;
            endcase
        end else begin
            case(decimal_row)
                35:decimal_metric=3;
                36:decimal_metric=1;
                37:decimal_metric=2;
                38:decimal_metric=0;
                39:decimal_metric=4;
                41:decimal_metric=8;
                45:decimal_metric=10;
                46:decimal_metric=9;
                47:decimal_metric=11;
                52:decimal_metric=12;
                default:decimal_metric=0;
            endcase
        end
    end
    wire [5:0] decimal_addr={1'b0,decimal_metric}+(hcount>=320?6'd23:6'd0);
    // hcount modulo the two panel origins; numeric columns 17..26 only.
    wire [9:0] decimal_local_x=hcount-(hcount>=320?10'd328:10'd8);
    wire [3:0] decimal_digit=decimal_local_x[6:3]-4'd1;
    wire [3:0] decimal_nibble=4'd9-decimal_digit;
    wire [39:0] view_decimal=decimal[decimal_addr];
    wire [7:0] view_decimal_char=8'd48+{4'd0,view_decimal[{decimal_nibble,2'b00}+:4]};

    reg [7:0] character;
    reg [23:0] foreground, background;
    reg [2:0] font_row, font_x;
    reg title_font;
    reg [10:0] header_x, header_diagonal;
    reg [2:0] header_slant;
    integer player, column, row, x, y, j, metric, index, bit_index, axis_index;
    integer footer_column;
    reg [7:0] axis_value, adjusted_value, minimum_value, maximum_value;
    reg axis_unavailable;
    reg [639:0] label;
    integer label_length;
    reg [31:0] hex_value;
    // Text is intentionally ASCII-only so every firmware/font environment agrees.
    // Specific artwork accompanies the raw values; unknown IDs retain a live grid.
    always @* begin
        player = hcount >= 320 ? 1 : 0;
        x = hcount - (player ? 328 : 8);
        y = vcount;
        column = x >>> 3;
        row = vcount >> 3;
        footer_column = (hcount >> 3)-2;
        font_row = vcount[2:0];
        font_x = hcount[2:0];
        title_font = 1'b0;
        header_x = 0; header_slant = 0;
        header_diagonal = {1'b0,hcount} + {6'd0,vcount[4:0]};
        character = " "; foreground = C_TEXT; background = C_BG;
        label = 0; label_length = 0; metric = -1; index = 0; j = 0;
        bit_index = 0; axis_index = 0; axis_value = 0;
        adjusted_value = 0; minimum_value = 0; maximum_value = 0; axis_unavailable=0;
        hex_value = 0;

        if (vcount >= 40 && vcount < 424 && x >= 0 && x < 304) begin
            background = C_PANEL;
            if (x == 0 || x == 303 || vcount == 40 || vcount == 423)
                background = C_EDGE;
        end
        if (vcount < 31) begin
            // Static copper/chrome wordmark. Dedicated block glyphs in the
            // existing pipeline: 4x horizontal, 3x vertical, one-pixel slant
            // per glyph row. Only shifts, small constant cases and adders;
            // no extra font ROM, pixel clock, animation state or DSPs.
            background = 24'h0C1320;
            if (vcount < 3) background = 24'h131D2D;
            if (vcount >= 4 && vcount < 25) begin
                case (vcount)
                    4,5,6:    font_row = 0;
                    7,8,9:    font_row = 1;
                    10,11,12: font_row = 2;
                    13,14,15: font_row = 3;
                    16,17,18: font_row = 4;
                    19,20,21: font_row = 5;
                    default:  font_row = 6;
                endcase
                header_slant = 3'd6 - font_row;
                header_x = {1'b0,hcount} - 11'd16 - {8'd0,header_slant};
                if (header_x < 448) begin
                    character = text_char("CONTROLLER LAB",14,header_x[8:5]);
                    font_x = header_x[4:2];
                    title_font = 1'b1;
                end
                case (vcount)
                    4:        foreground = 24'hECFCFF;
                    5,6:      foreground = 24'hB4F1F7;
                    7:        foreground = 24'h84E5EB;
                    8,9,10:   foreground = C_CYAN;
                    11:       foreground = 24'h3495B2;
                    12:       foreground = 24'h24506F;
                    13:       foreground = 24'h20334E;
                    14:       foreground = 24'hFFF0FA;
                    15:       foreground = 24'hFFC4E4;
                    16,17:    foreground = 24'hEB8AC4;
                    18,19:    foreground = 24'hC95A9E;
                    20,21:    foreground = 24'h943D7D;
                    22,23:    foreground = 24'h65345F;
                    default:  foreground = 24'hB16F9A;
                endcase
            end
            // Three understated italic accents separate the wordmark from
            // the small author signature; the title itself appears once.
            if (vcount >= 5 && vcount < 24 && hcount >= 468 && hcount < 508) begin
                if (header_diagonal >= 494 && header_diagonal < 497)
                    background = 24'h31566D;
                if (header_diagonal >= 501 && header_diagonal < 504)
                    background = 24'h594466;
                if (header_diagonal >= 508 && header_diagonal < 511)
                    background = 24'h86516F;
            end
            if (hcount >= 512 && hcount < 624 && vcount >= 11 && vcount < 19) begin
                character = text_char("ULTIMATEMISTER",14,(hcount>>3)-64);
                font_row = vcount - 11;
                font_x = hcount[2:0];
                foreground = 24'hB2C6D9;
            end
            if (hcount >= 16 && hcount < 624) begin
                case (vcount)
                    27: background = 24'h263C50;
                    28: background = hcount < 320 ? 24'h46758A : 24'h855474;
                    29: background = 24'h263141;
                    default: ;
                endcase
            end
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
            if ((hcount>>3)>=47) begin
                if (&s_source_usb) character=text_char("USB INPUTS",10,(hcount>>3)-47);
                else if (s_user_mode_snac) character=text_char("SNAC",4,(hcount>>3)-47);
                else if (s_llapi_gpa) character=text_char("GPA ADV 1P",10,(hcount>>3)-47);
                else character=text_char("BLISSTER 2P",11,(hcount>>3)-47);
            end
            if ((hcount>>3)>=59)
                character=text_char({"P1:",input_label(s_source_usb[0],s_source_snac[0],s_unavailable[0]),
                    " P2:",input_label(s_source_usb[1],s_source_snac[1],s_unavailable[1])},17,(hcount>>3)-59);
            foreground = C_DIM;
        end else if (x >= 0 && x < 304) begin
            case (row)
                6, 7: begin
                    font_row = (vcount-48) >> 1;
                    if (column == 1) character = "P";
                    if (column == 2) character = player ? "2" : "1";
                    if (column >= 5 && column < 29)
                        character = awaiting_controller[player] ?
                            text_char("INSERT CONTROLLER",17,column-5) :
                            view_name[(28-column)*8 +: 8];
                    foreground = s_valid[player] ? C_CYAN : C_DIM;
                end
                8: begin
                    if (column >= 1 && column < 17)
                        character = view_profile[(16-column)*8 +: 8];
                    if (column >= 20) begin
                        if (s_switch[player] && !s_source_usb[player])
                            character = text_char("SWITCH PENDING",14,column-20);
                        else if (s_firmware_hold) character = text_char("FIRMWARE PAUSE",14,column-20);
                        else if (s_source_snac[player] && !s_snac_configuration_ok)
                            character = text_char("ADAPTER ERROR",13,column-20);
                        else if (s_source_snac[player] && !s_snac_supported[player])
                            character = text_char("PORT NOT WIRED",14,column-20);
                        else if (!s_enabled[player]) character = text_char("DISABLED",8,column-20);
                        else if (s_source_usb[player] && s_usb_osd_paused[player])
                            character = text_char("SUSPEND (OSD)",13,column-20);
                        else if (s_source_usb[player] && s_valid[player])
                            character = text_char("STATE OBSERVED",14,column-20);
                        else if (s_source_snac[player] && s_valid[player])
                            character = text_char(s_snac_presence[player] ?
                                "VALID SAMPLES" : "SAMPLING ONLY",13,column-20);
                        else if (s_valid[player]) character = text_char("LIVE REPORTS",12,column-20);
                        else if (s_report_seen[player]) character = text_char("NO VALID REPORT",15,column-20);
                        else character = text_char("WAITING",7,column-20);
                        foreground = s_valid[player] ?
                            ((s_source_snac[player] && !s_snac_presence[player]) ? C_DIM : C_GREEN) :
                            C_ORANGE;
                    end
                end
                9: begin
                    if (s_source_usb[player])
                        character = text_char("DEVICE ID NOT EXPOSED BY MAIN",29,column-1);
                    else if (s_source_snac[player]) begin
                        character = text_char("NATIVE ID: 0X00 / PROTOCOL",26,column-1);
                        if(column==14) character=view_type==0?"-":hex_char(view_type[7:4]);
                        if(column==15) character=view_type==0?"-":hex_char(view_type[3:0]);
                    end else begin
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
                    character=text_char(s_source_snac[player]?"SELECTED     ":s_manual[player]?"GUIDE MANUAL ":"GUIDE AUTO   ",13,column-1);
                    if(column>=14 && column<30) character=view_guide[(29-column)*8 +: 8];
                    if(column==31) character=s_source_snac[player]?"S":s_source_usb[player]?"U":(s_legacy[player]?"L":(s_immediate[player]?"I":"F"));
                    if(column==32) character="/";
                    if(column==33) character=s_source_usb[player]||s_source_snac[player]||s_legacy[player]?"-":(s_extended[player]?"E":"S");
                    foreground=C_DIM;
                end
                20: begin
                    character=text_char(s_source_usb[player]?"GUIDE ":"CABLE ",6,column-1);
                    if(column>=7 && column<31) character=view_cable_name[(30-column)*8 +: 8];
                    foreground=C_DIM;
                end
                21: begin
                    if(s_source_usb[player]) character=text_char("USB HPS MAPPED / NO HID ID",26,column-1);
                    else if(s_source_snac[player]) character=text_char("SNAC / NORMALIZED BUTTONS",25,column-1);
                    else if (auto_help[player]) begin
                        case (view_effective_profile)
                            2: character=text_char("AUTO  TEST A   B01=3.X  B00=4.X",31,column-1);
                            3: character=text_char("AUTO  TEST X   B03=3.X  B02=4.X",31,column-1);
                            5,6: character=text_char("AUTO  TEST C   B07=3.X  B06=4.X",31,column-1);
                            15: character=text_char("AUTO  TEST VI  B03=3.X  B07=4.X",31,column-1);
                            32: character=text_char("AUTO  TEST SEL B04=3.X  B05=4.X",31,column-1);
                            13,29: character=text_char("AUTO  TRIGGER CLICKS NEED MAP 4.X",33,column-1);
                            16: character=text_char("AUTO  A B C D NEED MAP 3.X",26,column-1);
                            21: character=text_char("AUTO  STICK AXES NEED MAP 3.X",29,column-1);
                            30: character=text_char("AUTO  HOME NEEDS MAP 4.X",24,column-1);
                            36: character=text_char("AUTO  SET MAP FOR STICK X/Y",27,column-1);
                            default: character=text_char("RAW   SELECT 4.X FOR LABELS",27,column-1);
                        endcase
                    end else if (view_firmware_map==0)
                        character = view_mapping_known ?
                            text_char("LLAPI / AUTO / COMMON LABELS",28,column-1) :
                            text_char("LLAPI / AUTO / RAW",18,column-1);
                    else if (view_firmware_map==3)
                        character=text_char("LLAPI / RAW BUTTON MAP",22,column-1);
                    else begin
                        character=text_char(s_llapi_gpa?"GPA ADV  / MAP FW? / RAW":"BLISSTER / MAP FW? / RAW",24,column-1);
                        if(column==18) character=view_firmware_map==1?"3":"4";
                        if(column>=22) character=text_char(s_mapping_known[player]?"LABELS":"RAW   ",6,column-22);
                    end
                    foreground=auto_help[player]?C_ORANGE:s_mapping_known[player]?C_CYAN:C_DIM;
                end
                22: begin
                    character = text_char(s_source_snac[player]?"NORM BIT0X":s_source_usb[player]?"HPS BIT 0X":"BUTTONS 0X",10,column-1);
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
                        axis_unavailable=(s_source_usb[player] && axis_index==8) ||
                            (s_source_snac[player] && view_axis_labels[axis_index*32 +:32]=="----");
                        if (!row[0]) begin
                            if (index < 4) character = view_axis_labels[axis_index*32+(3-index)*8 +: 8];
                            if (index == 4) character = hex_char(axis_value[7:4]);
                            if (index == 5) character = hex_char(axis_value[3:0]);
                            if (index == 6) character = ">";
                            if (index == 7) character = hex_char(adjusted_value[7:4]);
                            if (index == 8) character = hex_char(adjusted_value[3:0]);
                            if(axis_unavailable && index>=4 && index<=8) character="-";
                            foreground = s_valid[player] ? C_TEXT : C_DIM;
                        end else begin
                            if(index==0) character=s_range_valid[player]?hex_char(minimum_value[7:4]):"-";
                            if(index==1) character=s_range_valid[player]?hex_char(minimum_value[3:0]):"-";
                            if(index==2) character="-";
                            if(index==3) character=s_range_valid[player]?hex_char(maximum_value[7:4]):"-";
                            if(index==4) character=s_range_valid[player]?hex_char(maximum_value[3:0]):"-";
                            foreground=C_DIM;
                            if(axis_unavailable && index<5) character="-";
                            if((vcount&7)<3 && index>=6 && index<10 && !axis_unavailable) begin
                                // Raw min/max plus a 32-pixel displayed-value bar.
                                background=C_EDGE;
                                if ((((index-6)*8)+(x&7))*8 < adjusted_value)
                                    background=s_valid[player]?C_CYAN:C_DIM;
                            end
                        end
                    end
                end
                35: begin label = s_source_usb[player]?"STATE CHANGES":s_source_snac[player]?"SAMPLES      ":"REPORTS      "; label_length=13; metric=3; end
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
                            3: character = text_char(s_source_snac[player]?"UNSUPPORTED ID  ":"RECEIVE WATCHDOG",16,column-7);
                            default: character = text_char("UNKNOWN",7,column-7);
                        endcase
                    end
                    foreground = s_fault_seen[player] ? C_ORANGE : C_DIM;
                    if(s_source_usb[player]) character=text_char("CHANGES ARE NOT HID REPORTS",27,column-1);
                end
                41: begin
                    if(s_source_usb[player]) character=text_char("PRESENCE / HOTPLUG: UNKNOWN",27,column-1);
                    else if(s_source_snac[player]) character=text_char(s_snac_presence[player]?
                        "NATIVE RESPONSE CONFIRMED  ":"PHYSICAL PRESENCE UNKNOWN  ",26,column-1);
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
                    else if(s_source_snac[player]) begin
                        character=text_char("NATIVE ",7,column-1);
                        if(column>=8 && column<24) begin
                            index=column-8;
                            character=hex_char(view_snac_native[(index>>1)*8+(index[0]?0:4) +: 4]);
                        end
                    end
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
                        if (s_source_snac[player]) character=text_char("UNAVAILABLE",11,column-10);
                        else if (s_rumble_stop[player]) character=text_char("STOP REQUEST",12,column-10);
                        else if (s_rumble_active[player]) character=text_char("TEST ACTIVE",11,column-10);
                        else if (s_rumble_busy[player]) character=text_char("COMMAND BUSY",12,column-10);
                        else if (s_firmware_hold) character=text_char("FIRMWARE PAUSE",14,column-10);
                        else character=text_char("READY / OSD CONTROL",19,column-10);
                    end
                    foreground = C_PINK;
                end
                50: begin
                    if(s_source_snac[player]) character=text_char("INPUT READER / NO MOTOR COMMANDS",32,column-1);
                    else if(s_source_usb[player]) character=text_char("USB MAIN / 250MS / LEVEL 00",27,column-1);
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
                    else character = view_decimal_char;
                end
                foreground = (metric==4 && s_fault_seen[player]) ? C_ORANGE : C_TEXT;
            end
            if (s_auto_rumble_notice_active[player] && !s_source_usb[player] && !s_source_snac[player] && !s_firmware_hold) begin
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

            // A live known/selected controller keeps its body even without a
            // verified firmware map. Unknown live identities and an explicit
            // RAW guide retain the grid. LLAPI without a current valid report
            // shows an invitation instead of the previous body or RAW grid.
            if (vcount >= 88 && vcount < 160) begin
                y = (vcount-88) + ((vcount-88)>>2);
                if (awaiting_controller[player] && vcount<152) begin
                    character=" ";background=C_PANEL;foreground=C_DIM;
                    if(row==13) character=text_char("INSERT CONTROLLER",17,column-10);
                    if(row==15) character=text_char("WAITING FOR LLAPI REPORT",24,column-7);
                end else if (view_art_id==0) begin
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
                end
                // All 32 transported bits also have a visible lamp inside the
                // drawing area, including optional/unknown controls above bit15.
                if (y>=82 && y<88 && x>=8 && x<264) begin
                    bit_index=(x-8)>>3;
                    if (((x-8)&7)<6)
                        background=s_valid[player]&&view_buttons[bit_index]?C_CYAN:C_EDGE;
                end
                if(row==19 && column>=34) begin
                    character=text_char(s_source_snac[player]?"NRM":"RAW",3,column-34); foreground=C_DIM;
                end
            end
        end
        // Alternative views use the same frame snapshot and physical input data.
        // Leave the common title, connection status, unavailable panels and
        // protected firmware footer to the original renderer.
        if (classic_view && vcount>=88 && vcount<424 && x>=0 && x<304) begin
            character=" "; background=C_PANEL; foreground=C_TEXT;
            font_row=vcount[2:0];
            if(x==0 || x==303 || vcount==423) background=C_EDGE;
            if(awaiting_controller[player] && row==19)
                character=text_char("INSERT CONTROLLER",17,column-10);
            if(awaiting_controller[player] && row==21)
                character=text_char("WAITING FOR LLAPI REPORT",24,column-7);
            if(view_art_id==0 && !awaiting_controller[player] && row==19)
                character=text_char("RAW INPUT / NO DIAGRAM",22,column-8);
            if(row==29) begin
                character=text_char("LIVE BUTTONS / ALL 32 BITS",26,column-1);
                foreground=C_CYAN;
            end
            if(row==30) begin
                if(s_source_usb[player]) character=text_char("USB LOGICAL INPUTS / NO HID ID",30,column-1);
                else if(s_source_snac[player]) character=text_char("SNAC / SELECTED PROTOCOL",24,column-1);
                else if(auto_help[player]) begin
                    character=text_char("MAP AMBIGUOUS / F12 SETTINGS",28,column-1);
                    foreground=C_ORANGE;
                end else character=text_char("RELEASE TO CLEAR HIGHLIGHTS",27,column-1);
            end
            if(row>=32 && row<40 && column>=3 && column<35) begin
                bit_index=((row-32)>>1)*8+((column-3)>>2);
                index=(column-3)&3;
                background=view_buttons[bit_index] && s_valid[player] ? C_CYAN:C_EDGE;
                foreground=view_buttons[bit_index] && s_valid[player] ? C_BG:C_TEXT;
                if(row[0] && vcount[2:0]>=5) background=C_PANEL;
                if(index==3) background=C_PANEL;
                if(!row[0] && index<3)
                    character=view_button_labels[bit_index*24+(2-index)*8 +: 8];
            end
            if(row==43) begin
                character=text_char("STICKS MOVE WITH LIVE AXES",26,column-1);
                foreground=C_DIM;
            end
            if(row==46) begin
                character=text_char("F12 > DISPLAY MODE",18,column-1);
                foreground=C_CYAN;
            end
            if(row==48) character=text_char("DIAGNOSTIC: RAW DATA / ERRORS",29,column-1);
            if(row==49) character=text_char("PERFORMANCE: INTERVALS / TURBO",30,column-1);
        end
        if (performance_view && !s_performance_analog && row>=27 && row<=52 && x>=0 && x<304) begin
            character=" "; background=C_PANEL; foreground=C_TEXT;
            if(x==0 || x==303 || vcount==423) background=C_EDGE;
            metric=-1; label=0; label_length=0;
            case(row)
                27: begin
                    character=text_char(s_source_usb[player]?"HPS CHANGE INTERVALS":"TRANSPORT INTERVALS ",20,column-1);
                    foreground=C_CYAN;
                end
                29: begin label="MIN GAP US"; label_length=10; metric=13; end
                31: begin label="MEAN GAP US"; label_length=11; metric=14; end
                33: begin label="MAX GAP US"; label_length=10; metric=15; end
                35: begin label="SPREAD US"; label_length=9; metric=16; end
                37: begin
                    character=text_char(s_performance_ready[player]?"16 INTERVAL WINDOW READY":"WAITING FOR 16 INTERVALS",24,column-1);
                    foreground=s_performance_ready[player]?C_GREEN:C_ORANGE;
                end
                38: begin
                    character=text_char("BARS: 0 TO 2048 US",18,column-1);
                    foreground=C_DIM;
                end
                40: begin
                    character=text_char("TURBO / RAW PRESS MONITOR",25,column-1);
                    foreground=C_CYAN;
                end
                41: begin
                    character=text_char("SELECTED RAW BIT 0X00",21,column-1);
                    if(column==20) character=hex_char({3'd0,view_auto_button[4]});
                    if(column==21) character=hex_char(view_auto_button[3:0]);
                end
                43: begin label="REPEAT HZ"; label_length=9; metric=22; end
                45: begin label="MEAN PRESS US"; label_length=13; metric=21; end
                47: begin label="GEN. PULSES"; label_length=11; metric=9; end
                49: begin
                    character=text_char(!s_repeat_ready[player]?"WAITING FOR 4 PRESS GAPS  ":s_repeat_regular[player]?"REGULAR REPEAT, NOT PROOF":"IRREGULAR REPEAT         ",25,column-1);
                    foreground=s_repeat_ready[player]&&s_repeat_regular[player]?C_GREEN:C_ORANGE;
                end
                51: begin
                    character=text_char(s_source_usb[player]?"NOT USB HID POLLING     ":"NOT BUTTON-TO-SCREEN LAG",24,column-1);
                    foreground=C_DIM;
                end
                default: begin end
            endcase
            if(metric>=0) begin
                character=text_char(label,label_length,column-1);
                if(column>=17 && column<27) begin
                    if((metric>=13 && metric<=16 && !s_performance_ready[player]) ||
                        (metric>=21 && !s_repeat_ready[player]) ||
                        (metric==11 && !s_input_interval_valid[player])) character="-";
                    else character=view_decimal_char;
                end
            end
            // Four bounded bars; 8 microseconds per pixel, saturated at 2048.
            // No divider or history RAM added to the pixel path.
            if(row>=30 && row<=36 && !row[0] && x>=16 && x<272 && vcount[2:0]<3) begin
                background=C_EDGE;
                index=13+((row-30)>>1);
                if(s_performance_ready[player] &&
                    ((x-16)<<3)<metrics[player*METRICS+index]) background=C_CYAN;
            end
        end


        if (performance_view && s_performance_analog && row>=27 && row<=52 && x>=0 && x<304) begin
            character=" "; background=C_PANEL;foreground=C_TEXT;
            if(x==0 || x==303 || vcount==423)background=C_EDGE;
            metric=-1;label=0;label_length=0;
            case(row)
                27:begin
                    character=text_char(s_stick_right[player]?"RIGHT STICK / RAW AXES":"LEFT STICK / RAW AXES ",22,column-1);
                    foreground=C_CYAN;
                end
                29:begin
                    case(player ? s_stick_state[1] : s_stick_state[0])
                        0:character=text_char("START: KNOWN STICK / F12",24,column-1);
                        1:character=text_char("WAITING FOR VALID AXES",22,column-1);
                        2:character=text_char("HOLD STILL / CENTER WINDOW",26,column-1);
                        3:character=text_char("ROTATE FULL OUTER GATE",22,column-1);
                    endcase
                    foreground=C_ORANGE;
                end
                31:begin label="CENTER MAX DX";label_length=13;metric=17;end
                33:begin label="CENTER MAX DY";label_length=13;metric=18;end
                35:begin character=text_char("SWEEP / 8 OUTER SECTORS",23,column-1);foreground=C_CYAN;end
                36,37:begin
                    if(column>=3 && column<35)begin
                        index=(column-3)&3;
                        bit_index=(column-3)>>2;
                        background=((player?s_stick_sectors[1]:s_stick_sectors[0]) & (8'b1<<bit_index))!=0?C_CYAN:C_EDGE;
                        foreground=background==C_CYAN?C_BG:C_TEXT;
                        if(index==3 || vcount[2:0]==7)background=C_PANEL;
                        if(row==36 && index==1)character=8'd48+bit_index;
                    end
                end
                39:begin label="MIN PEAK R2 ";label_length=12;metric=19;end
                41:begin label="MAX PEAK R2 ";label_length=12;metric=20;end
                43:character=text_char("R2 = DX*DX + DY*DY ",19,column-1);
                45:character=text_char("CENTER: 512MS / NO MOVEMENT",27,column-1);
                47:character=text_char("8 SECTORS IS COVERAGE, NOT PASS",31,column-1);
                49:character=text_char("GATES DIFFER BY CONTROLLER",26,column-1);
                51:begin
                    character=text_char(s_source_usb[player]?"USB LOGICAL AXES / NO HID ID":"RAW OBSERVATION / NO FILTER ",28,column-1);
                    foreground=C_DIM;
                end
                default:begin end
            endcase
            if(metric>=0)begin
                character=text_char(label,label_length,column-1);
                if(column>=17 && column<27)begin
                    if((metric<=18 && (player?s_stick_state[1]:s_stick_state[0])<2) ||
                        (metric>=19 && !(|(player?s_stick_sectors[1]:s_stick_sectors[0]))))character="-";
                    else character=view_decimal_char;
                end
            end
        end
        if (x>=0 && x<304 && s_valid[player] && !s_source_usb[player] &&
            !s_source_snac[player] && !s_firmware_hold &&
            (classic_view ? row==30 : row==21)) begin
            case(player ? s_smart_map[1] : s_smart_map[0])
                1: begin character=text_char("SMART MAP: RELEASE ALL BUTTONS",30,column-1);foreground=C_ORANGE;end
                2: begin
                    case(view_effective_profile)
                        2: character=text_char("PRESS A ONLY AND HOLD",21,column-1);
                        3: character=text_char("PRESS X ONLY AND HOLD",21,column-1);
                        5,6: character=text_char("PRESS C ONLY AND HOLD",21,column-1);
                        15: character=text_char("PRESS VI ONLY AND HOLD",22,column-1);
                        32: character=text_char("PRESS SELECT ONLY AND HOLD",26,column-1);
                        default: character=" ";
                    endcase
                    foreground=C_ORANGE;
                end
                3: begin character=text_char("RELEASE TO CONFIRM OBSERVATION",30,column-1);foreground=C_ORANGE;end
                4: begin character=text_char("SUGGEST MAP 3.X / SET IN F12",28,column-1);foreground=C_GREEN;end
                5: begin character=text_char("SUGGEST MAP 4.X / SET IN F12",28,column-1);foreground=C_GREEN;end
                6: begin character=text_char("NO SINGLE MATCH / RETRY F12",27,column-1);foreground=C_ORANGE;end
                7: begin character=text_char("NO GUIDED TEST FOR THIS PAD",27,column-1);foreground=C_DIM;end
                default: begin end
            endcase
        end
        if (row == 54) begin
            if (|auto_help)
                character=text_char("F12 > CONTROLLER SETTINGS > EDIT PORT > BUTTON MAP    AUTO USES COMMON FIELDS",77,(hcount>>3)-2);
            else character=text_char("F12 / SOURCE, SNAC, GUIDES, CALIBRATION, RUMBLE AND FIRMWARE",60,(hcount>>3)-2);
            foreground=C_CYAN;
        end
        if (row == 56) begin
            character=text_char("LLAPI: REPORTS. SNAC: NATIVE SAMPLES. USB: OBSERVED STATE CHANGES.",66,(hcount>>3)-2);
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

        // An unavailable physical slot is a shaded, quiet panel. Do not leave
        // old measurements or bright controller controls behind after a swap.
        // USB availability is decided upstream and is never dimmed by GPA/SNAC.
        if (s_unavailable[player] && vcount >= 40 && vcount < 424 && x >= 0 && x < 304) begin
            character = " "; foreground = 24'h74818C; background = 24'h101820;
            if (x==0 || x==303 || vcount==40 || vcount==423) background=24'h24313B;
            case (row)
                6,7: begin
                    font_row=(vcount-48)>>1;
                    if(column==1) character="P";
                    if(column==2) character=player?"2":"1";
                    if(column>=5) character=text_char("PORT UNAVAILABLE",16,column-5);
                end
                12: character=text_char(s_source_snac[player] && !s_snac_configuration_ok ?
                    "ADAPTER MISMATCH " : "1 PLAYER ONLY   ",16,column-10);
                15: begin
                    if(s_source_snac[player]) character=text_char("SNAC / SELECTED ADAPTER",23,column-7);
                    else character=text_char("GPA ADVANCED / LEVEL SHIFTER",28,column-4);
                end
                18: character=text_char("THIS PORT IS NOT AVAILABLE",26,column-5);
                20: character=text_char("INPUT AND MOTOR TESTS OFF",25,column-6);
                25: character=text_char("CHANGE SOURCE IN F12",20,column-8);
                27: character=text_char("USB CAN USE THIS SLOT",21,column-8);
                default: ;
            endcase
        end
        if (s_firmware_hold && (s_llapi_gpa || s_user_mode_snac) && row >= 54 && row <= 58) begin
            character=" "; foreground=C_DIM;
            case(row)
                54: begin
                    character=text_char("FIRMWARE: BLISSTER PACKAGE UNAVAILABLE FOR THIS ADAPTER",55,footer_column);
                    foreground=C_ORANGE;
                end
                55: begin
                    if(s_user_mode_snac) character=text_char("SNAC IS A NATIVE INPUT MODE, NOT A BLISSTER FIRMWARE TARGET.",60,footer_column);
                    else character=text_char("GPA ADVANCED REQUIRES ITS OWN FIRMWARE AND PROGRAMMER.",54,footer_column);
                end
                56: character=text_char("SELECT BLISSTER IN LLAPI MODE TO USE THE INCLUDED HELPER.",57,footer_column);
                57: character=text_char("NEW FLASH ACTIONS ARE DISABLED. CANCEL CAN END AN OLD SESSION.",62,footer_column);
                58: character=text_char("TURN FIRMWARE MODE OFF TO RESUME CONTROLLER TESTS.",50,footer_column);
                default: ;
            endcase
        end
        if (row == 59) begin
            character=text_char("CONTROLLER LAB 1.3 DEV / LEGACY + JOSH / 1.2 / 1.3X EXP / SNAC / USB",68,(hcount>>3)-2);
            foreground=C_DIM;
        end
    end

    // Two 50 MHz phases per pixel keep the text mux and glyph lookup separated.
    reg [7:0] glyph_character = 0;
    reg [2:0] glyph_row = 0, glyph_x = 0;
    reg glyph_title = 0;
    reg [23:0] glyph_foreground = 0, glyph_background = 0;
    reg glyph_hsync = 1, glyph_vsync = 1, glyph_de = 0;
    wire [7:0] text_pixels;
    wire [7:0] glyph_pixels = glyph_title ? title_pixels(glyph_character,glyph_row) : text_pixels;
    llapi_test_font font (.character(glyph_character), .row(glyph_row), .pixels(text_pixels));
    always @(posedge clk) begin
        if (!pixel_phase) begin
            glyph_character <= character;
            glyph_row <= font_row;
            glyph_x <= font_x;
            glyph_title <= title_font;
            glyph_foreground <= foreground;
            glyph_background <= background;
            glyph_hsync <= !(hcount >= 656 && hcount < 752);
            glyph_vsync <= !(vcount >= 490 && vcount < 492);
            glyph_de <= hcount < 640 && vcount < 480;
        end else begin
            hsync <= glyph_hsync; vsync <= glyph_vsync; de <= glyph_de;
            if (!glyph_de) {red,green,blue} <= 0;
            else if (art_opaque) {red,green,blue} <= art_color;
            else {red,green,blue} <= glyph_pixels[7-glyph_x] ? glyph_foreground : glyph_background;
        end
    end
endmodule
