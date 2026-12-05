// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
//
// Bounded request gate for the unmodified Josh N64 Legacy rumble transport.
// That transport emits finite-jolt opcode 1A while its rumble input is high.
// Lowering this gate prevents further requests; it is NOT a physical stop
// command or confirmation that an already accepted jolt has expired.
module llapi_legacy_rumble_test #(
    parameter integer CLK_HZ = 50000000,
    parameter integer HOST_TEST_MS = 250
) (
    input wire clk,
    input wire reset,
    input wire enabled,
    input wire snapshot_valid,
    input wire type_changed,
    input wire test_request,
    input wire stop_request,
    output wire rumble_gate,
    output wire busy,
    // 0 idle; 1 requests enabled; 2 request gate off; 3 unavailable;
    // 4 cancelled on transport/type change. Never "motor stopped".
    output reg [3:0] result = 0
);
    localparam integer EFFECT_CYCLES = (CLK_HZ / 1000) * HOST_TEST_MS;
    localparam integer TIMER_BITS = $clog2(EFFECT_CYCLES + 1);
    reg [TIMER_BITS-1:0] timer = 0;
    reg active = 0, old_test = 0, old_stop = 0;
    wire test_edge = test_request && !old_test;
    wire stop_edge = stop_request && !old_stop;

    assign busy = active;
    assign rumble_gate = active && !reset && enabled && snapshot_valid &&
        !type_changed && !stop_request;

    always @(posedge clk) begin
        old_test <= test_request;
        old_stop <= stop_request;
        if (reset) begin
            active <= 0;
            timer <= 0;
            result <= 0;
            old_test <= test_request;
            old_stop <= stop_request;
        end else if (!enabled || !snapshot_valid || type_changed) begin
            if (active) result <= 4;
            else if (test_edge || stop_edge) result <= 3;
            active <= 0;
            timer <= 0;
        end else if (stop_request) begin
            active <= 0;
            timer <= 0;
            result <= 2;
        end else if (active) begin
            if (timer >= EFFECT_CYCLES - 1) begin
                active <= 0;
                timer <= 0;
                result <= 2;
            end else timer <= timer + 1'b1;
            // Further Test presses do not prolong a running exercise.
        end else if (test_edge) begin
            active <= 1;
            timer <= 0;
            result <= 1;
        end
    end
endmodule
