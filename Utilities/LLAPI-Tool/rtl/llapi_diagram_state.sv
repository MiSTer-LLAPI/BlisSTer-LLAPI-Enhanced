// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Translate the already selected, documented display labels into schematic
// controls. This never changes the controller data or sends controller traffic.
// The caller holds a coherent frame snapshot while busy. One label is decoded
// per clock, outside the pixel path; the result is ready before the diagram.
module llapi_diagram_state (
    input wire clk, reset, start, valid, source_usb, source_snac,
    input wire [5:0] effective_profile,
    input wire [3:0] layout_kind,
    input wire [31:0] buttons,
    input wire [767:0] button_labels,
    input wire [287:0] axis_labels,
    input wire [71:0] adjusted_analog,
    output reg busy = 0,
    // 0..3 R/L/D/U; 4..7 S/E/W/N; 8/9 shoulders; 10/11 select/start;
    // 12/13 stick clicks; 14/15 triggers; 16/17 extra face; 18/19 mode/home;
    // 20..31 the documented keypad positions 1..9,*,0,#.
    output reg [31:0] controls = 0,
    output reg [31:0] present = 0,
    // LX, LY, LT, RX, RY, RT, dial1, dial2. Names determine the byte order.
    output reg [63:0] axes = 64'h8080008080008080,
    output reg [7:0] axes_present = 0
);
    reg [4:0] index = 0;
    wire [23:0] button_label = button_labels[index*24 +: 24];
    wire [31:0] axis_label = index < 9 ? axis_labels[index*32 +: 32] : 32'd0;
    wire [5:0] legacy_slot = button_slot(button_label, index, effective_profile, layout_kind, source_usb);
    reg [5:0] slot;
    wire [3:0] axis_slot = axis_position(axis_label);

    // Keep the native canonical-slot bypass outside the legacy label decoder.
    // This adds no wide comparison to the decoder's existing priority tree;
    // the function remains identical to the compiled 1.1 implementation.
    always @* begin
        slot = legacy_slot;
        if (source_snac) begin
            slot = 6'd63;
            if (button_label != "---") slot = {1'b0,index};
        end
    end

    function automatic [5:0] button_slot(
        input [23:0] label,
        input [4:0] raw_index,
        input [5:0] profile,
        input [3:0] layout,
        input usb
    );
        reg sega_order, named;
        begin
            sega_order = profile==5 || profile==6 || profile==8 || profile==9 ||
                         profile==27 || profile==29 || profile==43 || profile==45;
            button_slot = 63;
            named = !(label[23:16]=="B" && label[15:8]>="0" && label[15:8]<="3" &&
                      label[7:0]>="0" && label[7:0]<="9");
            if (usb) begin
                // Main's J1 logical contract is independent of the USB guide.
                if (raw_index<16) button_slot={1'b0,raw_index};
            end else if (raw_index>=24 && raw_index<28)
                button_slot=raw_index-24;
            else if (layout==3 && raw_index>=8 && raw_index<=19 && named)
                button_slot=raw_index+12;
            else if (layout==3 && raw_index<4 && named)
                button_slot=raw_index+4;
            else if (profile==17 && raw_index==7 && label=="A  ")
                button_slot=6;
            else if (profile==34 && named) begin
                // Pippin has coloured faces AND shape-labelled menu buttons;
                // they must not alias each other as PSX shape names would.
                case(raw_index)
                    0,1,2,3: button_slot=raw_index+4;
                    4: button_slot=10;
                    5: button_slot=11;
                    6: button_slot=8;
                    7: button_slot=9;
                    18: button_slot=19;
                    default: begin end
                endcase
            end
            else case (label)
                "CRS", "STH": button_slot=4;
                "CIR", "EST": button_slot=5;
                "SQR", "WST": button_slot=6;
                "TRI", "NTH": button_slot=7;
                "A  ": button_slot=sega_order || profile==16 ? 4 : 5;
                "B  ": button_slot=sega_order || profile==16 ? 5 : 4;
                "X  ": button_slot=sega_order ? 6 : 7;
                "Y  ": button_slot=sega_order ? 7 : 6;
                "C  ": button_slot=profile==16 ? 6 : 16;
                "D  ": button_slot=7;
                "Z  ": button_slot=profile==12 ? 14 : 17;
                "I  ": button_slot=profile==15 || profile==28 ? 4 : 5;
                "II ": button_slot=profile==15 || profile==28 ? 5 : 4;
                "III": button_slot=16;
                "IV ": button_slot=6;
                "V  ": button_slot=7;
                "VI ": button_slot=17;
                "1  ", "FIR", "F1 ", "TOP", "BTL", "RED", "P1 ", "LFT": button_slot=4;
                "2  ", "F2 ", "BTM", "BTR", "BLU", "P2 ", "RGT": button_slot=5;
                "3  ", "GRN", "PUR": button_slot=6;
                "4  ", "YEL": button_slot=7;
                "L  ", "L1 ", "L-C": button_slot=8;
                "R  ", "R1 ", "R-C": button_slot=9;
                "SEL", "-  ", "OPT": button_slot=10;
                "STA", "RUN", "PLY", "P  ", "+  ": button_slot=11;
                "PAU": button_slot=profile==21 ? 18 : 11;
                "L3 ": button_slot=12;
                "R3 ": button_slot=13;
                "L2 ", "ZL ": button_slot=14;
                "R2 ", "ZR ": button_slot=15;
                "C-L", "RLF": button_slot=6;
                "C-D", "RDN": button_slot=7;
                "C-U", "RUP": button_slot=16;
                "C-R", "RRT": button_slot=17;
                "MOD", "RST", "END": button_slot=18;
                "HOM": button_slot=19;
                ".  ": button_slot=17;
                default: begin end
            endcase
        end
    endfunction

    function automatic [3:0] axis_position(input [31:0] label);
        begin
            axis_position=15;
            case(label)
                "LX  ", "ST-X", "DS-X", "BL-X", "J1-X": axis_position=0;
                "LY  ", "ST-Y", "DS-Y", "BL-Y", "J1-Y": axis_position=1;
                "LT  ": axis_position=2;
                "RX  ", "CX  ", "J2-X": axis_position=3;
                "RY  ", "CY  ", "J2-Y": axis_position=4;
                "RT  ": axis_position=5;
                "DIAL", "PD-1", "PADL": axis_position=6;
                "PD-2": axis_position=7;
                default: begin end
            endcase
        end
    endfunction

    always @(posedge clk) begin
        if (reset) begin
            busy<=0; index<=0; controls<=0; present<=0;
            axes<=64'h8080008080008080; axes_present<=0;
        end else if (start) begin
            busy<=1; index<=0; controls<=0; present<=0;
            axes<=64'h8080008080008080; axes_present<=0;
        end else if (busy) begin
            if (slot<32) begin
                present[slot]<=1;
                // OR supports documented aliases without an unpressed alias
                // clearing a previously observed press in this same frame.
                controls[slot]<=controls[slot] | (valid && buttons[index]);
            end
            if (index<9 && axis_slot<8) begin
                axes_present[axis_slot]<=1;
                if (valid) axes[axis_slot*8 +: 8]<=adjusted_analog[index*8 +: 8];
            end
            if (index==31) busy<=0;
            else index<=index+1'b1;
        end
    end
endmodule
