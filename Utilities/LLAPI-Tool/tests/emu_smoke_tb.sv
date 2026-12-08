// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module emu_smoke_tb;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1,osd_status=0;
    wire [6:0] user_out;
    wire [6:0] user_in=user_out; // Released external bus, no attached controller.
    wire [45:0] hps_bus;
    wire clk_video,ce_pixel,hs,vs,de;
    wire [7:0] red,green,blue;
    emu dut (
        .CLK_50M(clk),.RESET(reset),.OSD_STATUS(osd_status),
        .USER_IN(user_in),.USER_OUT(user_out),.HPS_BUS(hps_bus),
        .CLK_VIDEO(clk_video),.CE_PIXEL(ce_pixel),
        .VGA_R(red),.VGA_G(green),.VGA_B(blue),.VGA_HS(hs),.VGA_VS(vs),.VGA_DE(de),
        .HDMI_WIDTH(12'd640),.HDMI_HEIGHT(12'd480),
        .CLK_AUDIO(1'b0),.SD_MISO(1'b1),.SD_CD(1'b0),
        .DDRAM_BUSY(1'b0),.DDRAM_DOUT(64'd0),.DDRAM_DOUT_READY(1'b0),
        .UART_CTS(1'b0),.UART_RXD(1'b1),.UART_DSR(1'b0),
        .LFB_FMT(6'd0),.LFB_BASE(32'd0),.LFB_WIDTH(12'd0),
        .LFB_HEIGHT(12'd0),.LFB_STRIDE(14'd0)
    );
    // Reduce the profile-change guard and USB host exercise window for this
    // smoke test. Real serial protocol clocks/drivers remain unchanged.
    defparam dut.ports[0].transport.GUARD_US=2;
    defparam dut.ports[1].transport.GUARD_US=2;
    defparam dut.snac_bus.GUARD_US=2;
    defparam dut.ports[0].usb_rumble.HOST_TEST_MS=1;
    defparam dut.ports[1].usb_rumble.HOST_TEST_MS=1;
    task automatic ticks(input integer n);
        repeat(n) @(negedge clk);
    endtask
    task automatic expect_ports(input [1:0] wanted);
        begin
            ticks(300);
            if(dut.port_enabled!==wanted || user_out[2]!==!(|wanted))
                $fatal(1,"port/USER2 policy differs: enabled=%b USER2=%b wanted=%b",
                    dut.port_enabled,user_out[2],wanted);
            if(user_out[6]!==1 || user_out[3]!==1)
                $fatal(1,"unassigned USER pins are driven");
        end
    endtask
    reg [15:0] expected_usb_motors;
    reg [1:0][7:0] injected_type=0;
    reg [1:0] injected_valid=0,injected_update=0;
    reg [1:0][31:0] adapter_buttons=0;
    reg [31:0] usb_count_before_adapter;
    integer p1_profile_changes=0,p2_profile_changes=0,old_p1_changes,old_p2_changes;
    always @(posedge clk)begin
        if(dut.profile_changed[0])p1_profile_changes<=p1_profile_changes+1;
        if(dut.profile_changed[1])p2_profile_changes<=p2_profile_changes+1;
    end
    always @(negedge clk) if(!reset) begin
        if((^{user_out,red,green,blue,hs,vs,de,ce_pixel})===1'bx)
            $fatal(1,"top exposes unknown control/video output");
        if(dut.cmd_valid!=0 || dut.legacy_rumble_enable!=0)
            $fatal(1,"unavailable controller received a rumble request cmd=%b legacy=%b auto=%b buttons=%b raw_valid=%b type=%h opcode=%h",
                dut.cmd_valid,dut.legacy_rumble_enable,dut.auto_rumble_request,
                dut.hps_io.status[32:30],dut.snapshot_valid,dut.selected_type,dut.cmd_opcode);
        if({dut.hps_io.joystick_2_rumble,dut.hps_io.joystick_3_rumble,
            dut.hps_io.joystick_4_rumble,dut.hps_io.joystick_5_rumble}!==64'd0)
            $fatal(1,"unrepresented USB slots expose a nonzero rumble request");
    end
    initial begin
        ticks(5);reset=0;
        // The functional PLL model deliberately locks after the startup
        // counter saturates, so lock qualification must independently hold
        // the core in reset. Analog PLL behavior is not simulated here.
        ticks(70);
        if(dut.pll_locked!==0 || dut.core_reset!==1 || dut.port_enabled!==0)
            $fatal(1,"core left reset before PLL lock");
        wait(dut.pll_locked===1);
        @(negedge clk);
        if(dut.pll_locked_sync!==0 || dut.core_reset!==1)
            $fatal(1,"PLL lock bypassed both synchronization stages");
        ticks(1);
        if(dut.pll_locked_sync!==2'b01 || dut.core_reset!==1)
            $fatal(1,"PLL lock did not remain reset during first stage");
        ticks(1);
        if(dut.pll_locked_sync!==2'b11 || dut.core_reset!==0)
            $fatal(1,"qualified PLL lock did not release reset");
        expect_ports(2'b11);
        if(dut.legacy_mode!=0 || dut.v13_mode!=0 || dut.immediate_mode!=3 || dut.extended_ack_mode!=3)
            $fatal(1,"default Enhanced profile differs");
        // The released status bits remain unchanged. Revision selection uses
        // new bits, and the dashboard names the applied host during handoff.
        dut.hps_io.set_option(80,1);#1;
        if(!dut.switch_pending[0] || dut.v13_mode!=0 ||
           dut.transport_name[0]!=="ENH1.2 IMM/EXT  ")
            $fatal(1,"dashboard prematurely claimed the requested 1.3 driver");
        expect_ports(2'b11);
        if(dut.v13_mode!==2'b01 || dut.transport_name[0]!=="ENH1.3X IMM/EXT " ||
           dut.transport_name[1]!=="ENH1.2 IMM/EXT  ")
            $fatal(1,"P1 revision selection/experimental label affected P2");
        dut.hps_io.set_option(81,1);expect_ports(2'b11);
        if(dut.v13_mode!==2'b11)$fatal(1,"P2 revision selection missing");
        dut.hps_io.set_option(80,0);dut.hps_io.set_option(81,0);expect_ports(2'b11);
        if(dut.v13_mode!=0)$fatal(1,"Enhanced 1.2 could not be restored");
        // Inject a logical lock-loss indication to exercise the reset path.
        // This is a control-path test, not a model of reference-clock loss.
        force dut.pll_locked=1'b0;
        ticks(3);
        if(dut.core_reset!==1 || dut.port_enabled!==0)
            $fatal(1,"PLL lock loss did not reset/release the transports");
        release dut.pll_locked;
        expect_ports(2'b11);
        osd_status=1;expect_ports(2'b11);
        dut.hps_io.set_option(55,1);expect_ports(2'b00);
        osd_status=0;expect_ports(2'b11);
        dut.hps_io.set_option(3,1);expect_ports(2'b10);
        dut.hps_io.set_option(4,1);expect_ports(2'b00);
        dut.hps_io.set_option(3,0);expect_ports(2'b01);
        dut.hps_io.set_option(6,1);expect_ports(2'b01);
        if(dut.legacy_mode[0]!==1 || dut.legacy_mode[1]!==0)
            $fatal(1,"P1 mode change affected P2 selection");
        old_p1_changes=p1_profile_changes;
        dut.hps_io.set_option(80,1);expect_ports(2'b01);
        if(dut.v13_mode[0] || dut.switch_pending[0] || p1_profile_changes!=old_p1_changes ||
           dut.transport_name[0]!=="LEGACY + JOSH   ")
            $fatal(1,"Enhanced revision setting disturbed Legacy");
        // Holding a Test setting while switching/resetting must not produce
        // speculative traffic in the absence of a complete controller report.
        dut.hps_io.set_option(30,1);
        dut.hps_io.set_option(6,0);expect_ports(2'b01);
        if(!dut.v13_mode[0])$fatal(1,"leaving Legacy did not restore selected Enhanced revision");
        dut.hps_io.set_option(80,0);expect_ports(2'b01);
        dut.hps_io.set_option(0,1);ticks(10);
        dut.hps_io.set_option(0,0);expect_ports(2'b01);
        dut.hps_io.set_option(32,1);ticks(10);
        dut.hps_io.set_option(1,1);expect_ports(2'b00);
        dut.hps_io.set_option(1,0);expect_ports(2'b01);
        dut.hps_io.set_option(30,0);dut.hps_io.set_option(32,0);
        // USB state uses the existing Main registers and never drives LLAPI
        // pins. Test P1 USB with P2 LLAPI before selecting USB on both slots.
        dut.hps_io.set_option(55,0);
        dut.hps_io.set_option(12,1); // Hold autofire on explicit Main bit 4.
        dut.hps_io.status[24:20]=5'd4;
        dut.hps_io.set_option(72,1);dut.hps_io.set_option(4,0);
        expect_ports(2'b10);
        if(!dut.usb_valid[0] || dut.usb_change_count[0] || dut.usb_change_seen[0])
            $fatal(1,"initial USB baseline fabricated activity");
        dut.hps_io.joystick_0=32'h00000010;
        dut.hps_io.joystick_l_analog_0=16'h7f80;
        dut.hps_io.joystick_r_analog_0=16'hff01;
        dut.hps_io.joystick_lt_analog_0=8'h12;
        dut.hps_io.joystick_rt_analog_0=8'h34;
        dut.hps_io.paddle_0=8'h56;dut.hps_io.spinner_0=9'h078;
        ticks(5);
        if(dut.selected_buttons[0]!==32'h00000010 ||
           dut.selected_analog[0]!==72'h087856347f8112ff00 ||
           dut.usb_change_count[0]!=1 || !dut.auto_running[0])
            $fatal(1,"USB HPS integration/normalization/autofire failed");
        dut.hps_io.joystick_1=32'h00000020;
        dut.hps_io.set_option(73,1);expect_ports(2'b00);
        if(dut.usb_change_count[1] || dut.selected_buttons[1]!==32'h20 ||
           dut.usb_change_count[0]!=1 || user_out!==7'h7f)
            $fatal(1,"USB slot selection/isolation or LLAPI release failed");
        // Old saved family presets must not relabel or reshape USB input.
        // Both ports use the same generic J1 logical pad and disabled LLAPI
        // options regardless of the USB device or former guide selection.
        dut.hps_io.status[44:39]=58;dut.hps_io.status[50:45]=12;
        ticks(14);
        if(dut.hps_io.status[50:39]!==0 || dut.manual_selected!==0 ||
           dut.mapped_profile!=={6'd1,6'd1} || dut.layout_kind!==8'h22 ||
           dut.guide_name[0]!=="USB GENERIC PAD " ||
           dut.detected_name[1]!=="USB / GENERIC INPUT     " ||
           dut.hps_io.status_menumask[5:4]!==3 ||
           dut.selected_buttons[0]!==32'h10 || dut.selected_buttons[1]!==32'h20)
            $fatal(1,"USB generic guide migration/menu mask altered input or kept an old family");
        old_p1_changes=p1_profile_changes;old_p2_changes=p2_profile_changes;
        dut.hps_io.set_option(80,1);dut.hps_io.set_option(81,1);expect_ports(2'b00);
        if(dut.v13_mode!=0 || p1_profile_changes!=old_p1_changes ||
           p2_profile_changes!=old_p2_changes || dut.transport_name[0]!=="USB / HPS INPUT ")
            $fatal(1,"LLAPI revision change disturbed USB or mislabelled its source");
        dut.hps_io.set_option(80,0);dut.hps_io.set_option(81,0);expect_ports(2'b00);

        // OSD-induced Main neutralization must not count as controller motion.
        // The separate explicit USB rumble path remains usable from that OSD.
        osd_status=1;dut.hps_io.joystick_0=0;dut.hps_io.joystick_lt_analog_0=0;
        // Even if other HPS paths alter axes during the pause, center capture
        // explicitly uses the last observed state, not an alleged live sample.
        dut.hps_io.joystick_l_analog_0=0;dut.hps_io.joystick_r_analog_0=0;
        ticks(5);
        if(dut.usb_valid || dut.usb_change_count[0]!=1 || dut.auto_running[0])
            $fatal(1,"OSD neutralization counted or autofire remained armed");
        dut.hps_io.set_option(58,1);ticks(2);dut.hps_io.set_option(58,0);ticks(2);
        if(!dut.center_valid[0] || dut.center_analog[0]!==72'h087856347f8112ff00)
            $fatal(1,"OSD USB center capture ignored or sampled synthetic neutral values");
        dut.hps_io.set_option(30,1);ticks(2);dut.hps_io.set_option(30,0);
        if(dut.hps_io.joystick_0_rumble!==16'h1010 || dut.hps_io.joystick_1_rumble!==0)
            $fatal(1,"explicit USB rumble did not reach the correct HPS slot");
        ticks(50005);
        if(dut.hps_io.joystick_0_rumble!==0 || dut.usb_rumble_busy[0])
            $fatal(1,"USB top-level request exceeded its host window");
        dut.hps_io.set_option(30,1);ticks(2);dut.hps_io.set_option(30,0);
        dut.hps_io.set_option(32,1);#1;
        if(dut.hps_io.joystick_0_rumble!==0)$fatal(1,"USB Stop Both did not zero Main request");
        ticks(2);dut.hps_io.set_option(32,0);
        for(integer motor_mode=1;motor_mode<4;motor_mode=motor_mode+1)begin
            case(motor_mode)
                1:expected_usb_motors=16'h1000;
                2:expected_usb_motors=16'h0010;
                3:expected_usb_motors=16'h0000;
            endcase
            dut.hps_io.status[79:78]=motor_mode;
            dut.hps_io.set_option(30,1);ticks(2);
            if(dut.hps_io.joystick_0_rumble!==expected_usb_motors)
                $fatal(1,"USB motor selection differs: mode=%d value=%h",motor_mode,dut.hps_io.joystick_0_rumble);
            // UI motor changes affect the next explicit test only.
            dut.hps_io.status[79:78]=0;ticks(2);
            if(dut.hps_io.joystick_0_rumble!==expected_usb_motors)
                $fatal(1,"USB motor selection was not captured at Test");
            dut.hps_io.set_option(30,0);dut.hps_io.set_option(32,1);ticks(2);
            dut.hps_io.set_option(32,0);ticks(1);
        end
        dut.hps_io.status[79:78]=0;
        dut.hps_io.joystick_0=32'h10;dut.hps_io.joystick_lt_analog_0=8'h12;
        dut.hps_io.joystick_l_analog_0=16'h7f80;dut.hps_io.joystick_r_analog_0=16'hff01;
        osd_status=0;ticks(5);
        if(dut.usb_change_count[0]!=1 || dut.auto_running[0] || !dut.center_valid[0])
            $fatal(1,"OSD resume replayed events or held-button autofire");
        dut.hps_io.joystick_0=0;ticks(4);
        dut.hps_io.joystick_0=32'h10;ticks(4);
        if(!dut.auto_running[0])$fatal(1,"USB fresh release/press did not rearm autofire");

        // A held Test control must not start a second request when its source
        // is deselected/reselected, nor after the core is reset.
        dut.hps_io.set_option(30,1);ticks(2);
        dut.hps_io.set_option(72,0);#1;
        if(dut.hps_io.joystick_0_rumble!==0)$fatal(1,"source flip left USB rumble on");
        expect_ports(2'b01);
        dut.hps_io.set_option(72,1);expect_ports(2'b00);
        if(dut.hps_io.joystick_0_rumble!==0 || dut.usb_rumble_busy[0])
            $fatal(1,"source flip replayed held USB Test");
        dut.hps_io.set_option(0,1);ticks(10);
        dut.hps_io.set_option(0,0);expect_ports(2'b00);
        if(dut.hps_io.joystick_0_rumble!==0)$fatal(1,"reset replayed held USB Test");
        dut.hps_io.set_option(30,0);
        dut.hps_io.set_option(31,1);ticks(2);
        if(dut.hps_io.joystick_0_rumble!==0 || dut.hps_io.joystick_1_rumble!==16'h1010)
            $fatal(1,"P2 USB request affected P1");
        dut.hps_io.set_option(4,1);ticks(2);dut.hps_io.set_option(4,0);ticks(5);
        if(dut.hps_io.joystick_1_rumble!==0)$fatal(1,"disable/reenable replayed P2 USB Test");
        dut.hps_io.set_option(31,0);

        // Firmware mode pauses both sources before the UART helper may act.
        // With no helper on the RX line, every action stays unavailable.
        dut.hps_io.set_option(30,1);ticks(2);
        if(dut.hps_io.joystick_0_rumble!==16'h1010)
            $fatal(1,"firmware pause fixture did not start its USB request");
        dut.hps_io.set_option(82,1);ticks(2);expect_ports(2'b00);
        if(!dut.firmware_hold_tests || !dut.firmware_ports_quiet ||
           dut.usb_rumble_request!=0 || dut.firmware_linked || dut.firmware_menu_disable!==4'hf ||
           !dut.hps_io.status_menumask[14])
            $fatal(1,"firmware mode did not quiesce tests or gate absent-helper actions");
        dut.hps_io.set_option(0,1);ticks(10);
        if(!dut.firmware_hold_tests)$fatal(1,"ordinary core reset released firmware mode");
        dut.hps_io.set_option(0,0);ticks(10);
        dut.hps_io.set_option(82,0);expect_ports(2'b00);
        if(dut.firmware_hold_tests || dut.usb_rumble_request!=0)
            $fatal(1,"firmware-mode exit replayed a held USB Test");
        dut.hps_io.set_option(30,0);

        dut.hps_io.set_option(72,0);dut.hps_io.set_option(73,0);expect_ports(2'b11);
        dut.hps_io.set_option(82,1);expect_ports(2'b00);
        if(!dut.firmware_ports_quiet || user_out!==7'h7f)
            $fatal(1,"firmware mode did not release all LLAPI USER pins");
        dut.hps_io.set_option(82,0);expect_ports(2'b11);

        // Exercise the post-capture profile wiring and the delayed Main
        // status round trip together. Serial polling has its separate wire
        // fixture; these are coherent accepted diagnostic report snapshots.
        force dut.selected_type=injected_type;
        force dut.selected_valid=injected_valid;
        force dut.selected_update=injected_update;
        injected_type={8'd19,8'd17};injected_valid=3;injected_update=3;
        ticks(2);injected_update=0;ticks(1);
        if(dut.effective_profile[0]!==2 || dut.effective_profile[1]!==12)
            $fatal(1,"top Auto profiles did not follow independent accepted identities");
        dut.hps_io.status[44:39]=6;dut.hps_io.status[50:45]=3;ticks(2);
        if(dut.manual_selected!==3 || dut.effective_profile[0]!==6)
            $fatal(1,"top manual guide selection not applied");
        injected_type[0]=115;injected_update[0]=1;ticks(1);
        injected_update[0]=0;ticks(10);
        if(dut.hps_io.status[44:39]!==0 || dut.hps_io.status[50:45]!==3 ||
           dut.manual_selected!==2 || dut.effective_profile[0]!==10 ||
           dut.guide_name[0]!=="PSX DUALSHOCK   ")
            $fatal(1,"hot swap did not return OSD/active guide to Auto or altered P2");
        injected_valid[0]=0;ticks(2);
        if(dut.effective_profile[0]!==1 ||
           dut.detected_name[0]!=="SEARCHING / NO REPORT   ")
            $fatal(1,"lost report continued presenting old automatic guide as active");
        injected_type[0]=27;injected_valid[0]=1;injected_update[0]=1;ticks(2);
        injected_update[0]=0;ticks(2);
        if(dut.effective_profile[0]!==3 || dut.manual_selected[0])
            $fatal(1,"reconnected SNES did not choose its own Auto guide");
        release dut.selected_type;
        release dut.selected_valid;
        release dut.selected_update;

        // Accepted LLAPI reports seed a live P2 test before the adapter loses
        // that physical port. Serial decoding has its separate wire fixture;
        // this boundary exercises real diagnostics/autofire/calibration reset.
        dut.hps_io.status[10]=1;expect_ports(2'b11);
        if(dut.extended_ack_mode!==2'b10 || !dut.firmware_update.package_allowed)
            $fatal(1,"BlisSTer lost its independent Standard ACK/package selection");
        dut.hps_io.status[13]=1;dut.hps_io.status[29:25]=5'd4;
        force dut.physical_valid=2'b10;
        force dut.physical_update=2'b10;
        force dut.physical_buttons=adapter_buttons;
        ticks(8);adapter_buttons[1]=32'h10;ticks(8);
        dut.hps_io.status[59]=1;ticks(2);dut.hps_io.status[59]=0;ticks(2);
        if(!dut.selected_valid[1] || !dut.auto_running[1] || !dut.center_valid[1])
            $fatal(1,"adapter fixture did not establish a live P2 report/test/center");

        dut.hps_io.status[98]=1;expect_ports(2'b01);
        if(dut.port_unavailable!==2'b10 || dut.input_enabled[1] || dut.selected_valid[1] ||
           dut.selected_buttons[1]!=0 || dut.auto_running[1] || dut.auto_output[1] ||
           dut.center_valid[1] || dut.extended_ack_mode[0]!==1 ||
           user_out[5:4]!==2'b11 || dut.firmware_update.package_allowed)
            $fatal(1,"GPA retained stale P2 state/tests, drove P2, or failed to force Extended ACK");
        if(!dut.hps_io.status_menumask[12] || !dut.hps_io.status_menumask[11] ||
           !dut.hps_io.status_menumask[8] || !dut.hps_io.status_menumask[5] ||
           dut.hps_io.status_menumask[10] || dut.video.port_unavailable!==2'b10)
            $fatal(1,"GPA top/video/menu capability masks disagree");
        dut.hps_io.status[59]=1;ticks(5);dut.hps_io.status[59]=0;ticks(2);
        if(dut.center_valid[1] || dut.selected_valid[1] || dut.auto_running[1])
            $fatal(1,"unavailable P2 accepted stale reports or center capture");

        // USB remains an independent usable source on the second card. An
        // LLAPI adapter change must not reset its samples or motor capability.
        dut.hps_io.joystick_1=32'h20;dut.hps_io.status[73]=1;expect_ports(2'b01);
        if(dut.port_unavailable!=0 || !dut.selected_valid[1] ||
           dut.selected_buttons[1]!==32'h20 || dut.hps_io.status_menumask[11] ||
           dut.hps_io.status_menumask[8] || !dut.hps_io.status_menumask[5])
            $fatal(1,"GPA incorrectly disabled the independent USB P2 source");
        dut.hps_io.joystick_1=32'h21;ticks(4);
        dut.hps_io.status[31]=1;ticks(2);dut.hps_io.status[31]=0;
        if(dut.hps_io.joystick_1_rumble!==16'h1010)
            $fatal(1,"GPA disabled an explicit USB P2 motor request");
        usb_count_before_adapter=dut.usb_change_count[1];
        dut.hps_io.status[98]=0;expect_ports(2'b01);
        if(dut.usb_change_count[1]!=usb_count_before_adapter ||
           dut.selected_buttons[1]!==32'h21 || dut.extended_ack_mode[0]!==0 ||
           dut.hps_io.joystick_1_rumble!==16'h1010)
            $fatal(1,"return to BlisSTer reset USB or failed to restore its saved ACK choice");
        dut.hps_io.status[32]=1;ticks(2);dut.hps_io.status[32]=0;ticks(1);
        if(dut.hps_io.joystick_1_rumble!==0)$fatal(1,"Stop did not end the preserved USB motor request");

        // Returning P2 to the real two-port LLAPI adapter must reacquire its
        // report, without replaying the old held button as a fresh autofire.
        dut.hps_io.status[73]=0;expect_ports(2'b11);ticks(8);
        if(dut.port_unavailable!=0 || !dut.selected_valid[1] ||
           dut.selected_buttons[1]!==32'h10 || dut.auto_running[1] ||
           dut.hps_io.status_menumask[11] || !dut.firmware_update.package_allowed)
            $fatal(1,"BlisSTer P2 did not recover cleanly after GPA/USB");
        adapter_buttons[1]=0;ticks(8);adapter_buttons[1]=32'h10;ticks(8);
        if(!dut.auto_running[1])$fatal(1,"restored P2 ignored a fresh release/press");
        release dut.physical_valid;release dut.physical_update;release dut.physical_buttons;
        dut.hps_io.status[13]=0;dut.hps_io.status[10]=0;ticks(5);
        $display("PASS emu: PLL/reset, driver versions, USB isolation, firmware gate, held-Test no replay, hot-swap Auto, BlisSTer/GPA handoff, forced ACK and stale-P2 clearing");
        $finish;
    end
    initial begin #2000000;$fatal(1,"emu smoke timed out");end
endmodule
