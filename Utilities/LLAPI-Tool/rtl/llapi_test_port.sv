// SPDX-License-Identifier: MIT
// LLAPI Test: exclusive per-port selection of Josh Legacy, Enhanced 1.2 and
// experimental Enhanced 1.3. The released 1.2 and Legacy sources stay intact.
// Transport implementations keep their wire timing. A requested change first
// lets the rumble controller finish its stop sequence, then releases both pins
// and waits for a quiet bus before resetting/re-enabling the selected profile.
module llapi_test_port #(
    parameter integer CLK_HZ = 50000000,
    parameter integer GUARD_US = 10000,
    parameter integer DRAIN_MS = 300
) (
    input wire clk, reset,
    input wire requested_enable, requested_legacy, requested_v13,
    input wire requested_immediate, requested_extended_ack,
    input wire poll_sync, io_latch_in, io_data_in,
    input wire rumble_busy, legacy_rumble_enable,
    input wire cmd_valid,
    input wire [7:0] cmd_opcode,
    input wire [15:0] cmd_payload,
    output wire io_latch_out, io_data_out,
    output wire transport_enabled, active_legacy, active_v13,
    output wire active_immediate, active_extended_ack,
    output wire switch_pending,
    output reg profile_changed = 0,
    output wire [7:0] controller_type, modes,
    output wire [31:0] buttons,
    output wire [71:0] analog,
    output wire modes_valid, snapshot_valid, snapshot_update,
    output wire link_fault,
    output wire [1:0] fault_reason,
    output wire type_changed,
    output wire [1:0] last_fault_reason,
    output wire legacy_jolt_sent,
    output wire cmd_ready, cmd_done,
    output wire [7:0] cmd_error,
    output wire [103:0] cmd_reply,
    output wire [3:0] cmd_reply_length
);
    localparam integer GUARD_CYCLES = (CLK_HZ / 1000000) * GUARD_US;
    localparam integer DRAIN_CYCLES = (CLK_HZ / 1000) * DRAIN_MS;
    localparam integer TIMER_MAX = GUARD_CYCLES > DRAIN_CYCLES ? GUARD_CYCLES : DRAIN_CYCLES;
    localparam integer TIMER_W = $clog2(TIMER_MAX + 1);
    localparam [1:0] RUN = 0, DRAIN = 1, RELEASE = 2;
    reg [1:0] state = RELEASE;
    reg [TIMER_W-1:0] timer = 0;
    reg [4:0] selected = 0;
    // The guard observes the external, asynchronous open-drain lines. Only
    // synchronized samples may reset its multi-bit stable-idle counter.
    (* async_reg = "true" *) reg [1:0] guard_latch_sync = 2'b00;
    (* async_reg = "true" *) reg [1:0] guard_data_sync = 2'b00;
    always @(posedge clk) begin
        if (reset) begin
            guard_latch_sync <= 0;
            guard_data_sync <= 0;
        end else begin
            guard_latch_sync <= {guard_latch_sync[0], io_latch_in};
            guard_data_sync <= {guard_data_sync[0], io_data_in};
        end
    end
    // Revision is an Enhanced-only choice. Changing it while Legacy runs
    // must not interrupt that driver's reports or rumble requests.
    wire [4:0] requested = {requested_enable, requested_legacy,
                            requested_v13 && !requested_legacy,
                            requested_extended_ack, requested_immediate};
    wire [3:0] index = selected[3] ? 4'd4 :
                       selected[2] ? 4'd5 + {2'b0, selected[1:0]} :
                                     {2'b0, selected[1:0]};
    wire [2:0] command_index = {selected[2], selected[1:0]};
    assign active_legacy = selected[3];
    assign active_v13 = selected[2] && !selected[3];
    assign active_extended_ack = selected[1] && !selected[3];
    assign active_immediate = selected[0] && !selected[3];
    assign transport_enabled = !reset && state != RELEASE && selected[4];
    assign switch_pending = state != RUN || selected != requested;

    // The adapter can finish a delayed response while the old host is disabled.
    // Do not start the new host until both lines have been high for GUARD_US.
    always @(posedge clk) begin
        profile_changed <= 0;
        if (reset) begin
            state <= RELEASE;
            timer <= 0;
            selected <= 0;
        end else case (state)
            RUN: begin
                timer <= 0;
                if (requested != selected) state <= DRAIN;
            end
            DRAIN: begin
                if (!rumble_busy || timer >= DRAIN_CYCLES - 1) begin
                    state <= RELEASE;
                    timer <= 0;
                end else timer <= timer + 1'b1;
            end
            RELEASE: begin
                if (!guard_latch_sync[1] || !guard_data_sync[1]) timer <= 0;
                else if (timer >= GUARD_CYCLES - 1) begin
                    selected <= requested;
                    timer <= 0;
                    state <= RUN;
                    // Suspending a port is not a new measurement profile.
                    // Preserve its history across ordinary enable/OSD changes.
                    profile_changed <= selected[3:0] != requested[3:0];
                end else timer <= timer + 1'b1;
            end
            default: begin state <= RELEASE; timer <= 0; end
        endcase
    end

    wire [8:0] latch_out, data_out, enabled, valid, update, fault, changed, mode_ok;
    wire [7:0] type_bus [0:8];
    wire [7:0] mode_bus [0:8];
    wire [31:0] button_bus [0:8];
    wire [71:0] analog_bus [0:8];
    wire [1:0] reason_bus [0:8];
    wire [1:0] last_reason_bus [0:8];
    wire [7:0] ready_bus, done_bus;
    wire [7:0] error_bus [0:7];
    wire [103:0] reply_bus [0:7];
    wire [3:0] length_bus [0:7];

    genvar i;
    generate for (i = 0; i < 4; i = i + 1) begin : enhanced
        LLAPI_Enhanced #(
            .AUTO_MODES(1), .COMMAND_INTERFACE(1), .ALLOW_MODE_WRITES(0),
            .RAW_COMMANDS(0), .IMMEDIATE_REPOLL(i & 1), .EXTENDED_POLL_ACK((i >> 1) & 1)
        ) transport (
            .CLK_50M(clk), .ENABLE(transport_enabled && index == i),
            .IO_LATCH_IN(io_latch_in), .IO_LATCH_OUT(latch_out[i]),
            .IO_DATA_IN(io_data_in), .IO_DATA_OUT(data_out[i]),
            .LLAPI_SYNC(poll_sync), .LLAPI_EN(enabled[i]),
            .LLAPI_TYPE(type_bus[i]), .LLAPI_MODES(mode_bus[i]),
            .LLAPI_BUTTONS(button_bus[i]), .LLAPI_ANALOG(analog_bus[i]),
            .CMD_VALID(cmd_valid && transport_enabled && index == i),
            .CMD_OPCODE(cmd_opcode), .CMD_PAYLOAD(cmd_payload),
            .CMD_READY(ready_bus[i]), .CMD_DONE(done_bus[i]),
            .CMD_ERROR(error_bus[i]), .CMD_REPLY(reply_bus[i]),
            .CMD_REPLY_LENGTH(length_bus[i]), .MODES_VALID(mode_ok[i]),
            .STATUS_VALID(valid[i]), .STATUS_UPDATE(update[i]), .LINK_FAULT(fault[i]),
            .FAULT_REASON(reason_bus[i]), .TYPE_CHANGED(changed[i]),
            .LAST_FAULT_REASON(last_reason_bus[i]),
            .CMD_RAW(1'b0), .CMD_TX_LENGTH(5'd0), .CMD_RX_LENGTH(4'd0), .CMD_TX_DATA(192'd0)
        );
    end endgenerate

    generate for (i = 0; i < 4; i = i + 1) begin : enhanced_v13
        LLAPI_Enhanced_v13 #(
            .AUTO_MODES(1), .COMMAND_INTERFACE(1), .ALLOW_MODE_WRITES(0),
            .RAW_COMMANDS(0), .IMMEDIATE_REPOLL(i & 1), .EXTENDED_POLL_ACK((i >> 1) & 1)
        ) transport (
            .CLK_50M(clk), .ENABLE(transport_enabled && index == i + 5),
            .IO_LATCH_IN(io_latch_in), .IO_LATCH_OUT(latch_out[i+5]),
            .IO_DATA_IN(io_data_in), .IO_DATA_OUT(data_out[i+5]),
            .LLAPI_SYNC(poll_sync), .LLAPI_EN(enabled[i+5]),
            .LLAPI_TYPE(type_bus[i+5]), .LLAPI_MODES(mode_bus[i+5]),
            .LLAPI_BUTTONS(button_bus[i+5]), .LLAPI_ANALOG(analog_bus[i+5]),
            .CMD_VALID(cmd_valid && transport_enabled && index == i + 5),
            .CMD_OPCODE(cmd_opcode), .CMD_PAYLOAD(cmd_payload),
            .CMD_READY(ready_bus[i+4]), .CMD_DONE(done_bus[i+4]),
            .CMD_ERROR(error_bus[i+4]), .CMD_REPLY(reply_bus[i+4]),
            .CMD_REPLY_LENGTH(length_bus[i+4]), .MODES_VALID(mode_ok[i+5]),
            .STATUS_VALID(valid[i+5]), .STATUS_UPDATE(update[i+5]), .LINK_FAULT(fault[i+5]),
            .FAULT_REASON(reason_bus[i+5]), .TYPE_CHANGED(changed[i+5]),
            .LAST_FAULT_REASON(last_reason_bus[i+5]),
            .CMD_RAW(1'b0), .CMD_TX_LENGTH(5'd0), .CMD_RX_LENGTH(4'd0), .CMD_TX_DATA(192'd0)
        );
    end endgenerate

    wire jolt_event;
    LLAPI_Legacy_Josh_Test legacy (
        .CLK_50M(clk), .ENABLE(transport_enabled && index == 4),
        .RESET_DIAGNOSTIC(reset || state == RELEASE || index != 4),
        .IO_LATCH_IN(io_latch_in), .IO_LATCH_OUT(latch_out[4]),
        .IO_DATA_IN(io_data_in), .IO_DATA_OUT(data_out[4]),
        .LLAPI_SYNC(poll_sync), .LLAPI_EN(enabled[4]),
        .LLAPI_TYPE(type_bus[4]), .LLAPI_MODES(mode_bus[4]),
        .LLAPI_BUTTONS(button_bus[4]), .LLAPI_ANALOG(analog_bus[4]),
        .N64_RUMBLE(legacy_rumble_enable && transport_enabled && index == 4),
        .TEST_STATUS_VALID(valid[4]), .TEST_STATUS_UPDATE(update[4]),
        .TEST_LINK_FAULT(fault[4]), .TEST_FAULT_REASON(reason_bus[4]),
        .TEST_LAST_FAULT_REASON(last_reason_bus[4]), .TEST_TYPE_CHANGED(changed[4]),
        .TEST_JOLT_SENT(jolt_event)
    );
    assign mode_ok[4] = 1'b0; // Legacy does not establish a successful modes query.

    assign io_latch_out = transport_enabled ? latch_out[index] : 1'b1;
    assign io_data_out = transport_enabled ? data_out[index] : 1'b1;
    assign controller_type = transport_enabled ? type_bus[index] : 8'd0;
    assign modes = transport_enabled ? mode_bus[index] : 8'd0;
    assign buttons = transport_enabled ? button_bus[index] : 32'd0;
    assign analog = transport_enabled ? analog_bus[index] : 72'h080000808080808080;
    assign modes_valid = transport_enabled && mode_ok[index];
    assign snapshot_valid = transport_enabled && valid[index];
    assign snapshot_update = transport_enabled && update[index];
    assign link_fault = transport_enabled && fault[index];
    assign fault_reason = transport_enabled ? reason_bus[index] : 2'd0;
    assign type_changed = transport_enabled && changed[index];
    assign last_fault_reason = transport_enabled ? last_reason_bus[index] : 2'd0;
    assign legacy_jolt_sent = transport_enabled && active_legacy && jolt_event;
    assign cmd_ready = transport_enabled && !active_legacy && ready_bus[command_index];
    assign cmd_done = transport_enabled && !active_legacy && done_bus[command_index];
    assign cmd_error = active_legacy ? 8'he1 : error_bus[command_index];
    assign cmd_reply = active_legacy ? 104'd0 : reply_bus[command_index];
    assign cmd_reply_length = active_legacy ? 4'd0 : length_bus[command_index];
endmodule
