// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Generated from controller_maps.json by generate_controller_maps.py.
// Passive display descriptions: never remap input or generate wire commands.
// firmware_map: 0 Auto (agreed fields), 1 FW3, 2 FW4, 3 explicit RAW.
// A common map does not identify the installed firmware or prove hardware support.
// input_source: 0 LLAPI, 1 MiSTer Main normalized USB, 2/3 unsupported/raw.
// source_kind describes the GUIDE: 0 raw, 1 LLAPI family, 2 manual USB family.
// Labels are indexed from the bundle LSB; characters within each label are MSB first.
// mapping_known means a documented subset, not complete hardware compatibility.
module llapi_controller_map (
    input wire [5:0] effective_profile,
    input wire [1:0] firmware_map,
    input wire [1:0] input_source,
    input wire [4:0] button_index,
    input wire [3:0] axis_index,
    output reg [23:0] button_label,
    output reg [31:0] axis_label,
    output reg [191:0] cable_name,
    output reg mapping_known,
    output reg button_known,
    output reg axis_known,
    output reg [1:0] source_kind,
    output reg [767:0] button_labels,
    output reg [287:0] axis_labels,
    output reg [31:0] button_known_mask,
    output reg [8:0] axis_known_mask
);
    always_comb begin
        mapping_known = 1'b0;
        button_known_mask = 32'd0;
        axis_known_mask = 9'd0;
        source_kind = 2'd0;
        cable_name = "RAW / UNSPECIFIED       ";
        button_labels[0 +: 24] = "B00";
        button_labels[24 +: 24] = "B01";
        button_labels[48 +: 24] = "B02";
        button_labels[72 +: 24] = "B03";
        button_labels[96 +: 24] = "B04";
        button_labels[120 +: 24] = "B05";
        button_labels[144 +: 24] = "B06";
        button_labels[168 +: 24] = "B07";
        button_labels[192 +: 24] = "B08";
        button_labels[216 +: 24] = "B09";
        button_labels[240 +: 24] = "B10";
        button_labels[264 +: 24] = "B11";
        button_labels[288 +: 24] = "B12";
        button_labels[312 +: 24] = "B13";
        button_labels[336 +: 24] = "B14";
        button_labels[360 +: 24] = "B15";
        button_labels[384 +: 24] = "B16";
        button_labels[408 +: 24] = "B17";
        button_labels[432 +: 24] = "B18";
        button_labels[456 +: 24] = "B19";
        button_labels[480 +: 24] = "B20";
        button_labels[504 +: 24] = "B21";
        button_labels[528 +: 24] = "B22";
        button_labels[552 +: 24] = "B23";
        button_labels[576 +: 24] = "B24";
        button_labels[600 +: 24] = "B25";
        button_labels[624 +: 24] = "B26";
        button_labels[648 +: 24] = "B27";
        button_labels[672 +: 24] = "B28";
        button_labels[696 +: 24] = "B29";
        button_labels[720 +: 24] = "B30";
        button_labels[744 +: 24] = "B31";
        axis_labels[0 +: 32] = "A0  ";
        axis_labels[32 +: 32] = "A1  ";
        axis_labels[64 +: 32] = "A2  ";
        axis_labels[96 +: 32] = "A3  ";
        axis_labels[128 +: 32] = "A4  ";
        axis_labels[160 +: 32] = "A5  ";
        axis_labels[192 +: 32] = "A6  ";
        axis_labels[224 +: 32] = "A7  ";
        axis_labels[256 +: 32] = "A8  ";
        case (effective_profile)
            6'd1: begin source_kind = 2'd0; cable_name = "RAW / UNSPECIFIED       "; end
            6'd2: begin source_kind = 2'd1; cable_name = "NES / FAMICOM FAMILY    "; end
            6'd3: begin source_kind = 2'd1; cable_name = "SNES                    "; end
            6'd4: begin source_kind = 2'd1; cable_name = "SNES NTT                "; end
            6'd5: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd6: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd7: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd8: begin source_kind = 2'd1; cable_name = "SATURN                  "; end
            6'd9: begin source_kind = 2'd1; cable_name = "SATURN                  "; end
            6'd10: begin source_kind = 2'd1; cable_name = "PLAYSTATION             "; end
            6'd11: begin source_kind = 2'd1; cable_name = "PLAYSTATION             "; end
            6'd12: begin source_kind = 2'd1; cable_name = "NINTENDO64              "; end
            6'd13: begin source_kind = 2'd1; cable_name = "GAMECUBE                "; end
            6'd14: begin source_kind = 2'd1; cable_name = "TG16 / PC ENGINE        "; end
            6'd15: begin source_kind = 2'd1; cable_name = "TG16 / PC ENGINE        "; end
            6'd16: begin source_kind = 2'd1; cable_name = "DB15 RETRO              "; end
            6'd17: begin source_kind = 2'd1; cable_name = "JAGUAR                  "; end
            6'd18: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd19: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd20: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd21: begin source_kind = 2'd1; cable_name = "DB15 RETRO              "; end
            6'd22: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd23: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd24: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd25: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd26: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd27: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd28: begin source_kind = 2'd1; cable_name = "PC-FX HANDMADE          "; end
            6'd29: begin source_kind = 2'd1; cable_name = "DREAMCAST               "; end
            6'd30: begin source_kind = 2'd1; cable_name = "WII ACCESSORY           "; end
            6'd31: begin source_kind = 2'd1; cable_name = "PLAYSTATION             "; end
            6'd32: begin source_kind = 2'd1; cable_name = "VIRTUAL BOY             "; end
            6'd33: begin source_kind = 2'd1; cable_name = "VECTREX                 "; end
            6'd34: begin source_kind = 2'd1; cable_name = "PIPPIN ATMARK           "; end
            6'd35: begin source_kind = 2'd1; cable_name = "GAMEPORT DB15           "; end
            6'd36: begin source_kind = 2'd1; cable_name = "WII ACCESSORY           "; end
            6'd37: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd38: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd39: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd40: begin source_kind = 2'd1; cable_name = "NES / FAMICOM FAMILY    "; end
            6'd41: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd42: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd43: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd44: begin source_kind = 2'd1; cable_name = "CD-I / SPECIAL ADAPTER  "; end
            6'd45: begin source_kind = 2'd1; cable_name = "DREAMCAST               "; end
            6'd46: begin source_kind = 2'd1; cable_name = "DREAMCAST               "; end
            6'd47: begin source_kind = 2'd1; cable_name = "DREAMCAST               "; end
            6'd48: begin source_kind = 2'd1; cable_name = "GAMECUBE                "; end
            6'd49: begin source_kind = 2'd1; cable_name = "PLAYSTATION             "; end
            6'd50: begin source_kind = 2'd1; cable_name = "LIGHT GUN CABLE FAMILY  "; end
            6'd51: begin source_kind = 2'd1; cable_name = "NES / FAMICOM FAMILY    "; end
            6'd52: begin source_kind = 2'd1; cable_name = "WII ACCESSORY           "; end
            6'd53: begin source_kind = 2'd1; cable_name = "WII ACCESSORY           "; end
            6'd54: begin source_kind = 2'd1; cable_name = "WII ACCESSORY           "; end
            6'd55: begin source_kind = 2'd1; cable_name = "WII ACCESSORY           "; end
            6'd56: begin source_kind = 2'd1; cable_name = "DB9 RETRO               "; end
            6'd57: begin source_kind = 2'd2; cable_name = "USB DIRECT / MANUAL     "; end
            6'd58: begin source_kind = 2'd2; cable_name = "USB DIRECT / MANUAL     "; end
            6'd59: begin source_kind = 2'd2; cable_name = "USB DIRECT / MANUAL     "; end
            6'd60: begin source_kind = 2'd2; cable_name = "USB DIRECT / MANUAL     "; end
            6'd61: begin source_kind = 2'd2; cable_name = "USB DIRECT / MANUAL     "; end
            6'd62: begin source_kind = 2'd2; cable_name = "USB DIRECT / MANUAL     "; end
            6'd63: begin source_kind = 2'd2; cable_name = "USB DIRECT / MANUAL     "; end
            default: begin end
        endcase

        if (input_source == 2'd0) begin
            axis_labels[256 +: 32] = "HAT ";
            axis_known_mask[8] = 1'b1;
            button_labels[576 +: 24] = "RGT";
            button_known_mask[24] = 1'b1;
            button_labels[600 +: 24] = "LFT";
            button_known_mask[25] = 1'b1;
            button_labels[624 +: 24] = "DWN";
            button_known_mask[26] = 1'b1;
            button_labels[648 +: 24] = "UP ";
            button_known_mask[27] = 1'b1;
            case ({firmware_map, effective_profile})
                8'd2, 8'd16, 8'd144: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                end
                8'd66: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                end
                8'd130, 8'd171: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                end
                8'd3: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                end
                8'd67: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "Y  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "X  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                end
                8'd131: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                end
                8'd4, 8'd68, 8'd132: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "*  ";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "#  ";
                    button_known_mask[19] = 1'b1;
                    button_labels[48 +: 24] = "Y  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[480 +: 24] = ".  ";
                    button_known_mask[20] = 1'b1;
                    button_labels[504 +: 24] = "C  ";
                    button_known_mask[21] = 1'b1;
                    button_labels[552 +: 24] = "END";
                    button_known_mask[23] = 1'b1;
                    button_labels[72 +: 24] = "X  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd5: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                end
                8'd69: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[168 +: 24] = "C  ";
                    button_known_mask[7] = 1'b1;
                end
                8'd133: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "C  ";
                    button_known_mask[6] = 1'b1;
                end
                8'd6: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "MOD";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                end
                8'd70: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "MOD";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "Z  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "C  ";
                    button_known_mask[7] = 1'b1;
                end
                8'd134: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "MOD";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "C  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "Z  ";
                    button_known_mask[7] = 1'b1;
                end
                8'd7, 8'd71, 8'd135: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "1  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "2  ";
                    button_known_mask[1] = 1'b1;
                end
                8'd8, 8'd72, 8'd136: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "Z  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "C  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "L  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "R  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd9, 8'd73, 8'd137: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "Z  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "C  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "L  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "R  ";
                    button_known_mask[9] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[64 +: 32] = "LT  ";
                    axis_known_mask[2] = 1'b1;
                    axis_labels[160 +: 32] = "RT  ";
                    axis_known_mask[5] = 1'b1;
                end
                8'd10, 8'd74, 8'd138, 8'd11, 8'd75, 8'd139: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "CRS";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "CIR";
                    button_known_mask[1] = 1'b1;
                    button_labels[336 +: 24] = "L3 ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "R3 ";
                    button_known_mask[15] = 1'b1;
                    button_labels[48 +: 24] = "SQR";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "TRI";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L1 ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R1 ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "L2 ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "R2 ";
                    button_known_mask[9] = 1'b1;
                    axis_labels[0 +: 32] = "LX  ";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "LY  ";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[96 +: 32] = "RX  ";
                    axis_known_mask[3] = 1'b1;
                    axis_labels[128 +: 32] = "RY  ";
                    axis_known_mask[4] = 1'b1;
                end
                8'd12, 8'd76, 8'd140: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "C-L";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "C-D";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "Z  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "C-U";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "C-R";
                    button_known_mask[9] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                end
                8'd13, 8'd77: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "Y  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "X  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "Z  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    axis_labels[0 +: 32] = "LX  ";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "LY  ";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[64 +: 32] = "LT  ";
                    axis_known_mask[2] = 1'b1;
                    axis_labels[96 +: 32] = "CX  ";
                    axis_known_mask[3] = 1'b1;
                    axis_labels[128 +: 32] = "CY  ";
                    axis_known_mask[4] = 1'b1;
                    axis_labels[160 +: 32] = "RT  ";
                    axis_known_mask[5] = 1'b1;
                end
                8'd141: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "Y  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "X  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "Z  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L-C";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R-C";
                    button_known_mask[7] = 1'b1;
                    axis_labels[0 +: 32] = "LX  ";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "LY  ";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[64 +: 32] = "LT  ";
                    axis_known_mask[2] = 1'b1;
                    axis_labels[96 +: 32] = "CX  ";
                    axis_known_mask[3] = 1'b1;
                    axis_labels[128 +: 32] = "CY  ";
                    axis_known_mask[4] = 1'b1;
                    axis_labels[160 +: 32] = "RT  ";
                    axis_known_mask[5] = 1'b1;
                end
                8'd14, 8'd78, 8'd142: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "II ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "I  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "RUN";
                    button_known_mask[5] = 1'b1;
                end
                8'd15: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "II ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "I  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "V  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "RUN";
                    button_known_mask[5] = 1'b1;
                end
                8'd79, 8'd28, 8'd92, 8'd156: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "II ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "I  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "V  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "VI ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "RUN";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "IV ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "III";
                    button_known_mask[7] = 1'b1;
                end
                8'd143: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "II ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "I  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "V  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "IV ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "RUN";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "III";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "VI ";
                    button_known_mask[7] = 1'b1;
                end
                8'd80: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "C  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "D  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "B  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                end
                8'd17, 8'd81, 8'd145: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "C  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "*  ";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "#  ";
                    button_known_mask[19] = 1'b1;
                    button_labels[96 +: 24] = "OPT";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "PAU";
                    button_known_mask[5] = 1'b1;
                    button_labels[168 +: 24] = "A  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd18, 8'd82, 8'd146: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "LFT";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "RGT";
                    button_known_mask[1] = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "*  ";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "#  ";
                    button_known_mask[19] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd19, 8'd83, 8'd147: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "YEL";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "RED";
                    button_known_mask[1] = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "*  ";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "#  ";
                    button_known_mask[19] = 1'b1;
                    button_labels[48 +: 24] = "PUR";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "BLU";
                    button_known_mask[3] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd20, 8'd84, 8'd148: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "BTL";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "TOP";
                    button_known_mask[1] = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "CLR";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "ENT";
                    button_known_mask[19] = 1'b1;
                    button_labels[48 +: 24] = "BTR";
                    button_known_mask[2] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                    axis_labels[0 +: 32] = "DS-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "DS-Y";
                    axis_known_mask[1] = 1'b1;
                end
                8'd21: begin
                    mapping_known = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "*  ";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "#  ";
                    button_known_mask[19] = 1'b1;
                    button_labels[48 +: 24] = "RST";
                    button_known_mask[2] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd85: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "TOP";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "BTM";
                    button_known_mask[1] = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "*  ";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "#  ";
                    button_known_mask[19] = 1'b1;
                    button_labels[48 +: 24] = "RST";
                    button_known_mask[2] = 1'b1;
                    button_labels[96 +: 24] = "STA";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "PAU";
                    button_known_mask[5] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                end
                8'd149: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "F1 ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "F2 ";
                    button_known_mask[1] = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "*  ";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "0  ";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "#  ";
                    button_known_mask[19] = 1'b1;
                    button_labels[48 +: 24] = "RST";
                    button_known_mask[2] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd22, 8'd86, 8'd150: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "LFT";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "RGT";
                    button_known_mask[1] = 1'b1;
                end
                8'd23, 8'd87, 8'd151: begin
                    mapping_known = 1'b1;
                    button_labels[240 +: 24] = "3  ";
                    button_known_mask[10] = 1'b1;
                    button_labels[264 +: 24] = "4  ";
                    button_known_mask[11] = 1'b1;
                    button_labels[288 +: 24] = "5  ";
                    button_known_mask[12] = 1'b1;
                    button_labels[312 +: 24] = "6  ";
                    button_known_mask[13] = 1'b1;
                    button_labels[336 +: 24] = "7  ";
                    button_known_mask[14] = 1'b1;
                    button_labels[360 +: 24] = "8  ";
                    button_known_mask[15] = 1'b1;
                    button_labels[384 +: 24] = "9  ";
                    button_known_mask[16] = 1'b1;
                    button_labels[408 +: 24] = "K10";
                    button_known_mask[17] = 1'b1;
                    button_labels[432 +: 24] = "K11";
                    button_known_mask[18] = 1'b1;
                    button_labels[456 +: 24] = "K12";
                    button_known_mask[19] = 1'b1;
                    button_labels[192 +: 24] = "1  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "2  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd24, 8'd88, 8'd152: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "FIR";
                    button_known_mask[0] = 1'b1;
                end
                8'd26, 8'd90, 8'd154: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "RED";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "BLU";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "GRN";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "YEL";
                    button_known_mask[3] = 1'b1;
                    button_labels[120 +: 24] = "PLY";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                end
                8'd27, 8'd91, 8'd155: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[96 +: 24] = "X  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "P  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[168 +: 24] = "C  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "L  ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "R  ";
                    button_known_mask[9] = 1'b1;
                end
                8'd29, 8'd93: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[64 +: 32] = "LT  ";
                    axis_known_mask[2] = 1'b1;
                    axis_labels[160 +: 32] = "RT  ";
                    axis_known_mask[5] = 1'b1;
                end
                8'd157: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L-C";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R-C";
                    button_known_mask[7] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[64 +: 32] = "LT  ";
                    axis_known_mask[2] = 1'b1;
                    axis_labels[160 +: 32] = "RT  ";
                    axis_known_mask[5] = 1'b1;
                end
                8'd30, 8'd94: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "Y  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "X  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "-  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "+  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "ZL ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "ZR ";
                    button_known_mask[9] = 1'b1;
                    axis_labels[0 +: 32] = "LX  ";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "LY  ";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[64 +: 32] = "LT  ";
                    axis_known_mask[2] = 1'b1;
                    axis_labels[96 +: 32] = "RX  ";
                    axis_known_mask[3] = 1'b1;
                    axis_labels[128 +: 32] = "RY  ";
                    axis_known_mask[4] = 1'b1;
                    axis_labels[160 +: 32] = "RT  ";
                    axis_known_mask[5] = 1'b1;
                end
                8'd158: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[432 +: 24] = "HOM";
                    button_known_mask[18] = 1'b1;
                    button_labels[48 +: 24] = "Y  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "X  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "-  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "+  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "ZL ";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "ZR ";
                    button_known_mask[9] = 1'b1;
                    axis_labels[0 +: 32] = "LX  ";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "LY  ";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[64 +: 32] = "LT  ";
                    axis_known_mask[2] = 1'b1;
                    axis_labels[96 +: 32] = "RX  ";
                    axis_known_mask[3] = 1'b1;
                    axis_labels[128 +: 32] = "RY  ";
                    axis_known_mask[4] = 1'b1;
                    axis_labels[160 +: 32] = "RT  ";
                    axis_known_mask[5] = 1'b1;
                end
                8'd32: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "RLF";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "RDN";
                    button_known_mask[3] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "RUP";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "RRT";
                    button_known_mask[9] = 1'b1;
                end
                8'd96: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "RLF";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "RDN";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "RUP";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "RRT";
                    button_known_mask[9] = 1'b1;
                end
                8'd160: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "RLF";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "RDN";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "STA";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "SEL";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R  ";
                    button_known_mask[7] = 1'b1;
                    button_labels[192 +: 24] = "RUP";
                    button_known_mask[8] = 1'b1;
                    button_labels[216 +: 24] = "RRT";
                    button_known_mask[9] = 1'b1;
                end
                8'd34, 8'd98, 8'd162: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "RED";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "GRN";
                    button_known_mask[1] = 1'b1;
                    button_labels[432 +: 24] = "CIR";
                    button_known_mask[18] = 1'b1;
                    button_labels[48 +: 24] = "YEL";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "BLU";
                    button_known_mask[3] = 1'b1;
                    button_labels[96 +: 24] = "SQR";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "DIA";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "L-C";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "R-C";
                    button_known_mask[7] = 1'b1;
                    axis_labels[0 +: 32] = "BL-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "BL-Y";
                    axis_known_mask[1] = 1'b1;
                end
                8'd163: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "1  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "2  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "3  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "4  ";
                    button_known_mask[3] = 1'b1;
                    axis_labels[0 +: 32] = "J1-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "J1-Y";
                    axis_known_mask[1] = 1'b1;
                    axis_labels[96 +: 32] = "J2-X";
                    axis_known_mask[3] = 1'b1;
                    axis_labels[128 +: 32] = "J2-Y";
                    axis_known_mask[4] = 1'b1;
                end
                8'd36: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "Z  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "C  ";
                    button_known_mask[1] = 1'b1;
                end
                8'd100: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "Z  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "C  ";
                    button_known_mask[1] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                end
                8'd164: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "Z  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "C  ";
                    button_known_mask[1] = 1'b1;
                    axis_labels[0 +: 32] = "ST-Y";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-X";
                    axis_known_mask[1] = 1'b1;
                end
                8'd37, 8'd101, 8'd165: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "P1 ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "P2 ";
                    button_known_mask[1] = 1'b1;
                    axis_labels[192 +: 32] = "PD-2";
                    axis_known_mask[6] = 1'b1;
                    axis_labels[224 +: 32] = "PD-1";
                    axis_known_mask[7] = 1'b1;
                end
                8'd166: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "FIR";
                    button_known_mask[0] = 1'b1;
                    axis_labels[192 +: 32] = "DIAL";
                    axis_known_mask[6] = 1'b1;
                end
                8'd167, 8'd168, 8'd169: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "FIR";
                    button_known_mask[0] = 1'b1;
                    axis_labels[224 +: 32] = "DIAL";
                    axis_known_mask[7] = 1'b1;
                end
                8'd170: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "B  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "A  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[96 +: 24] = "SEL";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                end
                8'd172: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "1  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "2  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "3  ";
                    button_known_mask[2] = 1'b1;
                end
                8'd173: begin
                    mapping_known = 1'b1;
                    button_labels[0 +: 24] = "A  ";
                    button_known_mask[0] = 1'b1;
                    button_labels[24 +: 24] = "B  ";
                    button_known_mask[1] = 1'b1;
                    button_labels[48 +: 24] = "X  ";
                    button_known_mask[2] = 1'b1;
                    button_labels[72 +: 24] = "Y  ";
                    button_known_mask[3] = 1'b1;
                    button_labels[120 +: 24] = "STA";
                    button_known_mask[5] = 1'b1;
                    axis_labels[0 +: 32] = "ST-X";
                    axis_known_mask[0] = 1'b1;
                    axis_labels[32 +: 32] = "ST-Y";
                    axis_known_mask[1] = 1'b1;
                end
                default: begin end
            endcase
        end else if (input_source == 2'd1) begin
            button_labels[0 +: 24] = "RGT";
            button_known_mask[0] = 1'b1;
            button_labels[24 +: 24] = "LFT";
            button_known_mask[1] = 1'b1;
            button_labels[48 +: 24] = "DWN";
            button_known_mask[2] = 1'b1;
            button_labels[72 +: 24] = "UP ";
            button_known_mask[3] = 1'b1;
            button_labels[96 +: 24] = "STH";
            button_known_mask[4] = 1'b1;
            button_labels[120 +: 24] = "EST";
            button_known_mask[5] = 1'b1;
            button_labels[144 +: 24] = "WST";
            button_known_mask[6] = 1'b1;
            button_labels[168 +: 24] = "NTH";
            button_known_mask[7] = 1'b1;
            button_labels[192 +: 24] = "L1 ";
            button_known_mask[8] = 1'b1;
            button_labels[216 +: 24] = "R1 ";
            button_known_mask[9] = 1'b1;
            button_labels[240 +: 24] = "SEL";
            button_known_mask[10] = 1'b1;
            button_labels[264 +: 24] = "STA";
            button_known_mask[11] = 1'b1;
            button_labels[288 +: 24] = "L3 ";
            button_known_mask[12] = 1'b1;
            button_labels[312 +: 24] = "R3 ";
            button_known_mask[13] = 1'b1;
            button_labels[336 +: 24] = "L2 ";
            button_known_mask[14] = 1'b1;
            button_labels[360 +: 24] = "R2 ";
            button_known_mask[15] = 1'b1;
            axis_labels[0 +: 32] = "LX  ";
            axis_known_mask[0] = 1'b1;
            axis_labels[32 +: 32] = "LY  ";
            axis_known_mask[1] = 1'b1;
            axis_labels[64 +: 32] = "LT  ";
            axis_known_mask[2] = 1'b1;
            axis_labels[96 +: 32] = "RX  ";
            axis_known_mask[3] = 1'b1;
            axis_labels[128 +: 32] = "RY  ";
            axis_known_mask[4] = 1'b1;
            axis_labels[160 +: 32] = "RT  ";
            axis_known_mask[5] = 1'b1;
            axis_labels[192 +: 32] = "PADL";
            axis_known_mask[6] = 1'b1;
            axis_labels[224 +: 32] = "SPIN";
            axis_known_mask[7] = 1'b1;
            axis_labels[256 +: 32] = "N/A ";
            if (source_kind == 2'd0) mapping_known = 1'b1;
            case (effective_profile)
                6'd57: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "CRS";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "CIR";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "SQR";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "TRI";
                    button_known_mask[7] = 1'b1;
                end
                6'd58: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "CRS";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "CIR";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "SQR";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "TRI";
                    button_known_mask[7] = 1'b1;
                end
                6'd59: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "A  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "B  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "X  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "Y  ";
                    button_known_mask[7] = 1'b1;
                end
                6'd60: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "A  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "B  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "X  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "Y  ";
                    button_known_mask[7] = 1'b1;
                end
                6'd61: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "A  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "B  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "X  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "Y  ";
                    button_known_mask[7] = 1'b1;
                end
                6'd62: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "B  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "A  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "Y  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "X  ";
                    button_known_mask[7] = 1'b1;
                end
                6'd63: begin
                    mapping_known = 1'b1;
                    button_labels[96 +: 24] = "A  ";
                    button_known_mask[4] = 1'b1;
                    button_labels[120 +: 24] = "X  ";
                    button_known_mask[5] = 1'b1;
                    button_labels[144 +: 24] = "B  ";
                    button_known_mask[6] = 1'b1;
                    button_labels[168 +: 24] = "Y  ";
                    button_known_mask[7] = 1'b1;
                end
                default: begin end
            endcase
        end

        button_label = button_labels[button_index * 24 +: 24];
        button_known = button_known_mask[button_index];
        axis_label = "N/A ";
        axis_known = 1'b0;
        if (axis_index < 4'd9) begin
            axis_label = axis_labels[axis_index * 32 +: 32];
            axis_known = axis_known_mask[axis_index];
        end
    end
endmodule
