// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Native SNAC display contract. Protocol selection is not device detection.
// Positions are the canonical dashboard controls, never LLAPI wire bit IDs.
module llapi_snac_map (
    input wire [3:0] protocol,
    input wire [1:0] adapter,
    input wire bank, valid,
    input wire [7:0] native_id,
    output reg [191:0] controller_name, cable_name,
    output reg [127:0] guide_name,
    output reg [5:0] effective_profile,
    output reg [6:0] art_id,
    output reg [767:0] button_labels,
    output reg [287:0] axis_labels,
    output reg mapping_known
);
    integer i;
    always_comb begin
        controller_name = "SNAC / SELECT PROTOCOL  ";
        cable_name = "SNAC CLASSIC / 7 PIN    ";
        guide_name = "SELECTED / SNAC ";
        effective_profile = 1;
        art_id = 0;
        mapping_known = protocol <= 12;
        for (i=0;i<32;i=i+1) button_labels[i*24 +: 24] = "---";
        for (i=0;i<9;i=i+1) axis_labels[i*32 +: 32] = "----";
        if (protocol<=12) begin
            button_labels[0*24 +: 24]="RGT";
            button_labels[1*24 +: 24]="LFT";
            button_labels[2*24 +: 24]="DWN";
            button_labels[3*24 +: 24]="UP ";
        end
        case (protocol)
            0: begin
                controller_name="NES / FAMICOM           "; guide_name="NES / FAMICOM   ";
                effective_profile=2; art_id=2;
                button_labels[4*24 +: 24]="B  "; button_labels[5*24 +: 24]="A  ";
                button_labels[10*24 +: 24]="SEL"; button_labels[11*24 +: 24]="STA";
            end
            1: begin
                controller_name="SUPER NINTENDO          "; guide_name="SNES            ";
                effective_profile=3; art_id=3;
                button_labels[4*24 +: 24]="B  "; button_labels[5*24 +: 24]="A  ";
                button_labels[6*24 +: 24]="Y  "; button_labels[7*24 +: 24]="X  ";
                button_labels[8*24 +: 24]="L  "; button_labels[9*24 +: 24]="R  ";
                button_labels[10*24 +: 24]="SEL"; button_labels[11*24 +: 24]="STA";
            end
            2,3: begin
                controller_name=protocol==2?"MEGA DRIVE / 3 BUTTON   ":"MEGA DRIVE / 6 BUTTON   ";
                guide_name=protocol==2?"MD 3 BUTTON     ":"MD 6 BUTTON     ";
                effective_profile=protocol==2?5:6; art_id=protocol==2?5:6;
                button_labels[4*24 +: 24]="A  "; button_labels[5*24 +: 24]="B  ";
                button_labels[16*24 +: 24]="C  "; button_labels[11*24 +: 24]="STA";
                if(protocol==3) begin
                    button_labels[6*24 +: 24]="X  "; button_labels[7*24 +: 24]="Y  ";
                    button_labels[17*24 +: 24]="Z  "; button_labels[18*24 +: 24]="MOD";
                end
            end
            4: begin
                controller_name="SEGA MASTER SYSTEM      "; guide_name="MASTER SYSTEM   ";
                effective_profile=7; art_id=7;
                button_labels[4*24 +: 24]="1  "; button_labels[5*24 +: 24]="2  ";
            end
            5,6: begin
                controller_name=protocol==5?"PC ENGINE / 2 BUTTON    ":"PC ENGINE / 6 BUTTON    ";
                guide_name=protocol==5?"PCE 2 BUTTON    ":"PCE 6 BUTTON    ";
                effective_profile=protocol==5?14:15; art_id=protocol==5?14:15;
                button_labels[10*24 +: 24]="SEL"; button_labels[11*24 +: 24]="RUN";
                button_labels[4*24 +: 24]=protocol==5?"II ":"I  ";
                button_labels[5*24 +: 24]=protocol==5?"I  ":"II ";
                if (protocol==6) begin
                    button_labels[16*24 +: 24]="III"; button_labels[6*24 +: 24]="IV ";
                    button_labels[7*24 +: 24]="V  "; button_labels[17*24 +: 24]="VI ";
                    cable_name="SNAC PCE / BUFFERED     ";
                end
            end
            7,8: begin
                controller_name=protocol==7?"SATURN / DIGITAL        ":"SATURN / 3D ANALOG      ";
                guide_name=protocol==7?"SATURN DIGITAL  ":"SATURN 3D       ";
                effective_profile=protocol==7?8:9; art_id=protocol==7?8:9;
                button_labels[4*24 +: 24]="A  "; button_labels[5*24 +: 24]="B  ";
                button_labels[6*24 +: 24]="X  "; button_labels[7*24 +: 24]="Y  ";
                button_labels[16*24 +: 24]="C  "; button_labels[17*24 +: 24]="Z  ";
                button_labels[8*24 +: 24]="L  "; button_labels[9*24 +: 24]="R  ";
                button_labels[11*24 +: 24]="STA";
                if(protocol==8 && (!valid || native_id==8'h16)) begin
                    axis_labels[0*32 +: 32]="LX  "; axis_labels[1*32 +: 32]="LY  ";
                    axis_labels[2*32 +: 32]="LT  "; axis_labels[5*32 +: 32]="RT  ";
                end
            end
            9: begin
                controller_name="ATARI 2600 JOYSTICK     "; guide_name="ATARI 2600      ";
                effective_profile=24; art_id=24; button_labels[4*24 +: 24]="FIR";
            end
            10: begin
                controller_name="ATARI 7800 / 2 BUTTON   "; guide_name="ATARI 7800      ";
                effective_profile=22; art_id=22;
                button_labels[4*24 +: 24]="1  "; button_labels[5*24 +: 24]="2  ";
            end
            11: begin
                controller_name=valid && native_id==8'h41 ? "PLAYSTATION DIGITAL     ":
                    valid && native_id==8'h79 ? "PLAYSTATION DUALSHOCK 2 ":"PLAYSTATION DUALSHOCK   ";
                guide_name=valid && native_id==8'h41 ? "PSX DIGITAL     ":"PSX DUALSHOCK   ";
                effective_profile=valid && native_id==8'h79 ? 11:10;
                art_id=valid && native_id==8'h41 ? 57:valid && native_id==8'h79 ? 11:10;
                cable_name="SNAC PSX / DUAL PORT    ";
                button_labels[4*24 +: 24]="CRS"; button_labels[5*24 +: 24]="CIR";
                button_labels[6*24 +: 24]="SQR"; button_labels[7*24 +: 24]="TRI";
                button_labels[8*24 +: 24]="L1 "; button_labels[9*24 +: 24]="R1 ";
                button_labels[10*24 +: 24]="SEL"; button_labels[11*24 +: 24]="STA";
                button_labels[14*24 +: 24]="L2 "; button_labels[15*24 +: 24]="R2 ";
                if (!valid || native_id!=8'h41) begin
                    button_labels[12*24 +: 24]="L3 "; button_labels[13*24 +: 24]="R3 ";
                    axis_labels[0*32 +: 32]="LX  "; axis_labels[1*32 +: 32]="LY  ";
                    axis_labels[3*32 +: 32]="RX  "; axis_labels[4*32 +: 32]="RY  ";
                end
                if (valid && native_id==8'h79) begin
                    axis_labels[2*32 +: 32]="LT  "; axis_labels[5*32 +: 32]="RT  ";
                end
            end
            12: begin
                controller_name="NINTENDO 64             "; guide_name="NINTENDO 64     ";
                effective_profile=12; art_id=12;
                cable_name=adapter==0?"SNAC MINI / N64 PORT 1  ":
                    bank?"SNAC N64 / PORTS 3-4    ":"SNAC N64 / PORTS 1-2    ";
                button_labels[4*24 +: 24]="B  "; button_labels[5*24 +: 24]="A  ";
                button_labels[6*24 +: 24]="C-L"; button_labels[7*24 +: 24]="C-D";
                button_labels[16*24 +: 24]="C-U"; button_labels[17*24 +: 24]="C-R";
                button_labels[8*24 +: 24]="L  "; button_labels[9*24 +: 24]="R  ";
                button_labels[14*24 +: 24]="Z  "; button_labels[11*24 +: 24]="STA";
                axis_labels[0*32 +: 32]="ST-X"; axis_labels[1*32 +: 32]="ST-Y";
            end
            default: begin end
        endcase
    end
endmodule
