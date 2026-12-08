// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Canonical native reports -> selected family -> real exported ROM pixels.
// Independent protocol masks exercise every supported physical button, release
// and invalidation; a picture alone must not count as a working input map.
`timescale 1ns/1ps
`include "Utilities/LLAPI-Tool/rtl/llapi_controller_art_catalog.svh"
module snac_art_tb;
    localparam integer ART_COUNT=`LLAPI_CONTROLLER_ART_COUNT;
    localparam PIXEL_FILE="Utilities/LLAPI-Tool/rtl/controller_art_pixels.mem";
    localparam META_FILE="Utilities/LLAPI-Tool/rtl/controller_art_metadata.hex";
    localparam [23:0] DIGITAL=24'h59d8db;
    localparam [71:0] NEUTRAL=72'hff8080008080008080;
    reg clk=0; always #10 clk=~clk;
    reg reset=1,start=0;
    reg [3:0] protocol=0;
    reg [1:0] adapter=0,valid=3;
    reg [7:0] native_id=8'h73;
    reg [31:0] raw_buttons=0;
    reg [71:0] raw_analog=NEUTRAL;
    wire [5:0] profile;
    wire [6:0] selected_art;
    wire known;
    wire [767:0] button_labels;
    wire [287:0] axis_labels;
    wire [31:0] decoded_controls,decoded_present;
    wire [63:0] decoded_axes;
    wire [7:0] decoded_axes_present;
    llapi_snac_map map (
        .protocol(protocol),.adapter(adapter),.bank(1'b0),.valid(valid[0]),.native_id(native_id),
        .controller_name(),.cable_name(),.guide_name(),.effective_profile(profile),
        .art_id(selected_art),.button_labels(button_labels),.axis_labels(axis_labels),.mapping_known(known)
    );
    llapi_diagram_state decoder (
        .clk(clk),.reset(reset),.start(start),.valid(valid[0]),.source_usb(1'b0),.source_snac(1'b1),
        .effective_profile(profile),.layout_kind(4'd2),.buttons(raw_buttons),
        .button_labels(button_labels),.axis_labels(axis_labels),.adjusted_analog(raw_analog),
        .busy(),.controls(decoded_controls),.present(decoded_present),
        .axes(decoded_axes),.axes_present(decoded_axes_present)
    );
    wire [1:0][6:0] art_id={selected_art,selected_art};
    wire [1:0][5:0] profile_pair={profile,profile};
    wire [1:0] mapping_known={known,known};
    wire [1:0][31:0] controls={decoded_controls,decoded_controls},present={decoded_present,decoded_present};
    wire [1:0][63:0] axes={decoded_axes,decoded_axes};
    wire [1:0][7:0] axes_present={decoded_axes_present,decoded_axes_present};
    reg request=0,enable=0,port_select=0;
    reg [7:0] pixel_x=0;
    reg [5:0] pixel_y=0;
    wire opaque,busy;
    wire [23:0] color;
    llapi_controller_art dut (.*);

    // The test reads exported asset data to locate visible control regions;
    // it does not inspect a private ROM, state machine or pipeline register.
    reg [4:0] reference_pixels [0:ART_COUNT*10240-1];
    reg [15:0] reference_words [0:ART_COUNT*32-1];
    reg [511:0] reference_metadata [0:ART_COUNT-1];
    reg [24:0] sampled;
    reg [31:0] marker;
    integer art,word_index,cycles,checks=0;
    integer cx,cy,radius,cx2,cy2,radius2,nx,ny,nx2,ny2;

    task automatic require(input condition,input [767:0] message);
        begin
            checks=checks+1;
            if(condition !== 1'b1)
                $fatal(1,"%0s: ports art=%0d/%0d profile=%0d/%0d map=%b valid=%b sampled=%h",
                    message,art_id[0],art_id[1],profile,profile,mapping_known,valid,sampled);
        end
    endtask
    task load_frame;
        begin
            @(negedge clk);start=1;
            @(negedge clk);start=0;
            cycles=0;
            while(busy)begin
                @(negedge clk);cycles=cycles+1;
                if(cycles>300)$fatal(1,"atlas metadata exceeded its frame preparation budget");
            end
        end
    endtask
    task pixel(input integer pp,input integer xx,input integer yy);
        begin
            if(xx<0||xx>=160||yy<0||yy>=64)$fatal(1,"test pixel outside the atlas cell");
            @(negedge clk);request=1;enable=1;port_select=pp;pixel_x=xx;pixel_y=yy;
            @(posedge clk);#1;
            require((^{opaque,color})!==1'bx,"pixel pipeline must not return unknown RGB");
            sampled={opaque,color};
            @(negedge clk);request=0;
        end
    endtask
    function automatic [23:0] released_color(input integer aid,input integer canonical);
        integer slot, palette_index;
        begin
            palette_index=7;
            if(reference_metadata[aid][472])
                for(slot=0;slot<24;slot=slot+1)
                    if(reference_metadata[aid][192+slot*6 +:6]==canonical)
                        palette_index=reference_metadata[aid][400+slot*3 +:3];
            released_color=reference_metadata[aid][palette_index*24 +:24];
        end
    endfunction
    task control_point(input integer aid,input integer canonical,output integer xx,output integer yy);
        integer x,y,texel,slot;
        begin
            xx=-1;yy=-1;
            for(y=0;y<64;y=y+1)for(x=0;x<160;x=x+1)begin
                texel=reference_pixels[aid*10240+y*160+x];
                slot=texel-8;
                if(xx<0 && texel>=8 &&
                   reference_metadata[aid][192+slot*6 +: 6]==canonical)begin
                    xx=x;yy=y;
                end
            end
            if(xx<0)$fatal(1,"art%0d has no visible control zone for canonical%0d",aid,canonical);
        end
    endtask
    task expect_control(input integer pp,input integer canonical,input [23:0] expected_color,
                        input [767:0] message);
        integer xx,yy;
        begin
            control_point(art_id[pp],canonical,xx,yy);
            pixel(pp,xx,yy);
            require(sampled=={1'b1,expected_color},message);
        end
    endtask
    function automatic [31:0] expected_mask(input integer kind);
        case(kind)
            0,5: expected_mask=32'h00000c3f;
            1: expected_mask=32'h00000fff;
            2: expected_mask=32'h0001083f;
            3: expected_mask=32'h000708ff;
            4,10: expected_mask=32'h0000003f;
            6: expected_mask=32'h00030cff;
            7,8: expected_mask=32'h00030bff;
            9: expected_mask=32'h0000001f;
            11: expected_mask=32'h0000ffff;
            12: expected_mask=32'h00034bff;
            default: expected_mask=0;
        endcase
    endfunction
    function automatic [6:0] expected_art(input integer kind);
        case(kind)
            0:expected_art=2;1:expected_art=3;2:expected_art=5;3:expected_art=6;
            4:expected_art=7;5:expected_art=14;6:expected_art=15;
            7:expected_art=8;8:expected_art=9;9:expected_art=24;10:expected_art=22;
            11:expected_art=10;12:expected_art=12;default:expected_art=0;
        endcase
    endfunction
    integer family,button;
    reg [31:0] mask;
    initial begin
        $readmemb(PIXEL_FILE,reference_pixels);
        $readmemh(META_FILE,reference_words);
        for(art=0;art<ART_COUNT;art=art+1)
            for(word_index=0;word_index<32;word_index=word_index+1)
                reference_metadata[art][word_index*16 +:16]=reference_words[art*32+word_index];
        repeat(4)@(negedge clk);reset=0;
        for(family=0;family<=12;family=family+1) begin
            protocol=family;adapter=family==11?1:family==12?2:0;
            raw_buttons=0;valid=3;native_id=8'h73;load_frame();mask=expected_mask(family);
            require(selected_art==expected_art(family),"protocol selects the correct exported body");
            require(present[0]==mask,"only actual protocol buttons may be marked present");
            for(button=0;button<32;button=button+1) if(mask[button]) begin
                raw_buttons=32'd1<<button;load_frame();
                require(controls[0]==(32'd1<<button),"native canonical bit must activate only its physical control");
                expect_control(0,button,DIGITAL,"pressed native button must light on the selected body");
                raw_buttons=0;load_frame();
                expect_control(0,button,released_color(selected_art,button),"released native button must clear its body zone");
            end
            raw_buttons=mask;valid=0;load_frame();
            require(controls==0,"invalid native snapshot must remove every pressed highlight");
        end
        protocol=11;adapter=1;valid=3;native_id=8'h41;raw_buttons=0;load_frame();
        require(selected_art==57 && present[0]==32'hcfff && axes_present[0]==0,
            "native PSX digital ID selects a stickless body and omits stick clicks/axes");
        native_id=8'h79;load_frame();require(selected_art==11,"native DS2 ID selects DS2 body");
        raw_analog=NEUTRAL;raw_analog[31:24]=8'd219;raw_analog[39:32]=8'd37;load_frame();
        require(axes[0][31:24]==219 && axes[0][39:32]==37,
            "native PSX right stick uses the calibrated dashboard byte order");
        raw_analog[23:16]=91;raw_analog[47:40]=173;load_frame();
        expect_control(0,14,24'hffc07d,"native DS2 L2 pressure is visible without inventing a digital press");
        expect_control(0,15,24'hffc07d,"native DS2 R2 pressure is visible on the separate R2 zone");
        native_id=8'h73;load_frame();
        expect_control(0,14,released_color(10,14),"ordinary DualShock mode must not infer pressure axes");
        protocol=8;native_id=8'h16;raw_analog=NEUTRAL;raw_analog[23:16]=91;raw_analog[47:40]=173;load_frame();
        require(axes[0][23:16]==91 && axes[0][47:40]==173,
            "Saturn3D LT/RT retain the normalized trigger slots");
        native_id=8'h02;load_frame();
        require(axes_present[0]==0,"Saturn3D digital mode must not invent analog samples");
        $display("PASS SNAC art: %0d checks, 13 selected bodies, all physical buttons press/release, native PSX modes, analog slots and invalidation",checks);
        $finish;
    end
    initial begin #20000000;$fatal(1,"SNAC art timeout");end
endmodule
