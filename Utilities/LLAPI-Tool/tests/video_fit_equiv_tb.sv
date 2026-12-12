// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module video_fit_equiv_tb;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1;
    reg [1:0] display_mode=0,performance_ready=0;
    reg [1:0] repeat_ready=0,repeat_regular=0;
    reg [1:0][31:0] repeat_period=0;
    reg [1:0][7:0] repeat_rate=0;
    reg [1:0][2:0] smart_map_state=0,usb_visual=0;
    reg performance_analog=0;
    reg [1:0] stick_right=0;
    reg [1:0][1:0] stick_state=0;
    reg [1:0][7:0] stick_dx=0,stick_dy=0,stick_sectors=0;
    reg [1:0][15:0] stick_min_sq=0,stick_max_sq=0;
    reg [1:0][31:0] performance_min=0,performance_mean=0,performance_max=0,performance_jitter=0;
    reg [1:0] enabled=3,valid=3,report_seen=3,interval_valid=3;
    reg [1:0] port_unavailable=0;
    reg llapi_gpa=0,user_mode_snac=0;
    // The Legacy fixture on P2 has no valid modes snapshot.
    reg [1:0] fault_seen=0,modes_valid=1;
    reg [1:0] source_usb=0,usb_osd_paused=0,id_legacy=0;
    reg [1:0] source_snac=0,snac_presence_known=0,snac_supported_ports=0;
    wire [1:0][6:0] snac_art_id;
    reg [3:0] snac_protocol=1;
    reg [1:0] snac_adapter=0;
    reg snac_bank=0;
    reg snac_configuration_ok=0;
    reg [1:0][63:0] snac_native_report=0;
    reg [1:0] usb_motors=0;
    reg [1:0][1:0] firmware_map=0;
    reg [1:0][5:0] effective_profile={6'd12,6'd3};
    wire [1:0][191:0] cable_name;
    wire [1:0][767:0] button_labels;
    wire [1:0][287:0] axis_labels;
    wire [1:0] mapping_known;
    wire [1:0][191:0] llapi_cable_name, snac_cable_name;
    wire [1:0][767:0] llapi_button_labels, snac_button_labels;
    wire [1:0][287:0] llapi_axis_labels, snac_axis_labels;
    wire [1:0] llapi_mapping_known, snac_mapping_known;
    reg [1:0][7:0] controller_type=0,modes=0;
    genvar p;
    generate for(p=0;p<2;p=p+1) begin: maps
        llapi_snac_map snac_map (
            .protocol(snac_protocol),.adapter(snac_adapter),.bank(snac_bank),
            .valid(valid[p]),.native_id(controller_type[p]),
            .controller_name(),.cable_name(snac_cable_name[p]),.guide_name(),
            .effective_profile(),.art_id(snac_art_id[p]),
            .button_labels(snac_button_labels[p]),.axis_labels(snac_axis_labels[p]),
            .mapping_known(snac_mapping_known[p])
        );
        assign cable_name[p]=source_snac[p]?snac_cable_name[p]:llapi_cable_name[p];
        assign button_labels[p]=source_snac[p]?snac_button_labels[p]:llapi_button_labels[p];
        assign axis_labels[p]=source_snac[p]?snac_axis_labels[p]:llapi_axis_labels[p];
        assign mapping_known[p]=source_snac[p]?snac_mapping_known[p]:llapi_mapping_known[p];
    end endgenerate
    llapi_controller_map map0 (
        .effective_profile(effective_profile[0]),.firmware_map(firmware_map[0]),.input_source(2'd0),
        .button_index(5'd0),.axis_index(4'd0),.button_label(),.axis_label(),
        .button_labels(llapi_button_labels[0]),.axis_labels(llapi_axis_labels[0]),
        .cable_name(llapi_cable_name[0]),.mapping_known(llapi_mapping_known[0]),
        .button_known(),.axis_known(),.source_kind()
    );
    llapi_controller_map map1 (
        .effective_profile(effective_profile[1]),.firmware_map(firmware_map[1]),
        .input_source(source_usb[1]?2'd1:2'd0),
        .button_index(5'd0),.axis_index(4'd0),.button_label(),.axis_label(),
        .button_labels(llapi_button_labels[1]),.axis_labels(llapi_axis_labels[1]),
        .cable_name(llapi_cable_name[1]),.mapping_known(llapi_mapping_known[1]),
        .button_known(),.axis_known(),.source_kind()
    );
    reg [1:0][191:0] controller_name=0;
    reg [1:0][127:0] profile_name=0;
    reg [1:0][127:0] guide_name=0;
    reg [1:0] manual_selected=0,legacy_mode=2,immediate_mode=1;
    reg [1:0] extended_ack_mode=1,switch_pending=0,sync_mode=0;
    reg osd_suspends=0;
    reg [1:0][3:0] layout_kind=0;
    reg [1:0][31:0] buttons=0;
    reg [1:0][71:0] analog=0;
    wire [1:0][71:0] adjusted_analog=analog;
    reg [1:0][71:0] minimum_analog=0,maximum_analog=0;
    reg [1:0] calibrated_mode=0,center_valid=0,range_valid=3;
    reg [1:0][7:0] deadzone=0;
    reg [1:0] invert_x=0,invert_y=0,swap_sticks=0;
    reg [1:0][31:0] age_us=0,last_interval_us=0,max_interval_us=0;
    reg [1:0][31:0] report_count=0,fault_count=0,timeout_count=0;
    reg [1:0][31:0] rejected_count=0,receive_timeout_count=0,type_change_count=0;
    reg [1:0][1:0] last_fault_reason=0;
    reg [1:0] autofire_enabled=0,autofire_raw=0,autofire_armed=0;
    reg [1:0] autofire_running=0,autofire_output=0;
    reg [1:0][4:0] autofire_button=0;
    reg [1:0][7:0] autofire_hz=0;
    reg [1:0][31:0] autofire_count=0,input_press_count=0,input_interval_us=0;
    reg [1:0] input_interval_valid=0;
    reg [1:0] rumble_busy=0,rumble_active=0,rumble_stop_pending=0;
    reg [1:0][3:0] rumble_result=0;
    reg [1:0][7:0] rumble_error=0,rumble_duration=0,rumble_level=0;
    reg [1:0][31:0] rumble_count=0;
    reg [1:0] auto_rumble_notice_active=0;
    reg [1:0][1:0] auto_rumble_notice_kind=0;
    reg firmware_hold=0,firmware_linked=0,firmware_pending=0;
    reg [3:0] firmware_state=0;
    reg [1:0] firmware_active_port=0;
    reg [7:0] firmware_progress=0,firmware_flags=0,firmware_error=0;
    wire ce_pixel,hsync,vsync,de,vblank,frame_start;
    wire [7:0] red,green,blue;
    llapi_test_video dut(.*);


    wire ref_ce,ref_hs,ref_vs,ref_de,ref_blank,ref_frame;
    wire [7:0] ref_r,ref_g,ref_b;
    llapi_test_video_ref ref_dut(.ce_pixel(ref_ce),.hsync(ref_hs),.vsync(ref_vs),.de(ref_de),
        .vblank(ref_blank),.frame_start(ref_frame),.red(ref_r),.green(ref_g),.blue(ref_b),.*);
    reg [9:0] probe_x=0,probe_y=0;
    integer st,m,x,y,checks=0;
    initial begin
        force dut.hcount=probe_x; force ref_dut.hcount=probe_x;
        force dut.vcount=probe_y; force ref_dut.vcount=probe_y;
        force dut.pixel_phase=1'b0; force ref_dut.pixel_phase=1'b0;
        repeat(4)@(negedge clk);reset=0;
        report_count={32'hffffffff,32'd1234567890}; age_us={32'd1,32'd987654321};
        last_interval_us={32'd999999,32'd10};max_interval_us={32'd500,32'd777};
        fault_count={32'd3456,32'd987654};timeout_count={32'habcdef01,32'h12345678};
        rejected_count=~timeout_count;receive_timeout_count=~rejected_count;
        type_change_count={32'd12,32'd17};autofire_count={32'd6666,32'd1234};
        input_press_count={32'd212121,32'd123};input_interval_us={32'd998877,32'd321654};
        rumble_count={32'd20,32'd50};
        performance_min={32'd200,32'd400};performance_mean={32'd300,32'd500};
        performance_max={32'd400,32'd600};performance_jitter={32'd200,32'd200};
        repeat_period={32'd100000,32'd50000};repeat_rate={8'd10,8'd20};
        stick_dx={8'd7,8'd4};stick_dy={8'd8,8'd3};
        stick_min_sq={16'd4096,16'd9800};stick_max_sq={16'd32768,16'd10000};
        stick_sectors=16'hff05;stick_state=4'b1111;
        controller_name[0]="SNES CONTROLLER";controller_name[1]="PLAYSTATION";
        profile_name[0]="SNES";profile_name[1]="PSX";
        guide_name=profile_name;controller_type=16'h1203;
        for(st=0;st<8;st=st+1)begin
            source_usb=st==1?2:st==2?3:0;
            source_snac=st==3?1:0;snac_presence_known=st==3?1:0;
            snac_configuration_ok=st==3;snac_supported_ports=3;
            valid=st==4?1:3;port_unavailable=st==5?2:0;
            firmware_hold=st==6;firmware_state=st==6?4:0;
            firmware_linked=1;firmware_progress=87;
            fault_seen=st[1:0];input_interval_valid=~st[1:0];report_seen=st[1:0]|1;
            interval_valid=~st[1:0];performance_ready=st[1:0]|1;repeat_ready=~st[1:0];
            repeat_regular=st[1:0];smart_map_state={3'd4,st[2:0]};
            firmware_error=st;firmware_flags=8'h3f;
            usb_visual={3'd4,3'd1};buttons={32'hdeadbeef,32'h12345678};
            for(m=0;m<4;m=m+1)begin
                display_mode=m==3?2:m;performance_analog=m==3;
                @(negedge clk);probe_x=0;probe_y=0;
                @(posedge clk);#1;probe_x=8;probe_y=40;
                repeat(1600)@(negedge clk);
                for(y=0;y<525;y=y+8)begin
                    for(x=0;x<800;x=x+8)begin
                        probe_x=x;probe_y=y;#1;
                        if({dut.character,dut.foreground,dut.background,dut.font_row,dut.font_x,dut.title_font}
                           !=={ref_dut.character,ref_dut.foreground,ref_dut.background,ref_dut.font_row,ref_dut.font_x,ref_dut.title_font})
                            $fatal(1,"video diff state=%0d mode=%0d x=%0d y=%0d char=%h/%h",st,m,x,y,dut.character,ref_dut.character);
                        checks=checks+1;
                    end
                end
            end
        end
        $display("PASS video equivalence: %d raster character probes across modes and states",checks);
        $finish;
    end
endmodule
