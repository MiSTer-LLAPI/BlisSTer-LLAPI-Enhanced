// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
//
// Explicit, host-bounded standard MiSTer rumble request. Main reads this value
// through joystick_N_rumble and drives supported Linux FF_RUMBLE devices when
// its rumble option is enabled. There is no capability or completion response
// to the core: results describe the requested state, never motor movement.
//
// Pass the unmasked Test control to test_request, and use enabled to select the
// USB source. This prevents a held control becoming a new edge on source change.
// The 250 ms default bounds the core's nonzero request, not the physical motor
// if Main stops polling or cannot deliver the zero request.
module llapi_usb_rumble_test #(
    parameter integer CLK_HZ = 50000000,
    parameter integer HOST_TEST_MS = 250,
    parameter integer COUNT_WIDTH = 32
) (
    input wire clk, reset, enabled, clear_stats,
    input wire test_request, stop_request,
    input wire [7:0] large_level, small_level,
    output wire [15:0] rumble,
    output wire busy,
    // 0 idle; 1 requests on; 2 requests off; 3 unavailable; 4 aborted.
    output reg [3:0] result,
    output reg [COUNT_WIDTH-1:0] request_count
);
    localparam integer EFFECT_CYCLES = (CLK_HZ / 1000) * HOST_TEST_MS;
    localparam integer TIMER_WIDTH = EFFECT_CYCLES < 2 ? 1 : $clog2(EFFECT_CYCLES);
    localparam [COUNT_WIDTH-1:0] COUNT_MAX = {COUNT_WIDTH{1'b1}};
    reg active;
    reg old_test;
    reg [15:0] captured_level;
    reg [TIMER_WIDTH-1:0] timer;
    wire test_edge = test_request && !old_test;
    wire accepted_test = enabled && !stop_request && !active && test_edge;

    assign rumble = (!reset && enabled && active && !stop_request) ? captured_level : 16'd0;
    assign busy = !reset && enabled && active;

    // synthesis translate_off
    initial begin
        if (CLK_HZ < 1000 || CLK_HZ % 1000 != 0 || HOST_TEST_MS < 1)
            $fatal(1, "llapi_usb_rumble_test needs whole positive millisecond timing");
        if (COUNT_WIDTH < 1) $fatal(1, "llapi_usb_rumble_test count width must be positive");
    end
    // synthesis translate_on

    always @(posedge clk) begin
        old_test <= test_request;
        if (reset) begin
            active <= 0;
            timer <= 0;
            captured_level <= 0;
            result <= 0;
            request_count <= 0;
            // Holding Test through reset is not a new explicit request.
            old_test <= test_request;
        end else begin
            if (clear_stats) request_count <= 0;
            else if (accepted_test && request_count != COUNT_MAX)
                request_count <= request_count + 1'b1;

            if (!enabled) begin
                if (active) result <= 4;
                else if (test_edge) result <= 3;
                active <= 0;
                timer <= 0;
            end else if (stop_request) begin
                active <= 0;
                timer <= 0;
                result <= 2;
            end else if (active) begin
                if (timer == EFFECT_CYCLES - 1) begin
                    active <= 0;
                    timer <= 0;
                    result <= 2;
                end else timer <= timer + 1'b1;
            end else if (test_edge) begin
                captured_level <= {large_level, small_level};
                active <= 1;
                timer <= 0;
                result <= 1;
            end
        end
    end
endmodule
