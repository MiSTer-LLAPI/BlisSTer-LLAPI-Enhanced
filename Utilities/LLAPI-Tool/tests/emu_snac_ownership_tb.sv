// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Real top-level USER ownership and native NES/SNES wire reports through the
// diagnostic snapshot and drawing decoder. Protocol timing has separate BFMs.
`timescale 1ns/1ps
module emu_snac_ownership_tb;
    localparam integer GUARD_CYCLES=1000; // 20 us at the production 50 MHz clock.
    localparam [71:0] HOST_AXES=72'hFE_87_76_65_54_43_32_21_10;
    localparam [71:0] DISPLAY_AXES=72'hFE_87_76_65_43_32_54_21_10;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1,osd_status=0;
    reg [6:0] external_pull=7'h7f;
    reg snes_model=0;
    reg [15:0] snes_word0=16'hfffe,snes_word1=16'hffff;
    reg [15:0] shift0=16'hffff,shift1=16'hffff;
    reg [6:0] pad_out;
    wire [6:0] user_out;
    wire [6:0] user_in=user_out & pad_out;
    wire [45:0] hps_bus;
    emu dut (
        .CLK_50M(clk),.RESET(reset),.OSD_STATUS(osd_status),
        .USER_IN(user_in),.USER_OUT(user_out),.HPS_BUS(hps_bus),
        .HDMI_WIDTH(12'd640),.HDMI_HEIGHT(12'd480),
        .CLK_AUDIO(1'b0),.SD_MISO(1'b1),.SD_CD(1'b0),
        .DDRAM_BUSY(1'b0),.DDRAM_DOUT(64'd0),.DDRAM_DOUT_READY(1'b0),
        .UART_CTS(1'b0),.UART_RXD(1'b1),.UART_DSR(1'b0),
        .LFB_FMT(6'd0),.LFB_BASE(32'd0),.LFB_WIDTH(12'd0),
        .LFB_HEIGHT(12'd0),.LFB_STRIDE(14'd0)
    );
    defparam dut.snac_bus.GUARD_US=20;
    defparam dut.ports[0].transport.GUARD_US=2;
    defparam dut.ports[1].transport.GUARD_US=2;
    defparam dut.snac_bus.classic.POLL_US=40;
    defparam dut.snac_bus.psx.POLL_US=40;
    defparam dut.snac_bus.n64.POLL_US=40;
    defparam dut.ports[1].usb_rumble.HOST_TEST_MS=1;

    // Independent NES/SNES shift-register model. Latch loads the wire word;
    // rising clocks advance it. The FPGA sees only open-drain pin values.
    always @* begin
        pad_out=external_pull;
        if(snes_model) begin
            pad_out[5]=external_pull[5] & shift0[0];
            pad_out[6]=external_pull[6] & shift1[0];
        end
    end
    always @(negedge clk) if(snes_model && user_out[0]) begin
        shift0<=snes_word0; shift1<=snes_word1;
    end
    always @(posedge user_out[1]) if(snes_model && !user_out[0])
        shift0<={1'b1,shift0[15:1]};
    always @(posedge user_out[3]) if(snes_model && !user_out[0])
        shift1<={1'b1,shift1[15:1]};

    integer guard_run=0,guard_events=0,session_events=0,checks=0;
    reg monitor_classic1p=0;
    integer classic1p_cycles=0,classic1p_reports=0;
    reg [1:0] previous_bus_state=0;
    always @(negedge clk) begin
        if(dut.core_reset) begin guard_run=0;previous_bus_state=0;end
        else begin
            if((^{user_out,dut.snac_enabled_ports,dut.port_enabled})===1'bx)
                $fatal(1,"unknown USER ownership output out=%b native=%b llapi=%b state=%d active=%h host=%b ports=%h idx=%d classic=%b drive=%b cs=%h",
                       user_out,dut.snac_enabled_ports,dut.port_enabled,dut.snac_bus.state,
                       dut.snac_bus.active,dut.snac_bus.host_enable,dut.snac_bus.host_out,
                       dut.snac_bus.host_index,dut.snac_bus.classic.user_out,
                       dut.snac_bus.classic.drive,dut.snac_bus.classic.state);
            if(dut.snac_bus.host_enable!=0 && dut.port_enabled!=0)
                $fatal(1,"SNAC and LLAPI hosts enabled simultaneously");
            if(dut.snac_bus.host_enable!=0 &&
               (dut.snac_bus.host_enable & (dut.snac_bus.host_enable-1))!=0)
                $fatal(1,"two native protocols enabled simultaneously");
            if(dut.snac_active && dut.port_enabled!=0)
                $fatal(1,"LLAPI host remained enabled under native ownership");
            if(dut.snac_bus.state==0 || dut.snac_bus.state==3)
                if(user_out!==7'h7f)$fatal(1,"OFF/guard drove a USER line");
            if(previous_bus_state==3 && dut.snac_bus.state!=3) begin
                if(guard_run<GUARD_CYCLES)
                    $fatal(1,"handoff released USER for only %0d cycles",guard_run);
                guard_events=guard_events+1;
            end
            if(dut.snac_bus.state==3) guard_run=guard_run+1;
            else guard_run=0;
            previous_bus_state=dut.snac_bus.state;
            if(dut.snac_session_changed)session_events=session_events+1;
            if(monitor_classic1p)begin
                classic1p_cycles=classic1p_cycles+1;
                if(user_out[3]!==1'b1 || dut.snac_update[1] || dut.snac_valid[1] ||
                   dut.snac_bus.classic.report_update[1] ||
                   dut.snac_buttons[1]!=0 || dut.snac_native_report[1]!=0)
                    $fatal(1,"Classic 1P drove the P2 clock or published a P2 native report");
                if(dut.snac_update[0])classic1p_reports=classic1p_reports+1;
            end
        end
    end

    task automatic ticks(input integer n);
        repeat(n)@(negedge clk);
    endtask

    task automatic await_p2_buttons(input [31:0] wanted);
        integer limit;
        begin
            limit=0;
            while(!(dut.selected_valid[1] && dut.selected_buttons[1]==wanted))begin
                ticks(1);limit=limit+1;
                if(limit>100000)$fatal(1,"P2 wire report did not reach selected snapshot: wanted=%h got=%h valid=%b",
                                       wanted,dut.selected_buttons[1],dut.selected_valid);
            end
            checks=checks+1;
        end
    endtask

    task automatic exercise_classic1p(input [3:0] protocol,input [31:0] p1_button);
        integer limit,cycles_before,reports_before;
        begin
            snes_word0=16'hfffe;snes_word1=16'hfff7; // P1 A/B, P2 Start.
            select_native(protocol,0,0);await_native(protocol,0,0,3);
            expect_slots(0,3);
            await_buttons(p1_button);await_p2_buttons(32'h800);
            check(dut.snac_presence_known==0,"dual NES/SNES inferred controller presence");

            // Change the adapter while the real P2 serial clock is low. The
            // old poll must drain before the single-port tuple becomes active.
            limit=0;
            while(user_out[3] || !dut.snac_bus.classic.busy)begin
                ticks(1);limit=limit+1;
                if(limit>100000)$fatal(1,"dual NES/SNES never clocked P2");
            end
            select_native(protocol,3,0);ticks(3);
            check(dut.snac_adapter==0 && dut.snac_enabled_ports==0,
                   "Classic 1P replaced the dual wiring before its poll drained");
            await_native(protocol,3,0,1);ticks(10);
            expect_slots(2,3);
            check(dut.snac_configuration_ok && dut.snac_supported_ports==1 &&
                  !dut.selected_valid[1] && dut.selected_buttons[1]==0,
                   "Classic 1P kept an available P2 or its previous held button");
            cycles_before=classic1p_cycles;reports_before=classic1p_reports;
            monitor_classic1p=1;
            await_buttons(p1_button);
            snes_word0=16'hffff;await_buttons(0);
            snes_word0=16'hfffe;await_buttons(p1_button);

            // P2's physical mask does not restrict its independent Main USB
            // source, button changes or motor request. Native P2 stays quiet.
            dut.hps_io.status[73]=1;dut.hps_io.joystick_1=32'h20;
            await_native(protocol,3,0,1);ticks(10);expect_slots(0,1);
            check(dut.source_usb[1] && dut.selected_valid[1] &&
                  dut.selected_buttons[1]==32'h20,
                   "Classic 1P disabled independent USB P2");
            dut.hps_io.joystick_1=32'h40;ticks(10);
            check(dut.selected_buttons[1]==32'h40,"Classic 1P froze USB P2 updates");
            dut.hps_io.status[31]=1;ticks(5);dut.hps_io.status[31]=0;
            check(dut.hps_io.joystick_1_rumble!=0 && dut.cmd_valid==0 &&
                  dut.legacy_rumble_enable==0 && dut.auto_rumble_request==0,
                   "Classic 1P blocked USB rumble or emitted a native motor request");
            dut.hps_io.status[32]=1;ticks(5);dut.hps_io.status[32]=0;
            check(dut.hps_io.joystick_1_rumble==0,"Classic 1P did not stop USB rumble");
            dut.hps_io.status[73]=0;
            await_native(protocol,3,0,1);ticks(10);expect_slots(2,3);
            check(!dut.selected_valid[1] && dut.selected_buttons[1]==0,
                   "USB-to-native P2 retained live state on Classic 1P");
            await_buttons(p1_button);
            check(classic1p_cycles-cycles_before>1000 &&
                  classic1p_reports-reports_before>=3,
                   "Classic 1P quiet-P2 checks did not cover real P1 polls");
            monitor_classic1p=0;

            // A different physical P2 button must arrive after dual routing is
            // restored; its old Start press and the USB value cannot resurface.
            snes_word1=16'hfffb; // Select.
            select_native(protocol,0,0);await_native(protocol,0,0,3);
            expect_slots(0,3);
            await_buttons(p1_button);await_p2_buttons(32'h400);
            check(dut.snac_supported_ports==3 && dut.snac_presence_known==0,
                   "return to dual NES/SNES lost capacity or invented presence");
            snes_word0=16'hffff;snes_word1=16'hffff;
            await_buttons(0);await_p2_buttons(0);
        end
    endtask
    task automatic check(input bit condition,input [767:0] message);
        begin checks=checks+1;if(!condition)$fatal(1,"%0s",message);end
    endtask
    task automatic select_native(input [3:0] protocol,input [1:0] adapter,input bit bank);
        begin
            dut.hps_io.status[94:91]=protocol;
            dut.hps_io.status[96:95]=adapter;
            dut.hps_io.status[97]=bank;
            dut.hps_io.status[90]=1;
        end
    endtask
    task automatic await_native(input [3:0] protocol,input [1:0] adapter,
                                 input bit bank,input [1:0] mask);
        integer limit;
        begin
            limit=0;
            while(!(dut.snac_active && !dut.snac_switch_pending &&
                    dut.snac_protocol==protocol && dut.snac_adapter==adapter &&
                    dut.snac_bank==bank && dut.snac_enabled_ports==mask))begin
                ticks(1);limit=limit+1;
                if(limit>200000)$fatal(1,"native owner failed to settle protocol=%0d adapter=%0d mask=%b",
                                         protocol,adapter,mask);
            end
            check(dut.port_enabled==0,"native RUN retained an LLAPI host");
        end
    endtask
    task automatic await_buttons(input [31:0] wanted);
        integer limit;
        begin
            limit=0;
            while(!(dut.selected_valid[0] && dut.selected_buttons[0]==wanted))begin
                ticks(1);limit=limit+1;
                if(limit>100000)$fatal(1,"native wire report did not reach selected snapshot: wanted=%h got=%h valid=%b",
                                       wanted,dut.selected_buttons[0],dut.selected_valid);
            end
            checks=checks+1;
        end
    endtask
    task automatic await_quiet;
        integer limit;
        begin
            limit=0;
            while(!dut.snac_bus_quiet)begin
                ticks(1);limit=limit+1;
                if(limit>200000)$fatal(1,"native owner did not become quiet");
            end
            check(user_out==7'h7f && dut.snac_enabled_ports==0 && dut.port_enabled==0,
                   "quiet state retained pin drive or an enabled host");
        end
    endtask
    task automatic expect_slots(input [1:0] unavailable,input [1:0] motors_disabled);
        begin
            check(dut.port_unavailable==unavailable &&
                  dut.video.port_unavailable==unavailable &&
                  dut.hps_io.status_menumask[11:10]==unavailable,
                   "native port availability disagrees between input/video/OSD");
            check(dut.hps_io.status_menumask[13] == (dut.hps_io.status[94:91]==12 && dut.hps_io.status[96:95]==2) &&
                  dut.hps_io.status_menumask[6] == (dut.hps_io.status[94:91]>1),
                  "SNAC wiring notes and N64 bank must follow the protocol and adapter");
            check(dut.hps_io.status_menumask[8:7]==motors_disabled &&
                  dut.hps_io.status_menumask[5:4]==3 &&
                  dut.hps_io.status_menumask[9] && !dut.hps_io.status_menumask[12],
                   "SNAC/USB motor, LLAPI or GPA ACK menu capability differs");
            check(!dut.firmware_update.package_allowed && dut.video.user_mode_snac,
                   "SNAC mode lost its firmware guard or header identity");
        end
    endtask
    task automatic capture_drawing(input [31:0] wanted);
        begin
            // Advance only the test raster counters to its two-phase frame
            // boundary: snapshot on phase0, decoder on phase1. All native
            // data and decoding remain real. video_tb covers full timing.
            while(dut.video.pixel_phase)ticks(1);
            dut.video.hcount=0;dut.video.vcount=0;ticks(240);
            if(!(dut.video.s_source_snac[0] && dut.video.diagram_controls[0]==wanted))
                $display("drawing detail source=%b snapshot=%b buttons=%h held=%h controls=%h valid=%b labels=%h",
                         dut.source_snac,dut.video.s_source_snac,dut.selected_buttons,
                         dut.video.s_buttons,dut.video.diagram_controls,dut.video.s_valid,
                         dut.video.s_button_labels[0][119:96]);
            check(dut.video.s_source_snac[0] && dut.video.diagram_controls[0]==wanted,
                   "selected native buttons did not reach the actual drawing decoder");
            check(dut.video.art_id[0]==7'd3,"SNES native selection lost its SNES illustration");
        end
    endtask

    integer limit,old_sessions;
    reg [31:0] old_count;
    initial begin
        ticks(5);reset=0;
        limit=0;
        while(dut.port_enabled!=3 || !dut.snac_llapi_allow)begin
            ticks(1);limit=limit+1;
            if(limit>10000)$fatal(1,"default LLAPI ownership failed");
        end
        check(user_out[2]==0 && !dut.snac_active,"default LLAPI mode line differs");

        // Hold the real per-port drain boundary busy, without manufacturing a
        // controller ACK or claiming motor movement. The mux must keep the
        // old owner until that boundary becomes quiet.
        force dut.llapi_rumble_busy=2'b01;
        select_native(1,0,0);ticks(200);
        check(dut.port_enabled[0] && !dut.snac_active && dut.snac_bus.host_enable==0,
               "native owner bypassed an unfinished LLAPI rumble drain");
        check(user_out[2]==0,"LLAPI mode was released before the pending drain");
        ticks(GUARD_CYCLES+20);
        check(!dut.snac_active && dut.snac_bus.host_enable==0,
               "elapsed guard time bypassed LLAPI quiet evidence");
        release dut.llapi_rumble_busy;
        snes_model=1;
        await_native(1,0,0,3);
        expect_slots(0,3);
        await_buttons(32'h10);
        check(dut.snac_presence_known==0 && dut.selected_type[0]==0,
               "passive SNES sample invented a detected identity");
        check(dut.snac_native_report[0][15:0]==16'hfffe,
               "native SNES report was replaced by normalized bits");
        capture_drawing(32'h10);
        // A stored LLAPI adapter choice has no authority over native wiring.
        // Both SNES ports stay available even when GPA 1P is left selected.
        dut.hps_io.status[98]=1;ticks(10);expect_slots(0,3);
        check(dut.snac_enabled_ports==3 && dut.selected_valid[0],
               "stored GPA selection disabled a native SNES port");

        // Verify the canonical reader/legacy display axis ABI boundary with
        // distinct report sentinels. The accompanying button/update still
        // arrives from the SNES wire BFM; this is not an analog-pad claim.
        force dut.snac_analog={HOST_AXES,HOST_AXES};
        limit=0;
        while(dut.selected_analog[0]!=DISPLAY_AXES)begin
            ticks(1);limit=limit+1;
            if(limit>100000)$fatal(1,"native axes not reordered into display ABI: %h",dut.selected_analog[0]);
        end
        checks=checks+1;
        release dut.snac_analog;
        snes_word0=16'hffff;
        await_buttons(0);capture_drawing(0);

        exercise_classic1p(0,32'h20); // NES A.
        exercise_classic1p(1,32'h10); // SNES B.

        // Ordinary OSD suspension must not create a new controller session or
        // erase its accumulated samples. The configured guard still applies.
        old_count=dut.selected_count[0];old_sessions=session_events;
        dut.hps_io.status[55]=1;osd_status=1;await_quiet;
        check(dut.selected_count[0]>=old_count,"OSD pause erased native sample history");
        osd_status=0;await_native(1,0,0,3);
        check(session_events==old_sessions,"OSD resume manufactured a native reattachment");
        check(dut.selected_count[0]>=old_count,"OSD resume reset native sample history");

        // Source mask belongs to the immutable tuple; switching one card to
        // USB must release/reconfigure native polling without disabling USB.
        dut.hps_io.status[73]=1;
        dut.hps_io.joystick_1=32'h20;
        await_native(1,0,0,1);ticks(10);
        expect_slots(0,1);
        check(dut.source_usb[1] && dut.selected_valid[1] && dut.selected_buttons[1]==32'h20,
               "independent USB state was lost while SNAC owned USER");
        dut.hps_io.status[31]=1;ticks(5);dut.hps_io.status[31]=0;
        check(dut.hps_io.joystick_1_rumble!=0,"SNAC mode disabled independent USB rumble");
        dut.hps_io.status[30]=1;ticks(5);dut.hps_io.status[30]=0;
        check(dut.cmd_valid==0 && dut.legacy_rumble_enable==0 && dut.auto_rumble_request==0,
               "native selection emitted an LLAPI motor command");
        dut.hps_io.status[32]=1;ticks(5);dut.hps_io.status[32]=0;
        check(dut.hps_io.joystick_1_rumble==0,"Stop did not clear the independent USB request");

        // Native user-port mode still identifies itself correctly if both
        // dashboard slots are temporarily USB; the package remains blocked.
        dut.hps_io.status[72]=1;await_native(1,0,0,0);ticks(10);
        expect_slots(0,0);
        check(dut.source_usb==3 && dut.source_snac==0 && dut.selected_valid==3,
               "both USB slots were disabled by an idle native owner");
        dut.hps_io.status[72]=0;await_native(1,0,0,1);

        // Change protocol mid-scan. An externally held passive input must not
        // prevent the released-time guard, or become a new protocol too soon.
        limit=0;while(!dut.snac_bus.classic.busy)begin ticks(1);limit=limit+1;
            if(limit>100000)$fatal(1,"SNES poll never became busy");end
        snes_model=0;external_pull=7'h7d;
        select_native(4,0,0);ticks(5);
        check(dut.snac_protocol==1 && dut.snac_enabled_ports==0,
               "protocol changed before the old SNES scan drained");
        await_native(4,0,0,1);
        expect_slots(0,1); // The physical one-port reader does not disable USB P2.
        await_buttons(32'h8);
        check(!user_in[1] && dut.snac_presence_known==0,
               "passive held input was treated as reliable presence");
        external_pull=7'h7f;

        // Unsupported adapter/protocol combinations are parked without a
        // fallback to another host or speculative electrical probing.
        select_native(11,0,0);await_native(11,0,0,0);ticks(50);
        expect_slots(1,1);
        check(!dut.snac_configuration_ok && user_out==7'h7f && !dut.selected_valid[0],
               "PSX on classic wiring drove pins or retained an old sample");
        dut.hps_io.status[73]=0;
        select_native(11,3,0);await_native(11,3,0,0);ticks(50);expect_slots(3,3);
        check(!dut.snac_configuration_ok && dut.snac_supported_ports==0 &&
              dut.snac_bus.host_enable==0 && user_out==7'h7f && dut.selected_valid==0,
               "Classic 1P incorrectly accepted dedicated PSX wiring");
        select_native(12,3,0);await_native(12,3,0,0);ticks(50);expect_slots(3,3);
        check(!dut.snac_configuration_ok && dut.snac_supported_ports==0 &&
              dut.snac_bus.host_enable==0 && user_out==7'h7f && dut.selected_valid==0,
               "Classic 1P incorrectly accepted N64 instead of the mini selection");
        select_native(15,3,0);await_native(15,3,0,0);ticks(20);
        check(!dut.snac_configuration_ok && user_out==7'h7f,
               "reserved protocol on Classic 1P drove USER pins");

        // Mini is physically one N64 line even if bank1 is stored. Dedicated
        // hardware exposes two dashboard slots from the selected physical pair.
        dut.hps_io.status[73]=0;
        select_native(12,0,1);await_native(12,0,1,1);
        expect_slots(2,3);
        check(dut.snac_supported_ports==1 && dut.snac_bus.n64.bank==0,
               "mini acquired an imaginary second N64 port or physical bank");
        select_native(12,2,0);await_native(12,2,0,3);
        expect_slots(0,3);
        check(dut.snac_supported_ports==3 && dut.snac_bus.n64.bank==0,
               "dedicated N64 first bank missing");
        limit=0;while(!dut.snac_bus.n64.busy)begin ticks(1);limit=limit+1;
            if(limit>100000)$fatal(1,"N64 reader never became busy");end
        select_native(12,2,1);ticks(3);
        check(!dut.snac_bank && dut.snac_enabled_ports==0,
               "N64 bank changed during the old transaction");
        await_native(12,2,1,3);
        expect_slots(0,3);
        check(dut.snac_bus.n64.bank,"dedicated N64 second bank not applied");

        // Firmware cannot acknowledge quiet during the active native frame.
        limit=0;while(!dut.snac_bus.n64.busy)begin ticks(1);limit=limit+1;
            if(limit>100000)$fatal(1,"second N64 poll never became busy");end
        old_sessions=session_events;
        dut.hps_io.status[82]=1;ticks(3);
        check(!dut.firmware_ports_quiet,"firmware declared an in-flight SNAC transaction quiet");
        await_quiet;ticks(5);
        check(dut.firmware_hold_tests && dut.firmware_ports_quiet,
               "firmware interlock failed after native drain and guard");
        check(dut.hps_io.status_menumask[14] && !dut.firmware_update.package_allowed,
               "native firmware hold did not lock source/adapter changes or block BlisSTer package");
        dut.hps_io.status[82]=0;await_native(12,2,1,3);
        check(session_events==old_sessions,"firmware pause/release invented a native session");

        // Returning to LLAPI must complete the native handoff first. USB is
        // selected on P2 to check that only its independent native host stays off.
        dut.hps_io.status[73]=1;dut.hps_io.status[98]=0;dut.hps_io.status[90]=0;
        limit=0;while(dut.port_enabled!=1 || !dut.snac_llapi_allow)begin
            ticks(1);limit=limit+1;if(limit>200000)$fatal(1,"return to LLAPI did not complete");end
        check(!dut.snac_active && dut.snac_bus.host_enable==0 && user_out[2]==0,
               "native host survived return to LLAPI");
        check(guard_events>=12,"handoff/guard scenarios were not all exercised");
        $display("PASS emu SNAC ownership: %0d checks, %0d released guards, %0d Classic-1P quiet-P2 cycles over %0d P1 reports; NES/SNES dual->1P->dual, wire->snapshot->drawing, axis ABI, LLAPI drain, USB, 1P/2P capability masks, banks, invalid wiring, OSD and firmware",checks,guard_events,classic1p_cycles,classic1p_reports);
        $finish;
    end
    initial begin #100000000;$fatal(1,"SNAC ownership integration timed out");end
endmodule
