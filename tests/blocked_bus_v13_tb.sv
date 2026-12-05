// SPDX-License-Identifier: MIT
// External-pin regression: no force/deposit on driver state. CASE selects the
// outgoing frame that sees an occupied DATA line. Adapter parser reset after
// an interrupted parameter write is explicit; physical recovery is unproven.
`timescale 1ns/1ps
module blocked_bus_v13_tb #(
    parameter integer CASE = 1,
    parameter bit IMMEDIATE = 0,
    parameter bit BASELINE = 0,
    parameter bit SHORT_STALL = 0,
    parameter bit LATCH_STALL = 0
);
    reg clk = 0, enable = 0, submit = 0;
    reg remote_latch = 1, remote_data = 1;
    reg [7:0] opcode = 8'h02;
    wire host_latch, host_data, valid, update, ready, done, fault;
    wire [7:0] kind, error;
    wire [31:0] buttons;
    wire [71:0] analog_data;
    wire [1:0] reason, last_reason;
    wire [103:0] reply;
    wire [3:0] reply_length;
    integer updates = 0, faults = 0, completions = 0, frames = 0;
    integer blocked_frames = 0;
    reg monitor_block = 0;
    always #10 clk = ~clk;
`ifdef V13_BASELINE
    LLAPI_Enhanced #(
`else
    LLAPI_Enhanced_v13 #(
`endif
        .AUTO_MODES(CASE == 3), .COMMAND_INTERFACE(1),
        .IMMEDIATE_REPOLL(IMMEDIATE)
    ) dut (
        .CLK_50M(clk), .ENABLE(enable), .LLAPI_SYNC(1'b0),
        .IO_LATCH_IN(host_latch & remote_latch),
        .IO_DATA_IN(host_data & remote_data),
        .IO_LATCH_OUT(host_latch), .IO_DATA_OUT(host_data),
        .STATUS_VALID(valid), .STATUS_UPDATE(update),
        .LLAPI_TYPE(kind), .LLAPI_BUTTONS(buttons), .LLAPI_ANALOG(analog_data),
        .CMD_VALID(submit), .CMD_READY(ready), .CMD_OPCODE(opcode),
        .CMD_PAYLOAD(16'h3412), .CMD_RAW(1'b0), .CMD_TX_LENGTH(5'd0),
        .CMD_RX_LENGTH(4'd0), .CMD_TX_DATA(192'd0),
        .CMD_DONE(done), .CMD_ERROR(error), .CMD_REPLY(reply),
        .CMD_REPLY_LENGTH(reply_length), .LINK_FAULT(fault),
        .FAULT_REASON(reason), .LAST_FAULT_REASON(last_reason)
    );
    always @(posedge update) updates++;
    always @(posedge fault) faults++;
    always @(posedge done) completions++;
    always @(negedge host_latch) begin
        frames++;
        if (monitor_block) begin
            blocked_frames++;
            if (BASELINE) begin
                $display("PASS v1.2 reproduces blocked-bus transmission CASE=%0d IMMEDIATE=%0d", CASE, IMMEDIATE);
                $finish;
            end
            $fatal(1, "transmission without continuous released bus CASE=%0d IMMEDIATE=%0d", CASE, IMMEDIATE);
        end
    end
    task automatic ticks(input integer n);
        repeat (n) @(negedge clk);
    endtask
    task automatic expect_frame(input [7:0] expected);
        reg [7:0] decoded;
        @(negedge host_latch);
        ticks(251);
        for (int i = 0; i < 8; i++) begin
            decoded[i] = ~host_data;
            if (i < 7) ticks(224);
        end
        if (decoded !== expected) $fatal(1, "expected frame %h, got %h", expected, decoded);
        @(posedge host_latch);
    endtask
    task automatic remote_reply(input [103:0] payload, input integer bytes);
        ticks(600);
        remote_latch = 0; remote_data = 1; ticks(100);
        for (int n = 0; n < bytes; n++) begin
            for (int i = 0; i < 8; i++) begin
                remote_data = 1; ticks(109);
                remote_data = ~payload[n*8+i]; ticks(115);
            end
            remote_data = 1; ticks(49); remote_data = 0; ticks(50);
        end
        remote_latch = 1; remote_data = 1;
    endtask
    task automatic answer_poll;
        expect_frame(8'h00); ticks(152);
        remote_latch = 0; remote_data = 0; ticks(200);
        remote_latch = 1; remote_data = 1;
    endtask
    task automatic answer_status;
        expect_frame(8'h01);
        remote_reply(104'h0800008080808080800000011b, 13);
        @(posedge update); @(negedge clk);
        if (!valid || kind !== 8'h1b || buttons !== 32'd1 ||
            analog_data !== 72'h080000808080808080)
            $fatal(1, "incoherent status after recovery");
    endtask
    task automatic occupy_bus(input bit occupied);
        if (LATCH_STALL) remote_latch = !occupied;
        else remote_data = !occupied;
    endtask
    task automatic block_data;
        occupy_bus(1);
        monitor_block = 1;
    endtask
    task automatic request(input [7:0] command, input bit block_at_accept);
        wait (ready);
        @(negedge clk);
        opcode = command;
        submit = 1;
        // READY was observed with the lines released. DATA becomes occupied
        // at the request edge, before the next outgoing frame takes the bus.
        if (block_at_accept) block_data;
        ticks(1);
        submit = 0;
    endtask

    initial begin
        ticks(5);
        if (CASE == 0) block_data;
        enable = 1;
        if (CASE != 0) begin
            if (CASE == 2) begin
                answer_poll;
                // Poll ACK releases LATCH but DATA stays occupied before Status.
                block_data;
            end else begin
                answer_poll;
                answer_status;
                if (CASE == 1 || CASE == 3) block_data;
                else if (CASE == 4) request(8'h02, 1);
                else if (CASE == 5) begin
                    request(8'h1c, 0);
                    expect_frame(8'h1c);
                    block_data;
                end else $fatal(1, "unsupported CASE");
            end
        end

        if (SHORT_STALL) begin
            // Several high bursts longer than a sampling edge but shorter
            // than the existing 3 us settling requirement must not accumulate.
            ticks(700);
            repeat (5) begin
                occupy_bus(0); ticks(100);
                occupy_bus(1); ticks(100);
            end
            occupy_bus(0);
            // Neither line has been continuously high for 3 us yet.
            ticks(140);
            if (faults || completions || blocked_frames) $fatal(1, "short stall changed completion/fault state");
            monitor_block = 0;
            if (CASE == 1 || CASE == 0) begin answer_poll; answer_status; end
            else if (CASE == 2) answer_status;
            else if (CASE == 3) begin
                expect_frame(8'h21); remote_reply(104'd0, 1);
                answer_poll; answer_status;
            end else if (CASE == 4) begin
                expect_frame(8'h02); remote_reply(104'h0c0b0a09080706050403020101, 13);
                @(posedge done); @(negedge clk);
                if (error || reply_length != 13) $fatal(1, "short command stall lost reply");
            end else begin
                expect_frame(8'h12); expect_frame(8'h34);
                @(posedge done); @(negedge clk);
                if (error) $fatal(1, "short payload stall failed");
            end
            if (faults) $fatal(1, "short bus interruption raised a fault");
            $display("PASS v1.3 continuous idle and short-stall recovery CASE=%0d IMMEDIATE=%0d LATCH=%0d", CASE, IMMEDIATE, LATCH_STALL);
            $finish;
        end

        @(posedge fault); @(negedge clk);
        if (BASELINE) $fatal(1, "baseline did not reproduce a transmission");
        if (reason != 1 || valid || kind || buttons || !host_latch || !host_data ||
            analog_data !== 72'h080000808080808080)
            $fatal(1, "blocked bus did not neutralize and release the port");
        if (CASE == 4 || CASE == 5) begin
            if (completions != 1 || !done || error !== 8'he0 || reply || reply_length)
                $fatal(1, "accepted request did not complete exactly once with E0");
        end else if (completions) $fatal(1, "unsolicited command completion");
        // A prolonged fault emits one event and never retransmits while occupied.
        ticks(60000);
        if (faults != 1 || fault || !host_latch || !host_data || last_reason != 1)
            $fatal(1, "quarantine repeated a fault or drove the bus");
        // Short idle bursts must not escape quarantine either.
        repeat (5) begin
            occupy_bus(0); ticks(100);
            occupy_bus(1); ticks(100);
        end
        occupy_bus(0);
        ticks(140);
        monitor_block = 0;
        // The modeled adapter discards any interrupted payload parser here.
        // The host must next issue a fresh Poll, never replay a command/parameter.
        answer_poll;
        answer_status;
        if (CASE == 3) begin expect_frame(8'h21); remote_reply(104'd0, 1); end
        if (faults != 1 || blocked_frames ||
            completions != ((CASE == 4 || CASE == 5) ? 1 : 0))
            $fatal(1, "fault count or command replay after recovery");
        $display("PASS v1.3 blocked-bus timeout, quarantine and fresh-report recovery CASE=%0d IMMEDIATE=%0d LATCH=%0d", CASE, IMMEDIATE, LATCH_STALL);
        $finish;
    end
    initial begin #60000000; $fatal(1, "blocked-bus test timed out CASE=%0d IMMEDIATE=%0d", CASE, IMMEDIATE); end
endmodule
