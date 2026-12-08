`timescale 1ns/1ps
module controller_maps_tb;
    reg [5:0] effective_profile = 1;
    reg [1:0] firmware_map = 0;
    reg [1:0] input_source = 0;
    reg [4:0] button_index = 0;
    reg [3:0] axis_index = 0;
    wire [23:0] button_label;
    wire [31:0] axis_label;
    wire [191:0] cable_name;
    wire mapping_known, button_known, axis_known;
    wire [1:0] source_kind;
    wire [767:0] button_labels;
    wire [287:0] axis_labels;
    wire [31:0] button_known_mask;
    wire [8:0] axis_known_mask;
    integer idx, guide;
    llapi_controller_map dut (.*);

    task automatic check(input condition, input [767:0] message);
        begin
            if (condition !== 1'b1) begin
                $display("FAIL: %0s guide=%0d fw=%0d source=%0d button=%0d '%s' axis=%0d '%s'",
                         message, effective_profile, firmware_map, input_source,
                         button_index, button_label, axis_index, axis_label);
                $fatal(1);
            end
        end
    endtask

    task automatic expect_button(input [4:0] index, input [23:0] label, input known);
        begin
            button_index = index; #1;
            check(button_label === label && button_known === known, "button label and evidence flag");
            check(button_labels[index*24 +: 24] === label, "bundle has the same selected label");
        end
    endtask

    task automatic expect_axis(input [3:0] index, input [31:0] label, input known);
        begin
            axis_index = index; #1;
            check(axis_label === label && axis_known === known, "axis label and evidence flag");
        end
    endtask

    initial begin
        #1;
        check(!mapping_known && source_kind == 0, "RAW remains unknown");
        expect_button(0, "B00", 0);
        expect_button(24, "RGT", 1);
        expect_button(25, "LFT", 1);
        expect_button(26, "DWN", 1);
        expect_button(27, "UP ", 1);
        expect_button(28, "B28", 0);
        expect_axis(8, "HAT ", 1);
        expect_axis(15, "N/A ", 0);

        effective_profile = 2; firmware_map = 1; #1;
        check(mapping_known && source_kind == 1, "FW3 NES has a documented map");
        expect_button(0, "B  ", 1);
        expect_button(1, "A  ", 1);
        firmware_map = 2; #1;
        expect_button(0, "A  ", 1);
        expect_button(1, "B  ", 1);
        firmware_map = 0; #1;
        check(!mapping_known, "firmware Unknown never assumes the Buddy reference");
        expect_button(0, "B00", 0);
        expect_button(24, "RGT", 1);

        // A common map is allowed only when the complete FW3/FW4 references
        // agree. It supplies PSX/N64 Auto drawings without guessing firmware.
        effective_profile=11;firmware_map=0;#1;
        check(mapping_known,"identical PSX references have a common map");
        expect_button(0,"CRS",1);expect_button(14,"L3 ",1);
        expect_axis(0,"LX  ",1);
        effective_profile=12;#1;
        check(mapping_known,"identical N64 references have a common map");
        expect_button(4,"Z  ",1);expect_button(9,"C-R",1);
        effective_profile=6;#1;
        check(!mapping_known,"conflicting MD6 references stay raw");
        expect_button(6,"B06",0);expect_button(7,"B07",0);

        effective_profile = 3; firmware_map = 1;
        expect_button(2, "Y  ", 1);
        firmware_map = 2;
        expect_button(2, "X  ", 1);
        effective_profile = 6; firmware_map = 1;
        expect_button(6, "Z  ", 1);
        expect_button(7, "C  ", 1);
        firmware_map = 2;
        expect_button(6, "C  ", 1);
        expect_button(7, "Z  ", 1);

        // Published NTT47 keypad map: 1..9,*0#, then dot,C,unused,End.
        effective_profile = 4; firmware_map = 1;
        expect_button(8, "1  ", 1);
        expect_button(16, "9  ", 1);
        expect_button(17, "*  ", 1);
        expect_button(18, "0  ", 1);
        expect_button(19, "#  ", 1);
        expect_button(20, ".  ", 1);
        expect_button(21, "C  ", 1);
        expect_button(22, "B22", 0);
        expect_button(23, "END", 1);
        effective_profile = 17;
        expect_button(0, "C  ", 1);
        expect_button(4, "OPT", 1);
        expect_button(5, "PAU", 1);
        expect_button(7, "A  ", 1);
        effective_profile = 20;
        expect_button(17, "CLR", 1);
        expect_button(19, "ENT", 1);

        // Conflicting FW4 Atari5200 fields remain unlabelled, not guessed.
        effective_profile = 21; firmware_map = 1;
        expect_button(4, "STA", 1);
        expect_axis(0, "ST-X", 1);
        firmware_map = 2;
        expect_button(4, "B04", 0);
        expect_button(5, "B05", 0);
        expect_axis(0, "A0  ", 0);
        expect_button(8, "1  ", 1);
        effective_profile = 33; #1;
        check(!mapping_known, "Vectrex guide exists but has no invented bit map");
        expect_button(0, "B00", 0);

        // Logical USB Main buttons are distinct from raw DeviceBuddy offsets.
        effective_profile = 57; input_source = 1; firmware_map = 0; #1;
        check(mapping_known && source_kind == 2, "PS4 is an explicit normalized USB guide");
        expect_button(0, "RGT", 1);
        expect_button(3, "UP ", 1);
        expect_button(4, "CRS", 1);
        expect_button(5, "CIR", 1);
        expect_button(6, "SQR", 1);
        expect_button(7, "TRI", 1);
        expect_button(8, "L1 ", 1);
        expect_button(16, "B16", 0);
        expect_axis(0, "LX  ", 1);
        expect_axis(2, "LT  ", 1);
        expect_axis(7, "SPIN", 1);
        expect_axis(8, "N/A ", 0);
        firmware_map = 2;
        expect_button(4, "CRS", 1);
        effective_profile = 62;
        expect_button(4, "B  ", 1);
        expect_button(5, "A  ", 1);
        effective_profile = 63;
        expect_button(4, "A  ", 1);
        expect_button(5, "X  ", 1);
        expect_button(6, "B  ", 1);
        effective_profile = 1; #1;
        check(mapping_known && source_kind == 0, "generic USB roles do not identify a model");
        expect_button(4, "STH", 1);
        effective_profile = 2; #1;
        check(!mapping_known && source_kind == 1, "retro LLAPI guide is not a normalized USB physical map");
        expect_button(0, "RGT", 1);
        expect_button(4, "STH", 1);

        effective_profile = 57; input_source = 0; #1;
        check(!mapping_known && source_kind == 2, "USB family does not create LLAPI support");
        expect_button(4, "B04", 0);
        input_source = 2; #1;
        check(!mapping_known && button_known_mask == 0 && axis_known_mask == 0,
              "reserved native USB source never applies a raw HID guess");
        expect_button(0, "B00", 0);

        // No selected guide/source combination may leave unknown bits or latches.
        for (guide = 0; guide < 64; guide = guide + 1) begin
            effective_profile = guide;
            for (idx = 0; idx < 16; idx = idx + 1) begin
                input_source = idx[3:2]; firmware_map = idx[1:0]; #1;
                check((^{button_labels, axis_labels, cable_name, mapping_known,
                         button_known_mask, axis_known_mask, source_kind}) !== 1'bx,
                      "all guide/source/reference combinations have defined outputs");
            end
        end
        $display("PASS controller maps: verified reference differences, keypad gaps, source isolation and USB logical contract");
        $finish;
    end
endmodule
