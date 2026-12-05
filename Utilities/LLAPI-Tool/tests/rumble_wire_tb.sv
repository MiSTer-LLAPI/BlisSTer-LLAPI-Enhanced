// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module rumble_wire_tb;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1, enabled=0, test_request=0, stop_request=0;
    wire host_latch, host_data;
    reg remote_latch=1, remote_data=1;
    wire snapshot_valid, type_changed, status_update;
    wire cmd_ready, cmd_valid, cmd_done;
    wire [7:0] cmd_opcode, cmd_error;
    wire [15:0] cmd_payload;
    wire busy, test_active, stop_pending;
    wire [7:0] last_error;
    wire [3:0] result;
    wire [31:0] buttons;
    wire [71:0] analog_data;

    LLAPI_Enhanced #(.COMMAND_INTERFACE(1),.IMMEDIATE_REPOLL(1),
        .EXTENDED_POLL_ACK(1)) driver (
        .CLK_50M(clk),.ENABLE(enabled),.LLAPI_SYNC(1'b0),
        .IO_LATCH_IN(host_latch & remote_latch),
        .IO_DATA_IN(host_data & remote_data),
        .IO_LATCH_OUT(host_latch),.IO_DATA_OUT(host_data),
        .STATUS_VALID(snapshot_valid),.STATUS_UPDATE(status_update),
        .TYPE_CHANGED(type_changed),.LLAPI_BUTTONS(buttons),.LLAPI_ANALOG(analog_data),
        .CMD_VALID(cmd_valid),.CMD_READY(cmd_ready),.CMD_DONE(cmd_done),
        .CMD_OPCODE(cmd_opcode),.CMD_PAYLOAD(cmd_payload),.CMD_ERROR(cmd_error),
        .CMD_RAW(1'b0),.CMD_TX_LENGTH(5'd0),.CMD_RX_LENGTH(4'd0),.CMD_TX_DATA(192'd0)
    );
    llapi_rumble_test #(.HOST_TEST_MS(2),.COMMAND_TIMEOUT_MS(10)) test_controller (
        .clk(clk),.reset(reset),.allow_start(1'b1),.transport_enabled(enabled),
        .snapshot_valid(snapshot_valid),.type_changed(type_changed),
        .test_request(test_request),.stop_request(stop_request),
        .duration_raw(8'h25),.level_raw(8'ha7),
        .cmd_ready(cmd_ready),.cmd_done(cmd_done),.cmd_error(cmd_error),
        .cmd_valid(cmd_valid),.cmd_opcode(cmd_opcode),.cmd_payload(cmd_payload),
        .busy(busy),.test_active(test_active),.stop_pending(stop_pending),
        .last_error(last_error),.result(result)
    );
    task automatic ticks(input integer n);
        repeat(n) @(negedge clk);
    endtask
    task automatic reply(input [103:0] bytes, input integer count);
        begin
            remote_latch=0;remote_data=1;ticks(100);
            for(integer n=0;n<count;n=n+1) begin
                for(integer b=0;b<8;b=b+1) begin
                    remote_data=1;ticks(109);
                    remote_data=~bytes[n*8+b];ticks(115);
                end
                remote_data=1;ticks(49);remote_data=0;ticks(50);
            end
            remote_latch=1;remote_data=1;
        end
    endtask
    reg [7:0] byte_on_wire;
    integer params_left=0,polls=0,reports=0,mode_reads=0;
    integer params=0,starts=0,constant_stops=0,sine_stops=0;
    integer reports_at_start=0,reports_at_stop=0;
    initial forever begin
        @(negedge host_latch);ticks(251);
        for(integer b=0;b<8;b=b+1) begin
            byte_on_wire[b]=~host_data;
            if(b<7)ticks(224);
        end
        @(posedge host_latch);ticks(600);
        if(params_left != 0) begin
            if(params_left==2 && byte_on_wire!==8'h25)
                $fatal(1,"wire duration/order differs: %h",byte_on_wire);
            if(params_left==1 && byte_on_wire!==8'ha7)
                $fatal(1,"wire level/order differs: %h",byte_on_wire);
            params_left=params_left-1;
        end else case(byte_on_wire)
            8'h00: begin
                polls=polls+1;
                remote_latch=0;remote_data=0;ticks(200);
                remote_latch=1;remote_data=1;
            end
            8'h01: begin
                reports=reports+1;
                reply(104'h0800008080808080800000010b,13);
            end
            8'h21: begin mode_reads=mode_reads+1;reply(104'd0,1);end
            8'h1c: begin params=params+1;params_left=2;end
            8'h11: begin
                starts=starts+1;
                reports_at_start=reports;
                if(params!=1 || starts!=1)$fatal(1,"unexpected/replayed wire start");
            end
            8'h12: begin constant_stops=constant_stops+1;reports_at_stop=reports;end
            8'h18: sine_stops=sine_stops+1;
            default: $fatal(1,"unexpected wire opcode %h",byte_on_wire);
        endcase
    end
    always @(posedge clk) if (status_update) begin
        if (!snapshot_valid || buttons!==32'h00000001 ||
            analog_data!==72'h080000808080808080)
            $fatal(1,"rumble changed the normal coherent input report");
    end
    initial begin
        ticks(5);reset=0;enabled=1;
        wait(reports>=2);wait(snapshot_valid);ticks(5);
        test_request=1;ticks(1);test_request=0;
        wait(result==2);ticks(1000);
        if(params!=1 || starts!=1 || constant_stops!=1 || sine_stops!=1 ||
            params_left!=0 || !snapshot_valid || last_error!=0 || busy)
            $fatal(1,"wrong wire result p=%d start=%d stop=%d/%d err=%h",
                params,starts,constant_stops,sine_stops,last_error);
        if(reports_at_stop<=reports_at_start)
            $fatal(1,"controller polling stalled during rumble effect");
        ticks(50000);
        if(params!=1 || starts!=1 || constant_stops!=1 || sine_stops!=1)
            $fatal(1,"wire sequence replayed without a user request");
        $display("PASS Enhanced rumble real wires: 1C duration/level,11,12,18; reads continue, no replay");
        $finish;
    end
    initial begin #30000000;$fatal(1,"wire rumble test timed out");end
endmodule
