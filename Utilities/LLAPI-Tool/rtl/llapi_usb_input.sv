// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
//
// Observe one standard MiSTer hps_io joystick slot without claiming USB HID
// reports, device presence, identity or capability detection. Main sends mapped
// input values, often only when they change; the ABI has no report/plug strobe.
// Registers can update separately, including the two halves of joystick[31:0].
// Therefore each event below means an observed HPS register-state change.
//
// The initial sample establishes state but is not counted as a change. Feed
// state_update to input monitors/calibration and use change_count for the USB
// dashboard. No inactivity timeout can prove a physical disconnect. Disable
// preserves history, invalidates the interval baseline, and resamples on enable
// without treating intervening changes as newly received events.
//
// Normalized analog byte order (low first): LX, LY, LT, RX, RY, RT, paddle,
// spinner delta, 08. Stick bytes are signed two's-complement HPS values shifted
// to an unsigned center of 128. Triggers/paddle remain unsigned; spinner remains
// its raw signed delta, with a separate toggle-event output. The hat byte is a
// neutral placeholder because standard hps_io has no separate HID hat field.
//
// Audited with Template_MiSTer d6324f239f43d3b357ddcd82326e10533e32af6e
// and Main_MiSTer 6e943e565776eef92f198bf2d60fae41c66c1cf7.
module llapi_usb_input #(
    parameter integer CLK_HZ = 50000000,
    parameter integer TIME_WIDTH = 32,
    parameter integer COUNT_WIDTH = 32
) (
    input wire clk, reset, enable, clear_stats,
    input wire [31:0] joystick,
    input wire [15:0] left_analog, right_analog,
    input wire [7:0] left_trigger, right_trigger, paddle,
    input wire [8:0] spinner,
    output wire state_valid,
    // Cached state exists, including while observation is paused by the OSD.
    // This is not a presence flag. It permits explicit center capture from
    // the last observed position without consuming Main's OSD-neutral values.
    output reg state_seen,
    output reg state_update,
    output reg [31:0] buttons,
    output reg [71:0] analog,
    output reg [8:0] spinner_state,
    output reg spinner_update,
    output reg change_event,
    output reg change_seen,
    output reg [COUNT_WIDTH-1:0] change_count,
    output reg [TIME_WIDTH-1:0] age_us,
    output reg interval_valid,
    output reg [TIME_WIDTH-1:0] last_interval_us,
    output reg [TIME_WIDTH-1:0] max_interval_us,
    output wire identity_known,
    output wire presence_known
);
    localparam integer CYCLES_PER_US = CLK_HZ / 1000000;
    localparam integer SUB_WIDTH = CYCLES_PER_US < 2 ? 1 : $clog2(CYCLES_PER_US);
    localparam [TIME_WIDTH-1:0] TIME_MAX = {TIME_WIDTH{1'b1}};
    localparam [COUNT_WIDTH-1:0] COUNT_MAX = {COUNT_WIDTH{1'b1}};
    localparam [71:0] NEUTRAL = 72'h080000008080008080;

    reg sampled;
    reg interval_armed;
    reg [96:0] previous_state;
    reg [SUB_WIDTH-1:0] age_subcycle;
    wire [96:0] current_state = {joystick, left_analog, right_analog,
                                left_trigger, right_trigger, paddle, spinner};
    wire changed = sampled && current_state != previous_state;
    wire age_tick = age_subcycle == CYCLES_PER_US - 1;
    wire [TIME_WIDTH-1:0] elapsed_us =
        (change_seen && age_tick && age_us != TIME_MAX) ? age_us + 1'b1 : age_us;
    wire [71:0] normalized = {
        8'h08, spinner[7:0], paddle, right_trigger,
        (right_analog[15:8] ^ 8'h80), (right_analog[7:0] ^ 8'h80),
        left_trigger, (left_analog[15:8] ^ 8'h80), (left_analog[7:0] ^ 8'h80)
    };

    assign state_valid = !reset && enable && sampled;
    assign identity_known = 1'b0;
    assign presence_known = 1'b0;

    // synthesis translate_off
    initial begin
        if (CLK_HZ < 1000000 || CLK_HZ % 1000000 != 0)
            $fatal(1, "llapi_usb_input CLK_HZ must be an integer multiple of 1 MHz");
        if (TIME_WIDTH < 1 || COUNT_WIDTH < 1)
            $fatal(1, "llapi_usb_input counter widths must be positive");
    end
    // synthesis translate_on

    always @(posedge clk) begin
        state_update <= 0;
        spinner_update <= 0;
        change_event <= 0;
        if (reset) begin
            sampled <= 0;
            state_seen <= 0;
            previous_state <= 0;
            buttons <= 0;
            analog <= NEUTRAL;
            spinner_state <= 0;
            change_seen <= 0;
            change_count <= 0;
            age_us <= 0;
            age_subcycle <= 0;
            interval_armed <= 0;
            interval_valid <= 0;
            last_interval_us <= 0;
            max_interval_us <= 0;
        end else begin
            if (change_seen) begin
                if (age_tick) begin
                    age_subcycle <= 0;
                    age_us <= elapsed_us;
                end else age_subcycle <= age_subcycle + 1'b1;
            end

            if (!enable) begin
                sampled <= 0;
                interval_armed <= 0;
                interval_valid <= 0;
            end else if (!sampled || changed) begin
                sampled <= 1;
                state_seen <= 1;
                previous_state <= current_state;
                buttons <= joystick;
                analog <= normalized;
                spinner_state <= spinner;
                state_update <= 1;
                if (changed) begin
                    change_event <= 1;
                    change_seen <= 1;
                    spinner_update <= spinner[8] != previous_state[8];
                    age_us <= 0;
                    age_subcycle <= 0;
                end
            end

            // Clearing metrics never suppresses a same-cycle live state change.
            if (clear_stats) begin
                change_count <= 0;
                interval_armed <= 0;
                interval_valid <= 0;
                last_interval_us <= 0;
                max_interval_us <= 0;
            end else if (enable && changed) begin
                if (change_count != COUNT_MAX) change_count <= change_count + 1'b1;
                if (interval_armed) begin
                    interval_valid <= 1;
                    last_interval_us <= elapsed_us;
                    if (elapsed_us > max_interval_us) max_interval_us <= elapsed_us;
                end else interval_valid <= 0;
                interval_armed <= 1;
            end
        end
    end
endmodule
