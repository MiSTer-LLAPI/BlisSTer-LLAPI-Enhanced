// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Observe pixels from the real atlas after the production label decoder.
// This checks physical sticks/trigger zones without forcing DUT internals or
// deriving button events from analog samples. Geometry comes from the atlas;
// raw-byte identities and expected responses are independent protocol cases.
`timescale 1ns/1ps
`ifdef LLAPI_TEST_SIMULATION
`include "Utilities/LLAPI-Tool/rtl/llapi_controller_art_catalog.svh"
`else
`include "rtl/llapi_controller_art_catalog.svh"
`endif
module art_axes_tb;
    localparam integer ART_COUNT=`LLAPI_CONTROLLER_ART_COUNT;
`ifdef LLAPI_TEST_SIMULATION
    localparam PIXEL_FILE="Utilities/LLAPI-Tool/rtl/controller_art_pixels.mem";
    localparam META_FILE="Utilities/LLAPI-Tool/rtl/controller_art_metadata.hex";
`else
    localparam PIXEL_FILE="rtl/controller_art_pixels.mem";
    localparam META_FILE="rtl/controller_art_metadata.hex";
`endif
    localparam [23:0] DIGITAL=24'h59d8db, RIGHT_STICK=24'hf17fa6, ANALOG=24'hffc07d;
    localparam [71:0] NEUTRAL=72'h080000008080008080;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1,start=0;
    reg [1:0][6:0] art_id={7'd12,7'd10};
    reg [1:0][5:0] profile={6'd12,6'd10};
    reg [1:0][1:0] firmware_map={2'd2,2'd2};
    reg [1:0] source_usb=0,valid=3;
    reg [1:0][31:0] raw_buttons=0;
    reg [1:0][71:0] raw_analog={NEUTRAL,NEUTRAL};
    wire [1:0] mapping_known;
    wire [1:0][767:0] button_labels;
    wire [1:0][287:0] axis_labels;
    wire [1:0][31:0] controls,present;
    wire [1:0][63:0] axes;
    wire [1:0][7:0] axes_present;
    genvar p;
    generate for(p=0;p<2;p=p+1)begin: ports
        llapi_controller_map map (
            .effective_profile(profile[p]), .firmware_map(firmware_map[p]),
            .input_source({1'b0,source_usb[p]}), .button_index(5'd0), .axis_index(4'd0),
            .button_labels(button_labels[p]), .axis_labels(axis_labels[p]),
            .mapping_known(mapping_known[p])
        );
        llapi_diagram_state decoder (
            .clk(clk), .reset(reset), .start(start), .valid(valid[p]),
            .source_usb(source_usb[p]), .source_snac(1'b0),
            .effective_profile(profile[p]), .layout_kind(4'd2),
            .buttons(raw_buttons[p]), .button_labels(button_labels[p]),
            .axis_labels(axis_labels[p]), .adjusted_analog(raw_analog[p]),
            .controls(controls[p]), .present(present[p]), .axes(axes[p]),
            .axes_present(axes_present[p])
        );
    end endgenerate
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
                    message,art_id[0],art_id[1],profile[0],profile[1],mapping_known,valid,sampled);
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
    task axis_geometry(input integer aid,input integer which,input integer x_axis,input integer y_axis,
                       output integer xx,output integer yy,output integer rr);
        reg [31:0] entry;
        begin
            entry=reference_metadata[aid][336+which*32 +: 32];
            require(entry[21:18]==x_axis && entry[25:22]==y_axis && entry[17:14]!=0,
                    "atlas stick must name its documented canonical axes");
            xx=entry[7:0];yy=entry[13:8];rr=entry[17:14];
            require(xx>=rr && xx+rr<160 && yy>=rr && yy+rr<64,
                    "stick travel must stay inside its atlas cell");
        end
    endtask
    task expect_marker(input integer pp,input integer xx,input integer yy,input [23:0] expected_color,
                       input [767:0] message);
        begin
            pixel(pp,xx,yy);
            require(sampled=={1'b1,expected_color},message);
        end
    endtask

    initial begin
        $readmemb(PIXEL_FILE,reference_pixels);
        $readmemh(META_FILE,reference_words);
        for(art=0;art<ART_COUNT;art=art+1)
            for(word_index=0;word_index<32;word_index=word_index+1)
                reference_metadata[art][word_index*16 +: 16]=reference_words[art*32+word_index];
        repeat(4)@(negedge clk);reset=0;
        load_frame();

        // PSX LX/LY and RX/RY use bytes0/1 and3/4. N64 has ST-X/ST-Y0/1.
        axis_geometry(10,0,0,1,cx,cy,radius);
        axis_geometry(10,1,3,4,cx2,cy2,radius2);
        expect_marker(0,cx,cy,DIGITAL,"PSX left stick is centered");
        expect_marker(0,cx2,cy2,RIGHT_STICK,"PSX right stick is centered");
        axis_geometry(12,0,0,1,nx,ny,nx2);
        expect_marker(1,nx,ny,DIGITAL,"N64 stick is centered");
        require(reference_metadata[12][368+14 +: 4]==0,"N64 cannot invent a second stick");
        raw_analog[0][7:0]=0;raw_analog[0][15:8]=255;
        raw_analog[0][31:24]=255;raw_analog[0][39:32]=0;
        raw_analog[1][7:0]=255;raw_analog[1][15:8]=0;
        expect_marker(0,cx,cy,DIGITAL,"new transport samples must not tear the current frame");
        load_frame();
        expect_marker(0,cx-radius,cy+radius-1,DIGITAL,"PSX left stick follows both documented axes");
        expect_marker(0,cx2+radius2-1,cy2-radius2,RIGHT_STICK,"PSX right stick follows both documented axes");
        expect_marker(1,nx+nx2-1,ny-nx2,DIGITAL,"N64 stick follows ST-X/ST-Y");
        pixel(0,cx,cy);require(sampled!={1'b1,DIGITAL},"old PSX center must not retain a stale moving marker");
        pixel(1,nx,ny);require(sampled!={1'b1,DIGITAL},"old N64 center must not retain a stale moving marker");

        // PSX pressure bytes are not documented LT/RT axes in this report.
        raw_analog[0][23:16]=255;raw_analog[0][47:40]=255;
        load_frame();
        expect_control(0,14,released_color(10,14),"unmapped PSX bytes must not activate L2 analog highlighting");
        expect_control(0,15,released_color(10,15),"unmapped PSX bytes must not activate R2 analog highlighting");
        raw_analog[0]=NEUTRAL;raw_buttons[0]=32'h0000c000;
        load_frame();
        expect_control(0,12,DIGITAL,"PSX L3 click must highlight its physical stick disc");
        expect_control(0,13,DIGITAL,"PSX R3 click must highlight its physical stick disc");
        raw_buttons[0]=0;load_frame();
        expect_control(0,12,released_color(10,12),"PSX L3 release restores its disc");
        expect_control(0,13,released_color(10,13),"PSX R3 release restores its disc");

        // GameCube FW3 has both stick pairs and LT/RT but no digital L-C/R-C.
        art_id={7'd30,7'd13};profile={6'd30,6'd13};firmware_map={2'd2,2'd1};
        raw_analog={NEUTRAL,NEUTRAL};raw_buttons=0;load_frame();
        axis_geometry(13,0,0,1,cx,cy,radius);
        axis_geometry(13,1,3,4,cx2,cy2,radius2);
        expect_marker(0,cx,cy,DIGITAL,"GameCube main stick is centered");
        expect_marker(0,cx2,cy2,RIGHT_STICK,"GameCube C-stick is centered");
        raw_analog[0][7:0]=255;raw_analog[0][15:8]=0;
        raw_analog[0][31:24]=0;raw_analog[0][39:32]=255;
        raw_analog[0][23:16]=64;raw_analog[0][47:40]=128;
        load_frame();
        expect_marker(0,cx+radius-1,cy-radius,DIGITAL,"GameCube LX/LY move the main stick");
        expect_marker(0,cx2-radius2,cy2+radius2-1,RIGHT_STICK,"GameCube CX/CY move the C-stick");
        require(!present[0][8] && !present[0][9] && !controls[0][8] && !controls[0][9],
                "FW3 GameCube must not manufacture digital shoulder clicks");
        expect_control(0,8,ANALOG,"GameCube FW3 LT is visible without a digital L-C mapping");
        expect_control(0,9,ANALOG,"GameCube FW3 RT is visible without a digital R-C mapping");
        raw_analog[0][23:16]=0;raw_analog[0][47:40]=0;load_frame();
        expect_control(0,8,released_color(13,8),"GameCube analog L release restores its zone");
        expect_control(0,9,released_color(13,9),"GameCube analog R release restores its zone");
        firmware_map[0]=2;raw_analog[0][23:16]=80;raw_buttons[0]=32'h40;load_frame();
        expect_control(0,8,DIGITAL,"documented GameCube FW4 digital click takes precedence over analog color");
        raw_buttons[0]=0;load_frame();
        expect_control(0,8,ANALOG,"releasing only the digital click retains GameCube analog L response");

        // Classic Controller L/R are analog; ZL/ZR are separate digital buttons.
        raw_analog[1][23:16]=1;load_frame();
        expect_control(1,8,ANALOG,"Wii Classic LT must activate L");
        expect_control(1,14,released_color(30,14),"Wii Classic LT must not activate ZL");
        expect_control(1,9,released_color(30,9),"Wii Classic LT must not activate R");
        raw_buttons[1]=32'h100;load_frame();
        expect_control(1,8,ANALOG,"Wii Classic ZL press leaves analog L distinct");
        expect_control(1,14,DIGITAL,"Wii Classic ZL has its own digital zone");
        raw_buttons[1]=32'h40;load_frame();
        expect_control(1,8,DIGITAL,"Wii Classic L click is distinct from analog travel");
        expect_control(1,14,released_color(30,14),"Wii Classic ZL release restores its zone");
        raw_buttons[1]=0;raw_analog[1][23:16]=0;raw_analog[1][47:40]=127;load_frame();
        expect_control(1,9,ANALOG,"Wii Classic RT must activate R");
        expect_control(1,15,released_color(30,15),"Wii Classic RT must not activate ZR");

        // Generic USB binds LT/RT to14/15, preserving separate L1/R1 controls.
        source_usb[0]=1;art_id[0]=1;profile[0]=1;
        raw_analog[0]=NEUTRAL;raw_buttons[0]=0;raw_analog[0][23:16]=80;load_frame();
        expect_control(0,14,ANALOG,"USB LT must activate the generic L2 zone");
        expect_control(0,8,released_color(1,8),"USB LT must not activate L1");
        expect_control(0,15,released_color(1,15),"USB LT must not activate RT");
        raw_buttons[0]=32'h4000;load_frame();
        expect_control(0,14,DIGITAL,"USB L2 digital bit takes precedence over analog travel");
        raw_buttons[0]=32'h100;load_frame();
        expect_control(0,8,DIGITAL,"USB L1 remains an independent digital control");
        expect_control(0,14,ANALOG,"USB L1 must not erase the independent LT response");
        raw_buttons[0]=0;raw_analog[0][23:16]=0;raw_analog[0][47:40]=255;load_frame();
        expect_control(0,15,ANALOG,"USB RT must activate generic R2");
        expect_control(0,9,released_color(1,9),"USB RT must not activate R1");

        // Dreamcast FW3 also documents trigger axes without digital click bits.
        art_id[1]=29;profile[1]=29;firmware_map[1]=1;
        raw_analog[1]=NEUTRAL;raw_buttons[1]=0;raw_analog[1][23:16]=64;load_frame();
        require(!present[1][8] && !present[1][9],"Dreamcast FW3 must not invent digital trigger clicks");
        expect_control(1,8,ANALOG,"Dreamcast FW3 LT must remain visible");
        expect_control(1,9,released_color(29,9),"Dreamcast LT must not activate R");
        raw_analog[1][23:16]=0;raw_analog[1][47:40]=64;load_frame();
        expect_control(1,8,released_color(29,8),"Dreamcast LT release restores its zone");
        expect_control(1,9,ANALOG,"Dreamcast FW3 RT must remain visible");
        valid[1]=0;load_frame();
        expect_control(1,9,released_color(29,9),"an invalid report must remove analog trigger highlighting");
        valid[1]=1;firmware_map[1]=3;load_frame();
        require(!mapping_known[1],"reserved firmware map has no verified control mapping");
        expect_control(1,9,released_color(29,9),"unknown mapping keeps body but cannot highlight a guessed trigger");

        // Saturn3D is the other explicitly documented analog-shoulder family.
        art_id[1]=9;profile[1]=9;firmware_map[1]=1;
        raw_analog[1]=NEUTRAL;raw_buttons[1]=0;raw_analog[1][23:16]=32;load_frame();
        expect_control(1,8,ANALOG,"Saturn3D LT must activate its documented L zone");
        expect_control(1,9,released_color(9,9),"Saturn3D LT must not activate R");
        $display("PASS art axes: %0d RGB checks, PSX/N64/GC stick movement, frame stability, stick clicks, Wii L-vs-ZL, USB LT-vs-L1, GC/DC FW3 analog triggers and validity/map gates",checks);
        $finish;
    end
    initial begin #20000000;$fatal(1,"art axes test timeout");end
endmodule
