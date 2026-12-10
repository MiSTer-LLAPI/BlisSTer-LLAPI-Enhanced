// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module diagram_tb;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1,start=0,valid=1,source_usb=0;
    reg [5:0] effective_profile=1;
    reg [3:0] layout_kind=0;
    reg [1:0] firmware_map=0;
    reg [31:0] buttons=0;
    reg [71:0] adjusted_analog=72'h088080008080008080;
    wire [767:0] button_labels;
    wire [287:0] axis_labels;
    wire [31:0] controls,present;
    wire [63:0] axes;
    wire [7:0] axes_present;
    wire busy;
    llapi_controller_map map (
        .effective_profile(effective_profile), .firmware_map(firmware_map),
        .input_source(source_usb?2'd1:2'd0), .button_index(5'd0), .axis_index(4'd0),
        .button_label(),.axis_label(),.cable_name(),.mapping_known(),
        .button_known(),.axis_known(),.source_kind(),.button_labels(button_labels),
        .axis_labels(axis_labels),.button_known_mask(),.axis_known_mask()
    );
    llapi_diagram_state dut(.source_snac(1'b0),.*);
    task capture;
        integer count;
        begin
            @(negedge clk);start=1;
            @(negedge clk);start=0;
            count=0;
            while(busy && count<40)begin @(negedge clk);count=count+1;end
            if(busy || count!=32)$fatal(1,"diagram must finish in32clocks (%0d)",count);
        end
    endtask
    task one_button(input integer raw_bit, slot);
        begin
            buttons=32'b1<<raw_bit;capture();
            if(controls!==(32'b1<<slot))
                $fatal(1,"profile%0d fw%0d raw%0d expectedslot%0d got%h",effective_profile,firmware_map,raw_bit,slot,controls);
            if(!present[slot])$fatal(1,"activebuttonnotpresent");
        end
    endtask
    integer i,fw,profile;
    reg [31:0] held, used_slots;
    initial begin
        repeat(3)@(negedge clk);reset=0;
        // The shipping bug hard-coded these LLAPI controls to zero.
        for(fw=1;fw<=2;fw=fw+1)begin
            effective_profile=11;layout_kind=2;firmware_map=fw;
            one_button(0,4);one_button(1,5);one_button(2,6);one_button(3,7);
            one_button(4,10);one_button(5,11);one_button(6,8);one_button(7,9);
            one_button(8,14);one_button(9,15);one_button(14,12);one_button(15,13);
            for(i=24;i<28;i=i+1)one_button(i,i-24);
        end
        // SNES3.x and4.x document opposite X/Y positions.
        effective_profile=3;layout_kind=1;firmware_map=1;
        one_button(2,6);one_button(3,7);one_button(6,8);one_button(7,9);
        firmware_map=2;one_button(2,7);one_button(3,6);
        // Six-button MD changes C/Z raw positions, not their displayed roles.
        effective_profile=6;firmware_map=1;
        one_button(0,4);one_button(1,5);one_button(2,6);one_button(3,7);
        one_button(4,18);one_button(5,11);one_button(6,17);one_button(7,16);
        firmware_map=2;one_button(6,16);one_button(7,17);
        // N64 C directions and Z are not truncated to a four-button diagram.
        effective_profile=12;layout_kind=2;
        one_button(2,6);one_button(3,7);one_button(8,16);one_button(9,17);one_button(4,14);
        // All12 keypad keys, plus controls outside that bank.
        effective_profile=17;layout_kind=3;
        one_button(0,4);one_button(1,5);one_button(7,6);
        for(i=8;i<20;i=i+1)one_button(i,i+12);
        one_button(4,10);one_button(5,11);
        effective_profile=4;one_button(20,17);one_button(21,16);one_button(23,18);
        // Axis names follow the reference's byte order, including Nunchuk4.x.
        effective_profile=36;layout_kind=2;firmware_map=2;
        buttons=0;adjusted_analog=72'h08000000808000e020;capture();
        if(axes[7:0]!==8'he0 || axes[15:8]!==8'h20 || axes_present!==8'h03)
            $fatal(1,"namedLLAPIaxeswereignoredorswappedincorrectly %h %h",axes,axes_present);
        firmware_map=0;one_button(0,17);one_button(1,16);
        if(axes_present!==0)$fatal(1,"Auto guessed Nunchuk axis order");
        effective_profile=13;one_button(0,4);
        if(axes_present!==8'h3f || present[9:8]!==0)
            $fatal(1,"GameCube Auto lost shared axes or guessed L/R clicks");
        // Generic USB: every logical direction/button including L3/R3/L2/R2.
        source_usb=1;effective_profile=1;layout_kind=2;
        for(i=0;i<16;i=i+1)one_button(i,i);
        buttons=32'hffff0000;capture();
        if(controls!==0 || present!==32'h0000ffff)
            $fatal(1,"USBhighbitsinventphysicalroles");
        adjusted_analog=72'h08a090e0d0c0b02010;capture();
        if(axes[47:0]!==48'he0d0c0b02010 || axes_present!==8'h7f)
            $fatal(1,"USBanalog/triggermapping %h %h",axes,axes_present);
        // Inputs changing between snapshots must not tear the controls.
        buttons=1;capture();held=controls;buttons=32'hffff;
        repeat(5)@(negedge clk);
        if(controls!==held)$fatal(1,"diagramchangedoutsidecapture");
        // Auto lights only shared slots even when the other bits are high.
        source_usb=0;effective_profile=11;firmware_map=0;one_button(14,12);
        effective_profile=6;buttons=32'hffffffff;capture();
        if(controls!==32'h000408ff || present!==32'h000408ff)
            $fatal(1,"MD6 Auto must leave C/Z unassigned");
        effective_profile=3;layout_kind=1;
        one_button(0,4);one_button(1,5);one_button(4,10);one_button(5,11);
        one_button(6,8);one_button(7,9);
        for(i=2;i<=3;i=i+1)begin
            buttons=32'b1<<i;capture();
            if(controls!==0 || present!==32'h00000f3f)$fatal(1,"Auto guessed SNES X/Y");
        end
        firmware_map=1;one_button(3,7);capture();
        if(controls!==32'h80)$fatal(1,"held SNES X lost its highlight");
        valid=0;capture();
        if(controls!==0)$fatal(1,"staleinputlitdisconnecteddiagram");
        valid=1;firmware_map=0;buttons=0;capture();
        if(controls!==0 || present[7:6]!==0)$fatal(1,"reconnect retained previous X/Y state");
        one_button(1,5);
        // Catch distinct documented controls aliasing one schematic button,
        // e.g. Jaguar A/B and Pippin colour/shape buttons. Unmapped raw controls
        // remain independently visible in the renderer's32-lamp bank.
        for(profile=1;profile<=56;profile=profile+1)begin
            effective_profile=profile;
            layout_kind=(profile==4 || profile==17 || profile==18 || profile==19 ||
                         profile==20 || profile==21 || profile==23)?3:2;
            for(fw=0;fw<3;fw=fw+1)begin
                firmware_map=fw;used_slots=0;
                for(i=0;i<24;i=i+1)begin
                    buttons=32'b1<<i;capture();
                    if((controls & used_slots)!=0)
                        $fatal(1,"distinct buttons alias profile%0d fw%0d raw%0d slotmask%h",profile,fw,i,controls);
                    used_slots=used_slots|controls;
                end
            end
        end
        $display("PASS diagram: PSX/SNES/MD6/N64/keypad/FW3vs4/LLAPIaxes/genericUSB/capture/invalidation");
        $finish;
    end
    initial begin #10000000;$fatal(1,"diagramtimeout");end
endmodule
