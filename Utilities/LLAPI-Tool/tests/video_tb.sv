// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module video_tb;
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

    integer x=0,y=0,frame=0,clocks=0,last_pixel_clock=-1;
    integer active_pixels=0,hs_low=0,vs_low=0;
    integer card_pixels=0,title_pixels=0,button_pixels=0,axis_pixels=0;
    reg [63:0] left_hash=0,right_hash=0;
    reg [63:0] firmware_hash=0,baseline_firmware=0;
    reg [63:0] baseline_left=0,baseline_right=0,changed_left=0;
    reg [63:0] shaded_right=0;
    reg [23:0] previous_rgb=0;
    reg previous_hs=1,previous_vs=1,previous_de=0;
    reg sample_pixel;
    integer ppm=0,capture_frame=1;
    integer lamp_index, lamp_port, lamp_checks=0;
    reg [1:0][31:0] expected_buttons=0;
    reg [1:0] expected_unavailable=0;
    reg expected_gpa=0;
    wire [63:0] expected_adapter_label=expected_gpa?"GPA ADV ":"BLISSTER";
    wire [7:0] expected_adapter_character=(x>=16 && x<80)?
        expected_adapter_label[(7-((x-16)>>3))*8 +: 8]:8'h20;
    wire [7:0] expected_adapter_glyph;
    llapi_test_font adapter_label_font (
        .character(expected_adapter_character),.row(y[2:0]),.pixels(expected_adapter_glyph)
    );
    reg [31:0] expected_port_buttons;
    reg [23:0] expected_lamp;
    string capture_path;
    reg auto_maps_test=0;
    integer snes_cyan1=0, snes_cyan2=0;
    reg adapter_port_test=0;
    reg input_banner_test=0;
    reg controller_presence_test=0;
    integer shade_pixels=0,adapter_label_checks=0;
    integer input_banner_checks=0;
    integer empty_controller_checks=0,empty_title_checks=0,reconnected_title_checks=0;
    reg [63:0] controller_region_hash=0,live_controller_hash=0,empty_controller_hash=0;
    integer reconnect_ppm=0;
    string reconnect_capture_path;
    reg [7:0] expected_empty_character,expected_presence_title_character;
    wire [7:0] expected_empty_glyph,expected_presence_title_glyph;
    reg [191:0] expected_presence_title;
    localparam [135:0] EMPTY_PROMPT="INSERT CONTROLLER";
    localparam [191:0] EMPTY_CONTEXT="WAITING FOR LLAPI REPORT";
    wire [2:0] expected_presence_title_row=(y-48)>>1;
    llapi_test_font empty_controller_font (
        .character(expected_empty_character),.row(y[2:0]),.pixels(expected_empty_glyph)
    );
    llapi_test_font presence_title_font (
        .character(expected_presence_title_character),.row(expected_presence_title_row),.pixels(expected_presence_title_glyph)
    );
    always @* begin
        expected_empty_character=" ";
        if(y>=104 && y<112 && x>=88 && x<224)
            expected_empty_character=EMPTY_PROMPT[(16-((x-88)>>3))*8 +: 8];
        if(y>=120 && y<128 && x>=64 && x<256)
            expected_empty_character=EMPTY_CONTEXT[(23-((x-64)>>3))*8 +: 8];
        expected_presence_title=frame==9?"NINTENDO 64             ":"INSERT CONTROLLER       ";
        expected_presence_title_character=(x>=48 && x<240)?
            expected_presence_title[(23-((x-48)>>3))*8 +: 8]:8'h20;
    end
    reg [263:0] expected_input_banner;
    wire [7:0] expected_input_character=(x>=376 && x<640)?
        expected_input_banner[(32-((x-376)>>3))*8 +: 8]:8'h20;
    wire [7:0] expected_input_glyph;
    llapi_test_font input_banner_font (
        .character(expected_input_character),.row(y[2:0]),.pixels(expected_input_glyph)
    );
    // Independent literal expectations for the five frame-coherent routing
    // scenarios below. Compare the public RGB pixels, not renderer internals.
    always @* begin
        case(frame)
            1: expected_input_banner="BLISSTER 2P P1:LLAPI P2:LLAPI    ";
            2: expected_input_banner="BLISSTER 2P P1:LLAPI P2:USB      ";
            3: expected_input_banner="USB INPUTS  P1:USB   P2:USB      ";
            4: expected_input_banner="SNAC        P1:SNAC  P2:USB      ";
            5: expected_input_banner="GPA ADV 1P  P1:LLAPI P2:N/A      ";
            default: expected_input_banner={33{8'h20}};
        endcase
    end

    initial begin
        controller_type[0]=27;controller_type[1]=19;
        controller_name[0]="SNES                    ";
        controller_name[1]="N64                     ";
        profile_name[0]="ENHANCED 1.2    ";
        profile_name[1]="LEGACY + JOSH   ";
        guide_name[0]="SNES            ";guide_name[1]="NINTENDO 64     ";
        layout_kind[0]=1;layout_kind[1]=2;
        analog[0]=72'h080000808080808080;
        analog[1]=72'h080000808080808080;
        minimum_analog=analog;maximum_analog=analog;
        age_us[0]=100;age_us[1]=200;
        last_interval_us[0]=580;last_interval_us[1]=4200;
        max_interval_us[0]=600;max_interval_us[1]=4300;
        report_count[0]=1234;report_count[1]=5678;
        autofire_hz[0]=10;autofire_hz[1]=15;
        rumble_duration[0]=8'h20;rumble_duration[1]=8'h20;
        rumble_level[0]=8'h80;rumble_level[1]=8'h80;
        firmware_map[0]=2;firmware_map[1]=2;
        if ($test$plusargs("USB_SECOND")) begin
            source_usb=2'b10;legacy_mode=0;manual_selected=0;
            effective_profile[1]=1;
            controller_type[1]=0;
            controller_name[1]="USB / MISTER MAIN       ";
            profile_name[1]="USB / HPS INPUT ";
            guide_name[1]="USB GENERIC PAD ";
            report_count[1]=57;
            analog[1]=72'h080000008080008080;
            minimum_analog[1]=analog[1];maximum_analog[1]=analog[1];
        end
        if ($test$plusargs("DIAGRAM_PREVIEW")) begin
            effective_profile[0]=6;
            controller_type[0]=21;
            controller_name[0]="MEGA DRIVE 6 BUTTON     ";
            guide_name[0]="MEGA DRIVE 6BTN ";
            buttons[0]=32'h080000cf;
            buttons[1]=32'h0000ffdf;
            analog[1]=72'h080000c040c08020d0;
        end
        if ($test$plusargs("AUTO_RUMBLE_PREVIEW")) begin
            effective_profile[0]=11;effective_profile[1]=12;
            firmware_map=0;source_usb=0;legacy_mode=0;
            layout_kind[0]=2;layout_kind[1]=2;
            controller_type[0]=115;controller_type[1]=19;
            controller_name[0]="PLAYSTATION DUALSHOCK   ";
            controller_name[1]="NINTENDO 64             ";
            profile_name[0]="ENHANCED 1.2    ";profile_name[1]="ENHANCED 1.2    ";
            guide_name[0]="PSX ANALOG      ";guide_name[1]="NINTENDO 64     ";
            buttons[0]=32'h0100c3ff;buttons[1]=32'h080003ff;
            auto_rumble_notice_active=3;
            auto_rumble_notice_kind={2'd2,2'd1};
        end
        if ($test$plusargs("SNAC_PREVIEW") || $test$plusargs("SNAC_SINGLE") ||
            $test$plusargs("SNAC_PSX") || $test$plusargs("SNAC_N64")) begin
            user_mode_snac=1;
            source_snac=2'b01;source_usb=2'b10;legacy_mode=0;manual_selected=1;
            snac_configuration_ok=1;snac_supported_ports=3;modes_valid=0;
            effective_profile[0]=3;effective_profile[1]=1;
            controller_type=0;controller_name[0]="SUPER NINTENDO          ";
            controller_name[1]="USB / GENERIC INPUT     ";
            guide_name[0]="SNES            ";guide_name[1]="USB GENERIC PAD ";
            profile_name[0]="SNAC / NATIVE   ";profile_name[1]="USB / HPS INPUT ";
            buttons[0]=32'h00000899;buttons[1]=32'h00004121;
            analog={2{72'hff8080008080008080}};
            analog[1][7:0]=180;analog[1][15:8]=90;analog[1][23:16]=96;
            snac_native_report[0]=64'h000000000000f6e6;
            last_interval_us[0]=2210;max_interval_us[0]=2210;report_count[0]=986;
            rumble_result[0]=3;rumble_count=0;auto_rumble_notice_active=0;
            if ($test$plusargs("SNAC_SINGLE")) begin
                snac_adapter=3;source_snac=3;source_usb=0;
                snac_supported_ports=1;port_unavailable=2;
                enabled=1;valid=1;report_seen=1;interval_valid=1;
                controller_name[1]="SUPER NINTENDO          ";
                guide_name[1]="SNES            ";profile_name[1]="SNAC / NATIVE   ";
                effective_profile[1]=3;rumble_result=8'h33;
            end
            if ($test$plusargs("SNAC_PSX")) begin
                snac_protocol=11;snac_adapter=1;source_snac=3;source_usb=0;
                snac_presence_known=3;manual_selected=3;
                controller_type={8'h73,8'h41};
                controller_name[0]="PLAYSTATION DIGITAL     ";
                controller_name[1]="PLAYSTATION DUALSHOCK   ";
                guide_name[0]="PSX DIGITAL     ";guide_name[1]="PSX DUALSHOCK   ";
                profile_name[1]="SNAC / NATIVE   ";effective_profile={6'd10,6'd10};
                buttons[0]=32'h0000c191;buttons[1]=32'h0000326a;
                analog[1][31:24]=50;analog[1][39:32]=190;
                snac_native_report={64'h000078a432befeed,64'h000000000000a67e};
                rumble_result=8'h33;
            end
            if ($test$plusargs("SNAC_N64")) begin
                snac_protocol=12;snac_adapter=2;snac_bank=1;
                source_snac=3;source_usb=0;snac_presence_known=3;manual_selected=3;
                controller_type={8'h05,8'h05};effective_profile={6'd12,6'd12};
                controller_name[0]="NINTENDO 64             ";controller_name[1]="NINTENDO 64             ";
                guide_name[0]="NINTENDO 64     ";guide_name[1]="NINTENDO 64     ";
                profile_name[1]="SNAC / NATIVE   ";buttons[0]=32'h00014128;buttons[1]=32'h000202c4;
                analog[0][7:0]=180;analog[0][15:8]=90;
                analog[1][7:0]=80;analog[1][15:8]=175;analog[1][23:16]=0;
                snac_native_report={64'h00000000d3301244,64'h0000000026342468};
                rumble_result=8'h33;
            end
            minimum_analog=analog;maximum_analog=analog;
        end
        if ($test$plusargs("BUTTONS_ALL")) buttons={64{1'b1}};
        adapter_port_test=$test$plusargs("ADAPTER_PORTS");
        input_banner_test=$test$plusargs("INPUT_BANNER");
        controller_presence_test=$test$plusargs("CONTROLLER_PRESENCE");
        if(controller_presence_test)manual_selected[0]=1;
        if(adapter_port_test)buttons[1]=32'hffffffff;
        if ($test$plusargs("RAW_FIRST")) firmware_map[0]=0;
        // Reproduce the reported 0x8f and held-X cases using the same SNES
        // on both ports. P1 uses the shared fields, P2 keeps the saved 3.x.
        auto_maps_test=$test$plusargs("AUTO_MAPS");
        if(auto_maps_test)begin
            controller_type={8'h1b,8'h1b};effective_profile={6'd3,6'd3};
            controller_name[0]="NINTENDO SNES           ";controller_name[1]=controller_name[0];
            profile_name[0]="ENH1.2 IMM/EXT  ";profile_name[1]=profile_name[0];
            guide_name[1]=guide_name[0];layout_kind[1]=1;
            firmware_map={2'd1,2'd0};manual_selected=0;legacy_mode=0;
            immediate_mode=3;extended_ack_mode=3;
            modes_valid=3;modes={8'h1b,8'h1b};
            buttons={32'h08,32'h8f};
        end
        if ($test$plusargs("V13_FIRST")) profile_name[0]="ENH1.3X IMM/EXT ";
        if ($test$plusargs("FIRMWARE_UPDATE") || $test$plusargs("FIRMWARE_PREVIEW")) begin
            firmware_hold=1;firmware_linked=1;firmware_state=3;
            firmware_active_port=1;firmware_flags=8'h0f;
            enabled=0;valid=0;
        end
        if($value$plusargs("CAPTURE_FRAME=%d",capture_frame))begin
            if(capture_frame<1 || capture_frame>(controller_presence_test?9:(adapter_port_test || input_banner_test)?5:3))
                $fatal(1,"CAPTURE_FRAME is outside the completed scenario frames");
        end
        if ($value$plusargs("CAPTURE=%s",capture_path)) begin
            ppm=$fopen(capture_path,"wb");
            if(ppm==0)$fatal(1,"cannot open frame capture %s",capture_path);
            $fwrite(ppm,"P6\n640 480\n255\n");
        end
        if ($value$plusargs("RECONNECT_CAPTURE=%s",reconnect_capture_path)) begin
            if(!controller_presence_test)$fatal(1,"RECONNECT_CAPTURE requires CONTROLLER_PRESENCE");
            reconnect_ppm=$fopen(reconnect_capture_path,"wb");
            if(reconnect_ppm==0)$fatal(1,"cannot open reconnect capture %s",reconnect_capture_path);
            $fwrite(reconnect_ppm,"P6\n640 480\n255\n");
        end
        repeat(5) @(negedge clk);
        reset=0;
    end

    // The test observes the public video interface. Raster position is a
    // test-side count of accepted pixels, never the DUT's internal counters.
    always @(posedge clk) if (!$test$plusargs("LAB13_MODES")) begin
        sample_pixel=ce_pixel;
        clocks=clocks+1;
        #1;
        if((^{red,green,blue,hsync,vsync,de})===1'bx)
            $fatal(1,"unknown pixel/sync at frame=%d x=%d y=%d",frame,x,y);
        if(!sample_pixel) begin
            if({red,green,blue,hsync,vsync,de}!==
               {previous_rgb,previous_hs,previous_vs,previous_de})
                $fatal(1,"video outputs changed outside CE_PIXEL");
        end else begin
            if(last_pixel_clock>=0 && clocks-last_pixel_clock!=2)
                $fatal(1,"pixel enable is not 25MHz at a 50MHz input");
            last_pixel_clock=clocks;
            if(hsync!==!(x>=656 && x<752) ||
               vsync!==!(y>=490 && y<492) || de!==(x<640 && y<480))
                $fatal(1,"raster mismatch frame=%d x=%d y=%d hs=%b vs=%b de=%b",
                    frame,x,y,hsync,vsync,de);
            if(!de && {red,green,blue}!==24'd0)$fatal(1,"nonblack blanking");
            if(!hsync)hs_low=hs_low+1;
            if(!vsync)vs_low=vs_low+1;
            if(de) begin
                active_pixels=active_pixels+1;
                if(frame==capture_frame && ppm!=0)$fwrite(ppm,"%c%c%c",red,green,blue);
                if(frame==9 && reconnect_ppm!=0)$fwrite(reconnect_ppm,"%c%c%c",red,green,blue);
                if(frame>=1) begin
                    if(auto_maps_test && y>=88 && y<152 && {red,green,blue}==24'h59d8db)begin
                        if(x>=80 && x<240)snes_cyan1=snes_cyan1+1;
                        if(x>=400 && x<560)begin
                            if(x<519 || x>527 || y<106 || y>114)
                                $fatal(1,"P2 FW3 highlighted outside X");
                            snes_cyan2=snes_cyan2+1;
                        end
                    end
                    if(controller_presence_test && y>=88 && y<152 && x>=16 && x<304)begin
                        controller_region_hash=(controller_region_hash*64'd1099511628211)^{40'd0,red,green,blue};
                        if(frame==2 || frame==3)begin
                            if({red,green,blue}!==
                               (expected_empty_glyph[7-(x&7)]?24'h7f98aa:24'h182634))
                                $fatal(1,"stale LLAPI body/RAW grid at frame%0d pixel%0d,%0d: %h",frame,x,y,{red,green,blue});
                            empty_controller_checks=empty_controller_checks+1;
                        end
                    end
                    if(controller_presence_test && (frame==2 || frame==3 || frame==9) &&
                       y>=48 && y<64 && x>=48 && x<240)begin
                        if({red,green,blue}!==
                           (expected_presence_title_glyph[7-(x&7)]?
                            (frame==9?24'h59d8db:24'h7f98aa):24'h182634))
                            $fatal(1,"stale LLAPI identity at frame%0d pixel%0d,%0d",frame,x,y);
                        if(frame==9)reconnected_title_checks=reconnected_title_checks+1;
                        else empty_title_checks=empty_title_checks+1;
                    end
                    if(input_banner_test && y>=32 && y<40 && x>=376 && x<640)begin
                        if({red,green,blue}!==
                           (expected_input_glyph[7-(x&7)]?24'h7f98aa:24'h101923))
                            $fatal(1,"incorrect selected-input banner frame%0d at %0d,%0d: %h",frame,x,y,{red,green,blue});
                        input_banner_checks=input_banner_checks+1;
                    end
                    // Inspect the public RGB output at every raw lamp, including
                    // the high16 bits absent from the old static silhouettes.
                    if(y==155 && ((x>=16 && x<272 && (x-16)%8==0) ||
                                   (x>=336 && x<592 && (x-336)%8==0))) begin
                        lamp_port=x>=320?1:0;
                        lamp_index=(x-(lamp_port?336:16))/8;
                        expected_port_buttons=expected_buttons[lamp_port];
                        expected_lamp=expected_unavailable[lamp_port]?24'h101820:
                            valid[lamp_port] && expected_port_buttons[lamp_index]?24'h59d8db:24'h314757;
                        if({red,green,blue}!==expected_lamp)
                            $fatal(1,"raw lamp P%0d bit%0d frame%0d got%h expected%h",lamp_port+1,lamp_index,frame,{red,green,blue},expected_lamp);
                        lamp_checks=lamp_checks+1;
                    end
                    if(y>=432 && y<472 && x>=16 && x<632)
                        firmware_hash=(firmware_hash*64'd1099511628211)^{40'd0,red,green,blue};
                    if(y>=40 && y<424 && x>=8 && x<312) begin
                        // Only the adapter's eight-character name is allowed
                        // to change on P1; verify its literal glyphs separately.
                        if(!(adapter_port_test && y>=168 && y<176 && x>=16 && x<80))
                            left_hash=(left_hash*64'd1099511628211)^{40'd0,red,green,blue};
                        if({red,green,blue}!=24'h182634)card_pixels=card_pixels+1;
                    end
                    if(adapter_port_test && y>=168 && y<176 && x>=16 && x<80)begin
                        if({red,green,blue}!==
                           (expected_adapter_glyph[7-(x&7)]?24'h59d8db:24'h182634))
                            $fatal(1,"incorrect adapter label pixel frame%0d at %0d,%0d",frame,x,y);
                        adapter_label_checks=adapter_label_checks+1;
                    end
                    if(y>=40 && y<424 && x>=328 && x<632)
                        right_hash=(right_hash*64'd1099511628211)^{40'd0,red,green,blue};
                    // Inspect the entire unavailable card, not just its raw
                    // lamps. No stale sprite, axis bar or active test colour
                    // may survive the muted text/background/border palette.
                    if((adapter_port_test || $test$plusargs("SNAC_SINGLE")) && expected_unavailable[1] &&
                       y>=40 && y<424 && x>=328 && x<632)begin
                        if({red,green,blue}!==24'h101820 &&
                           {red,green,blue}!==24'h24313b &&
                           {red,green,blue}!==24'h74818c)
                            $fatal(1,"unavailable P2 leaked an active pixel at %0d,%0d: %h",x,y,{red,green,blue});
                        shade_pixels=shade_pixels+1;
                    end
                    if(y>=8 && y<24 && x>=16 && x<96 &&
                       {red,green,blue}==24'h59d8db)title_pixels=title_pixels+1;
                    if(y>=184 && y<216 && x>=8 && x<312 &&
                       {red,green,blue}!=24'h182634)button_pixels=button_pixels+1;
                    if(y>=224 && y<272 && x>=8 && x<312 &&
                       {red,green,blue}!=24'h182634)axis_pixels=axis_pixels+1;
                end
            end
            // A mid-frame P2 change must not tear the current frame.
            if(!adapter_port_test && !input_banner_test && !controller_presence_test && frame==2 && x==400 && y==240) begin
                buttons[1]=auto_maps_test?32'd0:32'h04000001;
                analog[1]=72'h08000080808080ff00;
                report_count[1]=32'd4294967295;
                if(firmware_hold)begin
                    firmware_state=4;firmware_progress=37;
                end
            end
            // Flip the adapter in the middle of the visible frame. Like the
            // input report, availability and adapter labels are a snapshot.
            if(adapter_port_test && frame==2 && x==400 && y==240)begin
                port_unavailable=2;llapi_gpa=1;
            end
            if(adapter_port_test && frame==3 && x==400 && y==240)begin
                buttons[1]=0;analog[1]=72'h08000080808080ff00;
                report_count[1]=32'hffffffff;rumble_busy[1]=1;rumble_active[1]=1;
                autofire_enabled[1]=1;autofire_running[1]=1;autofire_output[1]=1;
            end
            // Change the selected sources after the frame snapshot but BEFORE
            // the status line is drawn. The old selection must remain intact
            // for this frame; the next frame must show the new literal label.
            if(input_banner_test && x==400 && y==16)begin
                case(frame)
                    1:source_usb=2;
                    2:source_usb=3;
                    3:begin
                        source_usb=2;source_snac=1;user_mode_snac=1;
                        snac_configuration_ok=1;snac_supported_ports=3;
                    end
                    4:begin
                        source_usb=0;source_snac=0;user_mode_snac=0;
                        llapi_gpa=1;port_unavailable=2;
                    end
                endcase
            end
            // The input validity is supplied by the already-qualified LLAPI
            // host. Deliberately retain its old type/manual guide while invalid
            // to prove that neither can keep a disconnected sprite visible.
            if(controller_presence_test && x==400 && y==16)begin
                case(frame)
                    1:valid[0]=0;
                    2:effective_profile[0]=1; // Explicit RAW guide while invalid.
                    3:begin enabled[0]=0;effective_profile[0]=3;end // Includes OSD suspend.
                    4:begin enabled[0]=1;firmware_hold=1;end
                    5:begin firmware_hold=0;switch_pending[0]=1;end
                    6:begin switch_pending[0]=0;source_usb[0]=1;end
                    7:begin
                        source_usb[0]=0;source_snac[0]=1;user_mode_snac=1;
                        snac_configuration_ok=1;snac_supported_ports=3;
                    end
                    8:begin
                        source_snac[0]=0;user_mode_snac=0;valid[0]=1;manual_selected[0]=0;
                        controller_type[0]=19;effective_profile[0]=12;layout_kind[0]=2;
                        controller_name[0]="NINTENDO 64             ";guide_name[0]="NINTENDO 64     ";
                    end
                endcase
            end
            // Reset the display in vertical blank; timing must keep running.
            if(!adapter_port_test && !input_banner_test && !controller_presence_test && frame==3 && x==100 && y==500)reset=1;
            if(!adapter_port_test && !input_banner_test && !controller_presence_test && frame==3 && x==120 && y==500)reset=0;
            if(x==799) begin
                x=0;
                if(y==524) begin
                    if(active_pixels!=640*480 || hs_low!=96*525 || vs_low!=2*800)
                        $fatal(1,"wrong frame geometry %d/%d/%d",active_pixels,hs_low,vs_low);
                    if(frame>=1 && (title_pixels<30 || card_pixels<3000 ||
                                   button_pixels<500 || axis_pixels<500))
                        $fatal(1,"missing title/card/raw buttons/axes graphics");
                    if(auto_maps_test && frame>=1)begin
                        // SNES A+B+X+Y+R is identical in both references.
                        // A lone B03 stays raw in Auto. P2 lights X until release.
                        if(snes_cyan1!=(frame==1 ? 294 : 0) || snes_cyan2!=(frame<3 ? 60 : 0))
                            $fatal(1,"SNES frame %0d cyan pixels P1 %0d P2 %0d",frame,snes_cyan1,snes_cyan2);
                        snes_cyan1=0;snes_cyan2=0;
                        if(frame==3)$display("PASS SNES Auto 0x8f, disputed B03, P2 FW3 held X and release");
                    end
                    if(frame==capture_frame && $test$plusargs("CAPTURE_ONLY"))begin
                        if(ppm!=0)$fclose(ppm);
                        $display("CAPTURE frame %0d complete: deterministic RTL frame; full regression is a separate run",capture_frame);
                        $finish;
                    end
                    if(frame==1) begin
                        baseline_left=left_hash;baseline_right=right_hash;
                        baseline_firmware=firmware_hash;
                        if(!adapter_port_test && !input_banner_test && !controller_presence_test)begin
                            buttons[0]=auto_maps_test?32'd8:32'h090003af;
                            analog[0]=72'h08000080c02080ff00;
                            autofire_enabled[0]=1;autofire_armed[0]=1;
                            autofire_running[0]=1;autofire_output[0]=1;
                            autofire_count[0]=42;
                        end
                    end
                    if(!adapter_port_test && !input_banner_test && !controller_presence_test && frame==2) begin
                        if(left_hash==baseline_left || right_hash!=baseline_right)
                            $fatal(1,"P1 update changed P2 or was not displayed");
                        changed_left=left_hash;
                        if(firmware_hold && firmware_hash!=baseline_firmware)
                            $fatal(1,"firmware helper state tore the current display frame");
                    end
                    if(!adapter_port_test && !input_banner_test && !controller_presence_test && frame==3) begin
                        if(left_hash!=changed_left || right_hash==baseline_right)
                            $fatal(1,"frame snapshot/P2 update isolation failed");
                        if(ppm!=0)$fclose(ppm);
                        if(firmware_hold && firmware_hash==baseline_firmware)
                            $fatal(1,"firmware state/progress change was not displayed");
                        if(lamp_checks!=192)$fatal(1,"missing raw lamp coverage %0d",lamp_checks);
                        $display("PASS video: raster,25MHz CE,blanking,reset,frame snapshots,port isolation,firmware footer mode=%b",firmware_hold);
                        $finish;
                    end
                    if(input_banner_test && frame==5)begin
                        if(input_banner_checks!=5*33*8*8)
                            $fatal(1,"missing selected-input banner coverage: %0d",input_banner_checks);
                        if(ppm!=0)$fclose(ppm);
                        $display("PASS video input banner: native/mixed USB/both USB/SNAC/GPA unavailable, literal RGB glyphs, frame-coherent selection");
                        $finish;
                    end
                    if(controller_presence_test)begin
                        case(frame)
                            1:live_controller_hash=controller_region_hash;
                            2:begin
                                if(controller_region_hash==live_controller_hash)$fatal(1,"LLAPI invalid state kept its controller image");
                                empty_controller_hash=controller_region_hash;
                            end
                            3:if(controller_region_hash!=empty_controller_hash)$fatal(1,"RAW guide bypassed INSERT CONTROLLER");
                            4,5,6,7,8:if(controller_region_hash==empty_controller_hash)
                                $fatal(1,"intentional pause or USB/SNAC falsely showed INSERT CONTROLLER in frame%0d",frame);
                            9:begin
                                if(controller_region_hash==empty_controller_hash || controller_region_hash==live_controller_hash)
                                    $fatal(1,"new LLAPI controller did not replace the old/waiting artwork");
                                if(empty_controller_checks!=2*288*64 || empty_title_checks!=2*192*16 || reconnected_title_checks!=192*16)
                                    $fatal(1,"incomplete controller presence RGB coverage");
                                if(ppm!=0)$fclose(ppm);
                                if(reconnect_ppm!=0)$fclose(reconnect_ppm);
                                $display("PASS video controller presence: stale manual/RAW art cleared, literal insert prompt, paused/USB/SNAC preserved, fresh controller redetected, frame coherence");
                                $finish;
                            end
                        endcase
                    end
                    if(adapter_port_test && frame>=2)begin
                        if(left_hash!=baseline_left)$fatal(1,"P2 adapter change altered the live P1 panel");
                        case(frame)
                            2:if(right_hash!=baseline_right)$fatal(1,"adapter selection tore the current P2 frame");
                            3:begin
                                if(right_hash==baseline_right)$fatal(1,"GPA P2 remained visually active");
                                shaded_right=right_hash;
                            end
                            4:begin
                                if(right_hash!=shaded_right)$fatal(1,"stale buttons/axes/tests changed the shaded P2 card");
                                if(shade_pixels!=2*304*384)$fatal(1,"incomplete shaded-card RGB coverage: %0d",shade_pixels);
                                // Restore the original two-port sample; the
                                // entire P2 panel must return byte-for-byte.
                                port_unavailable=0;llapi_gpa=0;
                                buttons[1]=32'hffffffff;analog[1]=72'h080000808080808080;
                                report_count[1]=5678;rumble_busy[1]=0;rumble_active[1]=0;
                                autofire_enabled[1]=0;autofire_running[1]=0;autofire_output[1]=0;
                            end
                            5:begin
                                if(right_hash!=baseline_right)$fatal(1,"BlisSTer two-port image did not return after GPA");
                                if(lamp_checks!=320)$fatal(1,"missing adapter raw-lamp coverage: %0d",lamp_checks);
                                if(adapter_label_checks!=5*64*8)$fatal(1,"missing literal adapter-label coverage: %0d",adapter_label_checks);
                                if(ppm!=0)$fclose(ppm);
                                $display("PASS video adapters: raster/CE, frame-coherent BlisSTer->GPA->BlisSTer, full shaded RGB, stale buttons/axes/tests hidden, P1 isolation");
                                $finish;
                            end
                        endcase
                    end
                    frame=frame+1;y=0;
                    expected_buttons=buttons;
                    expected_unavailable=port_unavailable;
                    expected_gpa=llapi_gpa;
                    active_pixels=0;hs_low=0;vs_low=0;
                    left_hash=0;right_hash=0;
                    firmware_hash=0;
                    controller_region_hash=0;
                    card_pixels=0;title_pixels=0;button_pixels=0;axis_pixels=0;
                end else y=y+1;
            end else x=x+1;
        end
        previous_rgb={red,green,blue};
        previous_hs=hsync;previous_vs=vsync;previous_de=de;
    end
    initial begin
        if($test$plusargs("CONTROLLER_PRESENCE"))#185000000;
        else #105000000;
        $fatal(1,"video testbench timeout");
    end

    // Fast targeted checks of the actual renderer's address and text paths.
    // The existing full-frame tests still run unchanged in Diagnostic.
    reg [9:0] probe_x=0,probe_y=0;
    task probe(input integer xx, yy);
        begin probe_x=xx; probe_y=yy; #1; end
    endtask
    task snapshot(input [1:0] mode);
        begin
            @(negedge clk); display_mode=mode;
            probe(0,0);
            @(posedge clk); #1;
            probe(8,40);
        end
    endtask
    initial if($test$plusargs("LAB13_MODES")) begin
        wait(!reset); @(negedge clk);
        force dut.hcount=probe_x;
        force dut.vcount=probe_y;
        force dut.pixel_phase=1'b0;
        buttons[0]=32'h1; buttons[1]=0;
        snapshot(1);
        if(dut.s_display_mode!==1) $fatal(1,"Classic snapshot");
        probe(100,110);
        if(!dut.art_region || dut.art_local_x!==50 || dut.art_local_y!==7) $fatal(1,"Classic scale P1");
        probe(101,111);
        if(dut.art_local_x!==50 || dut.art_local_y!==7) $fatal(1,"Classic duplication");
        probe(420,110);
        if(!dut.art_region || dut.art_local_x!==50 || dut.art_local_y!==7 || !dut.art_port_select) $fatal(1,"Classic P2");
        probe(100,224);
        if(dut.art_region) $fatal(1,"Classic art bounds");
        probe(32,256);
        if(dut.background!==24'h59D8DB) $fatal(1,"Classic pressed grid");
        probe(352,256);
        if(dut.background!==24'h314757) $fatal(1,"Classic P2 isolation");
        display_mode=2;
        @(posedge clk); #1;
        if(dut.s_display_mode!==1) $fatal(1,"midframe mode change");
        performance_ready=1;
        performance_min[0]=400; performance_mean[0]=500;
        performance_max[0]=600; performance_jitter[0]=200;
        snapshot(2);
        if(dut.s_display_mode!==2 || dut.s_performance_ready!==1) $fatal(1,"Performance snapshot");
        probe(24,240);
        if(dut.background!==24'h59D8DB) $fatal(1,"Performance bar");
        probe(100,240);
        if(dut.background!==24'h314757) $fatal(1,"Performance bar cap");
        probe(344,240);
        if(dut.background!==24'h314757) $fatal(1,"Performance P2 not ready");
        repeat_ready=1;repeat_regular=1;repeat_period[0]=50000;repeat_rate[0]=20;
        snapshot(2);
        if(dut.s_repeat_ready!==1 || dut.s_repeat_regular!==1) $fatal(1,"Repeat snapshot");
        if(dut.metrics[21]!==50000 || dut.metrics[22]!==20) $fatal(1,"Repeat measurement");
        performance_analog=1;stick_state[0]=3;stick_dx[0]=4;stick_dy[0]=3;stick_sectors[0]=8'h05;
        stick_min_sq[0]=9800;stick_max_sq[0]=10000;
        snapshot(2);
        if(!dut.s_performance_analog || dut.metrics[17]!==4 || dut.metrics[20]!==10000)
            $fatal(1,"Analog snapshot");
        probe(32,288);if(dut.background!==24'h59D8DB)$fatal(1,"Analog first sector");
        probe(64,288);if(dut.background!==24'h314757)$fatal(1,"Analog second sector");
        probe(96,288);if(dut.background!==24'h59D8DB)$fatal(1,"Analog third sector");
        probe(352,288);if(dut.background!==24'h314757)$fatal(1,"Analog P2 isolation");
        performance_analog=0;
        snapshot(3);
        if(dut.s_display_mode!==0) $fatal(1,"Reserved mode fallback");
        probe(100,110);
        if(!dut.art_region || dut.art_local_x!==20 || dut.art_local_y!==22) $fatal(1,"Diagnostic scale");
        source_usb=2;usb_visual[1]=1; snapshot(1);
        probe(420,110); if(dut.view_art_id!==84) $fatal(1,"USB PS4 art");
        usb_visual[1]=2;snapshot(1);if(dut.art_id[1]!==85)$fatal(1,"USB PS5 art");
        usb_visual[1]=3;snapshot(1);if(dut.art_id[1]!==86)$fatal(1,"USB Xbox art");
        usb_visual[1]=4;snapshot(1);if(dut.art_id[1]!==87)$fatal(1,"USB Switch art");
        usb_visual[1]=7;snapshot(1);if(dut.art_id[1]!==1)$fatal(1,"USB reserved style");
        source_usb=0;port_unavailable=2; snapshot(1);
        probe(420,110);
        if(dut.art_region) $fatal(1,"Classic unavailable P2");
        probe(352,256);
        if(dut.background!==24'h101820) $fatal(1,"Classic unavailable panel");
        valid=0; port_unavailable=0; snapshot(1);
        probe(100,110);
        if(dut.art_region) $fatal(1,"Classic stale LLAPI art");
        release dut.hcount;release dut.vcount;release dut.pixel_phase;
        $display("PASS 1.3 views: frame snapshot, 2x address, independent raw grid, performance bar, fallback, unavailable and disconnect");
        $finish;
    end

endmodule
