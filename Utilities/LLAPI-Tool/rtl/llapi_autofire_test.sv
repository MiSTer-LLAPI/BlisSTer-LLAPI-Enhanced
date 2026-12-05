// Display-only LLAPI autofire experiment. Copyright 2026 Ricardo Saraiva.
// SPDX-License-Identifier: MIT
//
// This module never sends commands or changes the transport/controller data.
// Counts and intervals describe edges observed in complete input reports, not
// electrical button timing or button-to-screen latency. All signals use clk.
//
// rate_select: 0=5 Hz, 1=10 Hz, 2=15 Hz, 3=20 Hz, 4=30 Hz. Other values stop
// generation. A fractional phase accumulator preserves the exact mean rate.
// Generated output starts high on a fresh accepted press and has 50% duty.
//
// Loss, disable, reconnect, type change, button/mode/rate changes clear the
// generated output and require an observed released report before a fresh
// press can start it. A held first report is a baseline, not a counted press.
// Clear_stats clears history only; it cannot start/stop generation or fabricate
// a raw edge. Statistics clear dominates same-cycle events; reset dominates all.

module llapi_autofire_test #(
    parameter integer CLK_HZ = 50000000,
    parameter integer TIME_WIDTH = 32,
    parameter integer COUNT_WIDTH = 32
) (
    input wire clk,
    input wire reset,
    input wire clear_stats,
    input wire transport_enable,
    input wire snapshot_valid,
    input wire snapshot_update,
    input wire type_changed,
    input wire [31:0] buttons,
    input wire [4:0] button_index,
    input wire hold_mode,
    input wire [2:0] rate_select,

    output reg raw_known,
    output reg raw_pressed,
    output reg armed,
    output reg running,
    output reg generated_pressed,
    output wire [7:0] rate_hz,
    output reg [COUNT_WIDTH-1:0] press_count,
    output reg [COUNT_WIDTH-1:0] release_count,
    output reg [COUNT_WIDTH-1:0] generated_count,
    output reg press_interval_valid,
    output reg [TIME_WIDTH-1:0] last_press_interval_us
);
    localparam integer PHASE_WIDTH = (CLK_HZ < 2) ? 1 : $clog2(CLK_HZ);
    localparam [PHASE_WIDTH:0] PHASE_LIMIT = CLK_HZ;
    localparam integer CYCLES_PER_US = (CLK_HZ < 1000000) ? 1 : CLK_HZ / 1000000;
    localparam integer SUB_WIDTH = (CYCLES_PER_US < 2) ? 1 : $clog2(CYCLES_PER_US);
    localparam [SUB_WIDTH-1:0] LAST_SUBCYCLE = CYCLES_PER_US - 1;
    localparam [TIME_WIDTH-1:0] TIME_MAX = {TIME_WIDTH{1'b1}};
    localparam [COUNT_WIDTH-1:0] COUNT_MAX = {COUNT_WIDTH{1'b1}};

    reg previous_transport_enable;
    reg previous_link_ok;
    reg [4:0] previous_button_index;
    reg previous_hold_mode;
    reg [2:0] previous_rate_select;
    reg [PHASE_WIDTH-1:0] phase;
    reg press_seen;
    reg [TIME_WIDTH-1:0] press_age_us;
    reg [SUB_WIDTH-1:0] press_subcycle;

    wire link_ok = transport_enable && snapshot_valid;
    wire selected_button = buttons[button_index];
    wire configuration_changed =
        (transport_enable != previous_transport_enable) ||
        (button_index != previous_button_index) ||
        (hold_mode != previous_hold_mode) ||
        (rate_select != previous_rate_select);
    wire new_segment = configuration_changed || type_changed || !previous_link_ok;
    wire accepted_report = link_ok && snapshot_update;
    wire comparable_report = accepted_report && raw_known && !new_segment;
    wire press_event = comparable_report && !raw_pressed && selected_button;
    wire release_event = comparable_report && raw_pressed && !selected_button;
    wire stop_generation = !link_ok || new_segment || !hold_mode ||
                           (rate_hz == 0) || release_event;
    wire start_generation = press_event && armed && hold_mode && (rate_hz != 0);
    wire [PHASE_WIDTH:0] phase_sum = {1'b0, phase} + {rate_hz, 1'b0};
    wire phase_wrap = phase_sum >= PHASE_LIMIT;
    wire continue_generation = running && !stop_generation && !start_generation;
    wire generated_rise_event = start_generation ||
        (continue_generation && phase_wrap && !generated_pressed);
    wire press_tick = press_subcycle == LAST_SUBCYCLE;
    wire [TIME_WIDTH-1:0] elapsed_press_us =
        (press_seen && press_tick && press_age_us != TIME_MAX) ?
        press_age_us + 1'b1 : press_age_us;

    assign rate_hz = (rate_select == 3'd0) ? 8'd5 :
                     (rate_select == 3'd1) ? 8'd10 :
                     (rate_select == 3'd2) ? 8'd15 :
                     (rate_select == 3'd3) ? 8'd20 :
                     (rate_select == 3'd4) ? 8'd30 : 8'd0;

    function automatic [COUNT_WIDTH-1:0] increment_count;
        input [COUNT_WIDTH-1:0] value;
        begin
            increment_count = (value == COUNT_MAX) ? value : value + 1'b1;
        end
    endfunction

    // synthesis translate_off
    initial begin
        if (CLK_HZ < 1000000 || (CLK_HZ % 1000000) != 0)
            $fatal(1, "llapi_autofire_test CLK_HZ must be an integer multiple of 1 MHz");
        if (TIME_WIDTH < 1 || COUNT_WIDTH < 1)
            $fatal(1, "llapi_autofire_test counter widths must be positive");
    end
    // synthesis translate_on

    always @(posedge clk) begin
        if (reset) begin
            previous_transport_enable <= 0;
            previous_link_ok <= 0;
            previous_button_index <= button_index;
            previous_hold_mode <= hold_mode;
            previous_rate_select <= rate_select;
            raw_known <= 0;
            raw_pressed <= 0;
            armed <= 0;
            running <= 0;
            generated_pressed <= 0;
            phase <= 0;
            press_count <= 0;
            release_count <= 0;
            generated_count <= 0;
            press_seen <= 0;
            press_age_us <= 0;
            press_subcycle <= 0;
            press_interval_valid <= 0;
            last_press_interval_us <= 0;
        end else begin
            previous_transport_enable <= transport_enable;
            previous_link_ok <= link_ok;
            previous_button_index <= button_index;
            previous_hold_mode <= hold_mode;
            previous_rate_select <= rate_select;

            if (!link_ok || new_segment) begin
                raw_known <= 0;
                raw_pressed <= 0;
                armed <= 0;
            end
            if (accepted_report) begin
                raw_known <= 1;
                raw_pressed <= selected_button;
                // A genuinely observed release arms this connection/config.
                if (!selected_button)
                    armed <= 1;
            end

            if (stop_generation) begin
                running <= 0;
                generated_pressed <= 0;
                phase <= 0;
            end else if (start_generation) begin
                running <= 1;
                generated_pressed <= 1;
                phase <= 0;
            end else if (continue_generation) begin
                if (phase_wrap) begin
                    phase <= phase_sum - PHASE_LIMIT;
                    generated_pressed <= !generated_pressed;
                end else begin
                    phase <= phase_sum[PHASE_WIDTH-1:0];
                end
            end

            if (press_seen) begin
                if (press_tick) begin
                    press_subcycle <= 0;
                    press_age_us <= elapsed_press_us;
                end else begin
                    press_subcycle <= press_subcycle + 1'b1;
                end
            end

            if (!link_ok || new_segment || clear_stats) begin
                press_seen <= 0;
                press_age_us <= 0;
                press_subcycle <= 0;
                press_interval_valid <= 0;
                last_press_interval_us <= 0;
            end else if (press_event) begin
                if (press_seen) begin
                    last_press_interval_us <= elapsed_press_us;
                    press_interval_valid <= 1;
                end
                press_seen <= 1;
                press_age_us <= 0;
                press_subcycle <= 0;
            end

            if (clear_stats) begin
                press_count <= 0;
                release_count <= 0;
                generated_count <= 0;
            end else begin
                if (press_event)
                    press_count <= increment_count(press_count);
                if (release_event)
                    release_count <= increment_count(release_count);
                if (generated_rise_event)
                    generated_count <= increment_count(generated_count);
            end
        end
    end
endmodule
