// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module core_link_tb;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1,requested_enable=1,requested_legacy=0,requested_v13=0;
    reg requested_immediate=1,requested_extended_ack=1;
    reg slave_latch=1,slave_data=1,hold_bus_low=0;
    wire io_latch_out,io_data_out,transport_enabled,active_legacy,active_v13;
    wire active_immediate,active_extended_ack,switch_pending,profile_changed;
    wire [7:0] controller_type,modes;
    wire [31:0] buttons;
    wire [71:0] analog;
    wire modes_valid,snapshot_valid,snapshot_update,link_fault,type_changed;
    wire [1:0] fault_reason,last_fault_reason;
    wire legacy_jolt_sent,cmd_ready,cmd_done,cmd_valid;
    wire [7:0] cmd_opcode,cmd_error;
    wire [15:0] cmd_payload;
    wire [103:0] cmd_reply;
    wire [3:0] cmd_reply_length;
    reg test_request=0,user_stop=0,legacy_request=0;
    wire enhanced_busy,legacy_busy,legacy_gate,test_active,stop_pending;
    wire [7:0] last_error;
    wire [3:0] result,legacy_result;
    wire [31:0] diagnostic_reports;
    wire rumble_busy=enhanced_busy|legacy_busy;
    wire io_latch_in=io_latch_out & slave_latch;
    wire io_data_in=io_data_out & slave_data & !hold_bus_low;

    llapi_test_port #(.GUARD_US(2),.DRAIN_MS(10)) dut (
        .clk(clk),.reset(reset),.requested_enable(requested_enable),
        .requested_legacy(requested_legacy),.requested_v13(requested_v13),
        .requested_immediate(requested_immediate),
        .requested_extended_ack(requested_extended_ack),.poll_sync(1'b0),
        .io_latch_in(io_latch_in),.io_data_in(io_data_in),
        .rumble_busy(rumble_busy),.legacy_rumble_enable(legacy_gate),
        .cmd_valid(cmd_valid),.cmd_opcode(cmd_opcode),.cmd_payload(cmd_payload),
        .io_latch_out(io_latch_out),.io_data_out(io_data_out),
        .transport_enabled(transport_enabled),.active_legacy(active_legacy),.active_v13(active_v13),
        .active_immediate(active_immediate),.active_extended_ack(active_extended_ack),
        .switch_pending(switch_pending),.profile_changed(profile_changed),
        .controller_type(controller_type),.modes(modes),.buttons(buttons),.analog(analog),
        .modes_valid(modes_valid),.snapshot_valid(snapshot_valid),.snapshot_update(snapshot_update),
        .link_fault(link_fault),.fault_reason(fault_reason),.type_changed(type_changed),
        .last_fault_reason(last_fault_reason),.legacy_jolt_sent(legacy_jolt_sent),
        .cmd_ready(cmd_ready),.cmd_done(cmd_done),.cmd_error(cmd_error),
        .cmd_reply(cmd_reply),.cmd_reply_length(cmd_reply_length)
    );
    llapi_rumble_test #(.HOST_TEST_MS(2),.COMMAND_TIMEOUT_MS(10)) enhanced_test (
        .clk(clk),.reset(reset|profile_changed),.allow_start(!active_legacy && !switch_pending),
        .transport_enabled(transport_enabled && !active_legacy),
        .snapshot_valid(snapshot_valid),.type_changed(type_changed),
        .test_request(test_request),.stop_request(user_stop|switch_pending),
        .duration_raw(8'h25),.level_raw(8'ha7),
        .cmd_ready(cmd_ready),.cmd_done(cmd_done),.cmd_error(cmd_error),
        .cmd_valid(cmd_valid),.cmd_opcode(cmd_opcode),.cmd_payload(cmd_payload),
        .busy(enhanced_busy),.test_active(test_active),.stop_pending(stop_pending),
        .last_error(last_error),.result(result)
    );
    llapi_legacy_rumble_test #(.HOST_TEST_MS(40)) legacy_test (
        .clk(clk),.reset(reset),
        .enabled(transport_enabled && active_legacy && !switch_pending),
        .snapshot_valid(snapshot_valid),.type_changed(type_changed),
        .test_request(legacy_request),.stop_request(user_stop|switch_pending),
        .rumble_gate(legacy_gate),.busy(legacy_busy),.result(legacy_result)
    );
    llapi_port_diagnostics diagnostics (
        .clk(clk),.reset(reset|profile_changed),.clear_stats(1'b0),
        .transport_enable(transport_enabled),.snapshot_valid(snapshot_valid),
        .snapshot_update(snapshot_update),.link_fault(link_fault),
        .fault_reason(fault_reason),.type_changed(type_changed),
        .controller_type(controller_type),.buttons(buttons),.analog(analog),
        .modes(modes),.modes_valid(modes_valid),.report_count(diagnostic_reports)
    );
    // Observe real instance ENABLE pins; no internal state is changed by tests.
    wire [8:0] drivers_enabled={
        dut.enhanced_v13[3].transport.ENABLE,dut.enhanced_v13[2].transport.ENABLE,
        dut.enhanced_v13[1].transport.ENABLE,dut.enhanced_v13[0].transport.ENABLE,
        dut.legacy.ENABLE,
        dut.enhanced[3].transport.ENABLE,dut.enhanced[2].transport.ENABLE,
        dut.enhanced[1].transport.ENABLE,dut.enhanced[0].transport.ENABLE};
    always @(negedge clk) if(!reset) begin
        if(transport_enabled) begin
            if(drivers_enabled==0 || (drivers_enabled & (drivers_enabled-9'd1))!=0)
                $fatal(1,"multiple/no selected hosts %b",drivers_enabled);
        end else if(drivers_enabled!=0 || !io_latch_out || !io_data_out)
            $fatal(1,"disabled host did not release physical pins");
        if((^{io_latch_out,io_data_out,transport_enabled,snapshot_valid})===1'bx)
            $fatal(1,"unknown physical host output");
    end

    task automatic ticks(input integer n);
        repeat(n) @(negedge clk);
    endtask
    task automatic reply(input [103:0] bytes,input integer count);
        begin
            slave_latch=0;slave_data=1;ticks(100);
            for(integer n=0;n<count;n=n+1) begin
                for(integer b=0;b<8;b=b+1)begin
                    slave_data=1;ticks(109);slave_data=~bytes[n*8+b];ticks(115);
                end
                slave_data=1;ticks(49);slave_data=0;ticks(50);
            end
            slave_latch=1;slave_data=1;
        end
    endtask
    reg [7:0] decoded;
    integer polls=0,reports=0,jolts=0,jolt_events=0,starts=0,stops=0,params_left=0;
    initial forever begin
        @(negedge io_latch_out);ticks(251);
        for(integer b=0;b<8;b=b+1)begin
            decoded[b]=~io_data_out;if(b<7)ticks(224);
        end
        @(posedge io_latch_out);ticks(600);
        if(params_left!=0)begin
            if(params_left==2 && decoded!==8'h25)$fatal(1,"wrong param duration");
            if(params_left==1 && decoded!==8'ha7)$fatal(1,"wrong param level");
            params_left=params_left-1;
        end else case(decoded)
            8'h00:begin polls=polls+1;slave_latch=0;slave_data=0;ticks(200);slave_latch=1;slave_data=1;end
            8'h01:begin reports=reports+1;reply(104'h0800008080808080800000010b,13);end
            8'h21:reply(104'd0,1);
            8'h1c:params_left=2;
            8'h11:starts=starts+1;
            8'h12,8'h18:stops=stops+1;
            8'h1a:jolts=jolts+1;
            default:$fatal(1,"unexpected wire opcode %h",decoded);
        endcase
    end
    always @(posedge clk) if(legacy_jolt_sent)jolt_events<=jolt_events+1;
    integer old_jolts,old_stops,old_reports,old_starts;
    integer profile_changes=0;
    always @(posedge clk) if(profile_changed)profile_changes<=profile_changes+1;
    task automatic wait_report;
        begin
            @(posedge snapshot_update);ticks(1);
            if(!snapshot_valid || controller_type!==8'h0b || buttons!==32'h00000001 ||
               analog!==72'h080000808080808080)
                $fatal(1,"profile did not deliver the expected physical report");
        end
    endtask

    initial begin
        ticks(5);reset=0;
        wait_report();
        // Request a profile switch while Enhanced rumble is active. The old
        // Enhanced interface must send both stop opcodes before being disabled.
        test_request=1;ticks(1);test_request=0;
        wait(test_active);old_stops=stops;
        requested_legacy=1;
        wait(active_legacy && transport_enabled && !switch_pending);
        // The modeled receiver observes the final byte after its settling
        // delay; a write-only host completion has no receiver ACK to await.
        ticks(1000);
        if(stops-old_stops!=2 || enhanced_busy || params_left!=0)
            $fatal(1,"profile switch did not drain Enhanced stops: sent=%d busy=%b params=%d result=%d",
                stops-old_stops,enhanced_busy,params_left,result);
        wait_report();
        old_reports=profile_changes;
        requested_v13=1;ticks(500);
        if(switch_pending || active_v13 || profile_changes!=old_reports)
            $fatal(1,"Enhanced revision affected the selected Legacy driver");
        requested_v13=0;
        if(cmd_ready || cmd_done || modes_valid)$fatal(1,"Legacy claimed Enhanced telemetry");
        // Josh legacy rumble must be an actual 1A transaction, not a local LED.
        old_jolts=jolts;legacy_request=1;ticks(1);legacy_request=0;
        wait(jolts>old_jolts);ticks(1000);
        user_stop=1;ticks(1);user_stop=0;
        wait(!legacy_busy);old_jolts=jolts;
        ticks(500000);
        if(jolts!=old_jolts || legacy_gate || jolt_events<1)
            $fatal(1,"Legacy requests did not stop or wire tap failed");

        // Enable-only changes (also used for OSD suspension) preserve
        // diagnostics. A transport profile change below legitimately clears it.
        old_reports=diagnostic_reports;
        requested_enable=0;wait(!transport_enabled);ticks(500);
        if(diagnostic_reports<old_reports || diagnostic_reports==0)
            $fatal(1,"disabling the port cleared diagnostic history");
        old_reports=diagnostic_reports;
        requested_enable=1;wait(transport_enabled && !switch_pending);wait_report();
        // The driver publishes a registered pulse; the independent diagnostics
        // consumes that pulse on the following system clock.
        ticks(2);
        if(diagnostic_reports<=old_reports)
            $fatal(1,"reenabling the port cleared/stalled diagnostic history");

        // Disable first, then hold the physical DATA line low. No new profile
        // may take the bus until it has stayed high for the configured guard.
        requested_enable=0;wait(!transport_enabled);ticks(200);
        hold_bus_low=1;requested_enable=1;requested_legacy=0;
        requested_immediate=0;requested_extended_ack=0;ticks(500);
        if(transport_enabled || !switch_pending)$fatal(1,"new host ignored busy bus");
        hold_bus_low=0;wait(transport_enabled && !switch_pending);wait_report();
        if(active_immediate || active_extended_ack || active_legacy)
            $fatal(1,"standard/frame profile not selected");

        // All four Enhanced elaborations receive a real report after selection.
        for(integer profile=1;profile<4;profile=profile+1)begin
            requested_immediate=profile&1;
            requested_extended_ack=(profile>>1)&1;
            wait(switch_pending);wait(!switch_pending);wait_report();
            if(active_immediate!==(profile&1) || active_extended_ack!==((profile>>1)&1))
                $fatal(1,"Enhanced profile bits differ");
        end
        if(starts!=1 || params_left!=0)$fatal(1,"unexpected rumble replay across profiles");

        // Change revision while a real rumble sequence is active, keeping the
        // Test control held across profile reset. The old transport sends both
        // stop commands; the newly selected host must not replay that request.
        for(integer revision=1;revision>=0;revision=revision-1)begin
            old_starts=starts;
            test_request=1;
            wait(test_active);old_stops=stops;
            requested_v13=revision;
            wait(switch_pending);
            if(active_v13===revision[0])$fatal(1,"requested revision reported before handoff");
            wait(!switch_pending);ticks(1000);
            if(active_v13!==revision[0] || active_legacy || stops-old_stops!=2 || enhanced_busy)
                $fatal(1,"revision change did not drain both Enhanced stops");
            wait_report();ticks(50000);
            if(starts!=old_starts+1 || params_left!=0)
                $fatal(1,"revision change replayed a held rumble request");
            test_request=0;ticks(5);
        end

        // Every independent 1.3 timing elaboration receives a real report.
        requested_v13=1;
        for(integer profile=0;profile<4;profile=profile+1)begin
            requested_immediate=profile&1;
            requested_extended_ack=(profile>>1)&1;
            wait(switch_pending);wait(!switch_pending);wait_report();
            if(!active_v13 || active_legacy || active_immediate!==(profile&1) ||
               active_extended_ack!==((profile>>1)&1))
                $fatal(1,"Enhanced 1.3 profile bits differ");
        end
        if(starts!=3 || params_left!=0)$fatal(1,"unexpected rumble replay across revisions");
        $display("PASS core link: nine exclusive profiles, real reports, Legacy jolt, bidirectional 1.2/1.3 rumble handoff, held-Test no replay, busy-bus guard");
        $finish;
    end
    initial begin #200000000;$fatal(1,"core-link test timed out");end
endmodule
