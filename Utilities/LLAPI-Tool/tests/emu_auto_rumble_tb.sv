// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Integration of accepted identity reports with the real bounded rumble
// controller. Wire protocol is exercised independently by rumble_wire_tb.
`timescale 1ns/1ps
module emu_auto_rumble_tb;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1;
    wire [6:0] user_out;
    wire [45:0] hps_bus;
    reg [1:0][7:0] injected_type=0;
    reg [1:0] injected_valid=0,injected_update=0;
    integer auto_count0=0,auto_count1=0;
    emu dut (
        .CLK_50M(clk),.RESET(reset),.OSD_STATUS(1'b0),
        .USER_IN(user_out),.USER_OUT(user_out),.HPS_BUS(hps_bus),
        .HDMI_WIDTH(12'd640),.HDMI_HEIGHT(12'd480),
        .CLK_AUDIO(1'b0),.SD_MISO(1'b1),.SD_CD(1'b0),
        .DDRAM_BUSY(1'b0),.DDRAM_DOUT(64'd0),.DDRAM_DOUT_READY(1'b0),
        .UART_CTS(1'b0),.UART_RXD(1'b1),.UART_DSR(1'b0),
        .LFB_FMT(6'd0),.LFB_BASE(32'd0),.LFB_WIDTH(12'd0),
        .LFB_HEIGHT(12'd0),.LFB_STRIDE(14'd0)
    );
    defparam dut.ports[0].transport.GUARD_US=2;
    defparam dut.ports[1].transport.GUARD_US=2;
    defparam dut.snac_bus.GUARD_US=2;
    // Speed the identity policy only. The rumble engine still receives the
    // production parameter bytes and keeps its production host duration.
    defparam dut.ports[0].auto_rumble.CLK_HZ=1000000;
    defparam dut.ports[1].auto_rumble.CLK_HZ=1000000;
    defparam dut.ports[0].auto_rumble.QUALIFY_MS=1;
    defparam dut.ports[1].auto_rumble.QUALIFY_MS=1;
    defparam dut.ports[0].auto_rumble.REARM_MS=2;
    defparam dut.ports[1].auto_rumble.REARM_MS=2;
    task automatic ticks(input integer n);
        repeat(n)@(negedge clk);
    endtask
    // Repeated coherent reports, with no manufactured TYPE_CHANGED pulse.
    // The automatic policy must itself follow accepted wire identities.
    task automatic reports(input integer n);
        repeat(n)begin
            injected_update=injected_valid;ticks(1);
            injected_update=0;ticks(15);
        end
    endtask
    always @(posedge clk)begin
        if(dut.auto_rumble_request[0])auto_count0<=auto_count0+1;
        if(dut.auto_rumble_request[1])auto_count1<=auto_count1+1;
    end
    initial begin
        force dut.controller_type=injected_type;
        force dut.snapshot_valid=injected_valid;
        force dut.snapshot_update=injected_update;
        force dut.type_changed=2'b00;
        ticks(5);reset=0;ticks(500);
        if(dut.port_enabled!==3 || dut.hps_io.status[89]!==0)
            $fatal(1,"automatic LLAPI rumble must default on after transport startup");
        dut.hps_io.status[35:33]=4; // Manual duration60.
        dut.hps_io.status[38:36]=5; // Manual levelA0.
        // A manual PSX guide on an NES report is not detection of a PSX pad.
        dut.hps_io.status[44:39]=10;
        injected_type={8'd65,8'd17};injected_valid=3;reports(90);
        if(auto_count0 || auto_count1 || dut.cmd_valid)
            $fatal(1,"manual guide or PSX digital report incorrectly triggered rumble");

        injected_type={8'd19,8'd115};reports(90);ticks(10);
        if(auto_count0!=1 || auto_count1!=1 || dut.enhanced_busy!==3 ||
           dut.cmd_payload!=={16'h2008,16'h2008} || dut.cmd_opcode!==16'h1c1c ||
           dut.auto_rumble_notice_active!==3 || dut.auto_rumble_notice_kind!==4'b1001)
            $fatal(1,"PSX/N64 detection did not reach independent bounded rumble requests/notice");
        if(dut.hps_io.status[35:33]!==4 || dut.hps_io.status[38:36]!==5 ||
           dut.rumble_duration!==16'h0808 || dut.rumble_level!==16'h2020)
            $fatal(1,"automatic parameters overwrote manual settings or were misreported");
        reports(90);
        if(auto_count0!=1 || auto_count1!=1)
            $fatal(1,"stable reports replayed automatic rumble");

        // Abort the parameter wait by actual report loss; it must not emit
        // commands without a usable native snapshot. Explicit tests retain
        // the user's parameters after automatic detection has been consumed.
        injected_valid=0;ticks(5);
        if(dut.cmd_valid || dut.llapi_rumble_busy)
            $fatal(1,"loss did not stop automatic command intent");
        dut.hps_io.status[89]=1;
        injected_valid=3;reports(2);
        dut.hps_io.status[30]=1;ticks(2);dut.hps_io.status[30]=0;ticks(2);
        if(dut.cmd_payload[0]!==16'ha060 || dut.rumble_duration[0]!==8'h60 ||
           dut.rumble_level[0]!==8'ha0 || auto_count0!=1)
            $fatal(1,"explicit rumble did not restore the selected manual parameters");
        injected_valid=0;ticks(5);

        // Source USB forbids automatic rumble even if stale native LLAPI
        // identity wires still carry PSX/N64 values during the handoff.
        dut.hps_io.status[72]=1;dut.hps_io.status[73]=1;
        dut.hps_io.status[89]=0;ticks(500);
        injected_valid=3;reports(100);
        if(auto_count0!=1 || auto_count1!=1 || dut.usb_rumble_request ||
           dut.auto_rumble_request || dut.manual_selected)
            $fatal(1,"USB must remain generic with no detection-triggered motor request");
        $display("PASS emu auto rumble: real ID gate, dual PSX/N64 request, bounded parameters, notice, manual preservation, USB exclusion");
        $finish;
    end
    initial begin #300000;$fatal(1,"automatic rumble integration timed out");end
endmodule
