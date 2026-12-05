`timescale 1ns/1ps
module profiles_tb;
    reg [7:0] controller_type = 0;
    reg [5:0] manual_profile = 0;
    reg legacy_ids = 0;
    wire [191:0] detected_name;
    wire [127:0] profile_name;
    wire [7:0] display_type;
    wire manual_selected, known_id;
    wire [3:0] layout_kind;
    wire [5:0] effective_profile;
    reg [191:0] original_name;
    integer selection;
    llapi_controller_profile dut (.*);

    task automatic check(input condition, input [511:0] message);
        begin
            if (condition !== 1'b1) begin
                $display("FAIL: %0s type=%0d manual=%0d detected=%s profile=%s",
                         message, controller_type, manual_profile, detected_name, profile_name);
                $fatal(1);
            end
        end
    endtask

    initial begin
        #1;
        check(!known_id && !manual_selected && layout_kind == 0 && effective_profile == 1 &&
              detected_name == "NO DETECTION            ", "zero is not invented Atari detection");
        controller_type = 17; #1;
        check(known_id && detected_name == "NINTENDO NES            " && display_type == 17 && effective_profile == 2,
              "current enumeration NES17 differs from stale driver comment");
        controller_type = 18; #1;
        check(detected_name == "GAMECUBE WHEEL          " && layout_kind == 5,
              "current ID18 is wheel, not NES");
        controller_type = 19; #1;
        check(detected_name == "NINTENDO 64             " && layout_kind == 2, "current N64 ID19");
        controller_type = 20; #1;
        check(detected_name == "MEGA DRIVE 3 BUTTON     ", "MD3 is ID20");
        controller_type = 21; #1;
        check(detected_name == "MEGA DRIVE 6 BUTTON     ", "MD6 is ID21");
        controller_type = 47; #1;
        check(detected_name == "SNES NTT DATA KEYPAD    " && layout_kind == 3 && effective_profile == 4,
              "SNES NTT is fully named and uses keypad guide");
        controller_type = 11; #1;
        check(detected_name == "ATARI JAGUAR            " && layout_kind == 3,
              "default current namespace treats11 as Jaguar");
        legacy_ids = 1; #1;
        check(detected_name == "PSX DUALSHOCK (LEGACY)  " && display_type == 115 &&
              layout_kind == 2, "explicit legacy ID namespace handles11 collision");
        manual_profile = 17; #1;
        check(manual_selected && profile_name == "JAGUAR          " && display_type == 11 &&
              detected_name == "PSX DUALSHOCK (LEGACY)  ",
              "manual Jaguar guide does not falsify detected legacy name");
        manual_profile = 0; controller_type = 12; #1;
        check(known_id && detected_name == "PSX DS2 (LEGACY)        " && display_type == 121,
              "explicit legacy ID12 selects DS2 guide");
        legacy_ids = 0; #1;
        check(!known_id && layout_kind == 0 && effective_profile == 1 && detected_name == "FW-DEPENDENT ID 12      ",
              "unknown firmware variant12 remains explicit and raw");
        controller_type = 66; #1;
        check(!known_id && layout_kind == 0 && effective_profile == 1, "ID66 firmware ambiguity not guessed");
        controller_type = 71; #1;
        check(known_id && effective_profile == 1 && detected_name == "FAMICOM NTT DATA        ",
              "Famicom NTT does not borrow the SNES NTT bit map");
        controller_type = 75; #1;
        check(known_id && detected_name == "PLAYSTATION GUITAR      " && layout_kind == 8,
              "newer guitar ID included");
        controller_type = 76; #1;
        check(!known_id && display_type == 76 && layout_kind == 0, "undocumented76 stays unknown");
        controller_type = 77; #1;
        check(known_id && detected_name == "ATARI 7800 FLASHBACK    ", "tail77 retained");
        controller_type = 78; #1;
        check(known_id && detected_name == "XE-1 AP                 ", "tail78 retained");
        controller_type = 79; #1;
        check(known_id && detected_name == "COLECOVISION WHEEL      " && layout_kind == 5,
              "tail79 is Coleco wheel");
        controller_type = 83; #1;
        check(known_id && detected_name == "PLAYSTATION FLIGHT STICK" && layout_kind == 4,
              "out-of-order PSX83 resolved independently");
        controller_type = 115; #1;
        check(known_id && detected_name == "PLAYSTATION DUALSHOCK   ", "PSX115 current DualShock");
        controller_type = 119; #1;
        check(known_id && layout_kind == 2, "PSX119 alternate analog recognized without firmware claim");
        controller_type = 121; #1;
        check(known_id && detected_name == "PLAYSTATION DUALSHOCK 2 ", "PSX121 current DS2");
        controller_type = 127; #1;
        check(known_id && detected_name == "NAMCO JOGCON            " && layout_kind == 5, "JogCon127");
        controller_type = 200; manual_profile = 12; #1;
        check(!known_id && manual_selected && display_type == 19 &&
              profile_name == "NINTENDO 64     " &&
              detected_name == "UNKNOWN CONTROLLER ID   ",
              "manual N64 visual guide cannot invent detection for unknown ID");
        controller_type = 27; manual_profile = 0; #1;
        original_name = detected_name;
        for (selection = 1; selection <= 63; selection = selection + 1) begin
            manual_profile = selection; #1;
            check(manual_selected && known_id && detected_name == original_name &&
                  profile_name != "RAW INVALID SEL " && effective_profile == selection,
                  "all 63 manual guides preserve actual detected identity");
        end
        manual_profile = 24; #1;
        check(layout_kind == 4 && display_type == 0 &&
              profile_name == "ATARI 2600      " && detected_name == original_name,
              "manual Atari guide0 is not auto-detection");
        manual_profile = 63; #1;
        check(manual_selected && layout_kind == 2 && display_type == 0 && effective_profile == 63 &&
              profile_name == "USB MF GAMECUBE " && detected_name == original_name,
              "USB manual guide does not invent an LLAPI identity or model detection");
        manual_profile = 0; controller_type = 29; #1;
        check(effective_profile == 32 && !manual_selected, "Virtual Boy resolves to its exact new guide");
        controller_type = 13; #1;
        check(effective_profile == 36 && !manual_selected, "Nunchuk resolves to its exact new guide");
        controller_type = 78; #1;
        check(effective_profile == 42 && known_id, "XE-1 AP new ID resolves to its named guide");
        manual_profile = 0; controller_type = 255; #1;
        check(!known_id && layout_kind == 0 && display_type == 255 && effective_profile == 1, "search/no-report255 is not a controller");
        $display("PASS profiles: 63 guides, exact Auto resolution, current/legacy collision, identity separation and unknown fallback");
        $finish;
    end
endmodule
