// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
//
// Explicit, bounded rumble exercise for LLAPI Test. All ports are synchronous
// to clk and connect to one Enhanced 1.2 typed command interface. This module
// never claims that a motor executed a write-only firmware command.
//
// A test captures {level_raw,duration_raw}, sends parameters (1C), starts the
// constant effect (11), then requests constant and sine stop (12,18). The
// effect window is bounded by HOST_TEST_MS in the host, independently of the
// firmware's undocumented duration units. Failure/loss can prevent delivery
// of the stop: result describes transport only, not a physical motor timeout.
//
// Stop takes priority but never interrupts an accepted multi-byte command.
// Transport loss, a type change or a driver error drops all queued intent;
// nothing is replayed automatically on reconnection. Keep transport_enabled
// high while quiescing a healthy link if stop delivery is wanted before a
// planned mode change. Legacy mode must keep allow_start low.
module llapi_rumble_test #(
    parameter integer CLK_HZ = 50000000,
    parameter integer HOST_TEST_MS = 250,
    parameter integer COMMAND_TIMEOUT_MS = 100
) (
    input wire clk,
    input wire reset,
    input wire allow_start,
    input wire transport_enabled,
    input wire snapshot_valid,
    input wire type_changed,
    input wire test_request,
    input wire stop_request,
    input wire [7:0] duration_raw,
    input wire [7:0] level_raw,
    input wire cmd_ready,
    input wire cmd_done,
    input wire [7:0] cmd_error,
    output wire cmd_valid,
    output reg [7:0] cmd_opcode,
    output wire [15:0] cmd_payload,
    output wire busy,
    output reg test_active = 0,
    output wire stop_pending,
    output reg [7:0] last_error = 0,
    // 0 idle; 1 in progress; 2 all requested writes sent; 3 unavailable;
    // 4 cancelled on transport/type change; 5 driver error; 6 host timeout.
    output reg [3:0] result = 0
);
    localparam integer EFFECT_CYCLES = (CLK_HZ / 1000) * HOST_TEST_MS;
    localparam integer COMMAND_CYCLES = (CLK_HZ / 1000) * COMMAND_TIMEOUT_MS;
    localparam integer EFFECT_BITS = $clog2(EFFECT_CYCLES + 1);
    localparam integer COMMAND_BITS = $clog2(COMMAND_CYCLES + 1);
    localparam [3:0] IDLE = 0, PARAM_SEND = 1, PARAM_WAIT = 2,
        START_SEND = 3, START_WAIT = 4, EFFECT = 5,
        CONST_STOP_SEND = 6, CONST_STOP_WAIT = 7,
        SINE_STOP_SEND = 8, SINE_STOP_WAIT = 9;

    reg [3:0] state = IDLE;
    reg [15:0] parameters = 0;
    reg [EFFECT_BITS-1:0] effect_timer = 0;
    reg [COMMAND_BITS-1:0] command_timer = 0;
    reg stop_latched = 0;
    reg old_test = 0, old_stop = 0;
    wire test_edge = test_request && !old_test;
    wire stop_edge = stop_request && !old_stop;
    wire send_state = state == PARAM_SEND || state == START_SEND ||
        state == CONST_STOP_SEND || state == SINE_STOP_SEND;
    wire wait_state = state == PARAM_WAIT || state == START_WAIT ||
        state == CONST_STOP_WAIT || state == SINE_STOP_WAIT;
    wire stopping = state == CONST_STOP_SEND || state == CONST_STOP_WAIT ||
        state == SINE_STOP_SEND || state == SINE_STOP_WAIT;
    wire connected = transport_enabled && snapshot_valid && !type_changed;

    assign busy = state != IDLE;
    assign stop_pending = stop_latched || stopping;
    assign cmd_payload = parameters;
    // Suppress a not-yet-accepted start/parameter command on the same clock as
    // Stop/disable; the stop sequence will use a later normal command slot.
    assign cmd_valid = !reset && connected && send_state &&
        (stopping || (allow_start && !stop_latched && !stop_request));

    always @* begin
        case (state)
            PARAM_SEND, PARAM_WAIT: cmd_opcode = 8'h1c;
            START_SEND, START_WAIT: cmd_opcode = 8'h11;
            CONST_STOP_SEND, CONST_STOP_WAIT: cmd_opcode = 8'h12;
            SINE_STOP_SEND, SINE_STOP_WAIT: cmd_opcode = 8'h18;
            default: cmd_opcode = 8'h00;
        endcase
    end

    always @(posedge clk) begin
        old_test <= test_request;
        old_stop <= stop_request;
        if (reset) begin
            state <= IDLE;
            parameters <= 0;
            effect_timer <= 0;
            command_timer <= 0;
            stop_latched <= 0;
            test_active <= 0;
            last_error <= 0;
            result <= 0;
            // A control held through reset is not a new test request.
            old_test <= test_request;
            old_stop <= stop_request;
        end else if (!connected) begin
            if (state != IDLE) result <= 4;
            else if (test_edge || stop_edge) result <= 3;
            state <= IDLE;
            effect_timer <= 0;
            command_timer <= 0;
            stop_latched <= 0;
            test_active <= 0;
        end else begin
            if (state != IDLE && (stop_request || !allow_start))
                stop_latched <= 1;

            // Both the wait for a normal command slot and an accepted command
            // have a bound. Do not retry or append bytes after this timeout.
            if (send_state || wait_state) begin
                if (command_timer < COMMAND_CYCLES - 1)
                    command_timer <= command_timer + 1'b1;
            end else command_timer <= 0;

            if ((send_state || wait_state) && command_timer >= COMMAND_CYCLES - 1) begin
                state <= IDLE;
                command_timer <= 0;
                effect_timer <= 0;
                stop_latched <= 0;
                test_active <= 0;
                result <= 6;
            end else if (wait_state && cmd_done && cmd_error != 0) begin
                state <= IDLE;
                command_timer <= 0;
                effect_timer <= 0;
                stop_latched <= 0;
                test_active <= 0;
                last_error <= cmd_error;
                result <= 5;
            end else case (state)
                IDLE: begin
                    effect_timer <= 0;
                    stop_latched <= 0;
                    test_active <= 0;
                    if (stop_edge) begin
                        last_error <= 0;
                        result <= 1;
                        state <= CONST_STOP_SEND;
                    end else if (test_edge) begin
                        if (allow_start && !stop_request) begin
                            parameters <= {level_raw, duration_raw};
                            last_error <= 0;
                            result <= 1;
                            state <= PARAM_SEND;
                        end else result <= 3;
                    end
                end
                PARAM_SEND, START_SEND: begin
                    if (stop_latched || stop_request || !allow_start) begin
                        state <= CONST_STOP_SEND;
                        command_timer <= 0;
                    end else if (cmd_valid && cmd_ready) begin
                        state <= state == PARAM_SEND ? PARAM_WAIT : START_WAIT;
                        command_timer <= 0;
                    end
                end
                PARAM_WAIT: if (cmd_done) begin
                    state <= (stop_latched || stop_request || !allow_start) ?
                        CONST_STOP_SEND : START_SEND;
                    command_timer <= 0;
                end
                START_WAIT: if (cmd_done) begin
                    test_active <= 1;
                    effect_timer <= 0;
                    state <= (stop_latched || stop_request || !allow_start) ?
                        CONST_STOP_SEND : EFFECT;
                    command_timer <= 0;
                end
                EFFECT: begin
                    if (stop_latched || stop_request || !allow_start ||
                        effect_timer >= EFFECT_CYCLES - 1) begin
                        state <= CONST_STOP_SEND;
                        stop_latched <= 1;
                    end else effect_timer <= effect_timer + 1'b1;
                end
                CONST_STOP_SEND: if (cmd_valid && cmd_ready) begin
                    state <= CONST_STOP_WAIT;
                    command_timer <= 0;
                end
                CONST_STOP_WAIT: if (cmd_done) begin
                    test_active <= 0;
                    state <= SINE_STOP_SEND;
                    command_timer <= 0;
                end
                SINE_STOP_SEND: if (cmd_valid && cmd_ready) begin
                    state <= SINE_STOP_WAIT;
                    command_timer <= 0;
                end
                SINE_STOP_WAIT: if (cmd_done) begin
                    state <= IDLE;
                    test_active <= 0;
                    stop_latched <= 0;
                    result <= 2;
                end
                default: begin
                    state <= IDLE;
                    test_active <= 0;
                    stop_latched <= 0;
                    result <= 4;
                end
            endcase
        end
    end
endmodule
