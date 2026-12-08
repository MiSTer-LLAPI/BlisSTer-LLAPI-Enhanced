// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Catalogue identity fixtures plus policy and resolver/map integration.
// Expected data is independent of DUT hierarchy and no internal signals
// are forced. Unknown firmware maps must not erase a known physical body.
`timescale 1ns/1ps
module art_select_tb;
    reg source_usb=0, id_legacy=0, manual_selected=0;
    reg [7:0] controller_type=0;
    reg [5:0] effective_profile=1;
    wire [6:0] art_id;
    llapi_controller_art_select dut (.*);

    reg [5:0] manual_request=0;
    reg [1:0] firmware_map=0;
    wire [5:0] resolved_profile;
    wire resolved_manual, known_id, mapping_known;
    wire [6:0] integrated_art;
    wire [191:0] detected_name;
    llapi_controller_profile resolver (
        .controller_type(controller_type), .manual_profile(manual_request),
        .legacy_ids(id_legacy), .effective_profile(resolved_profile),
        .manual_selected(resolved_manual), .known_id(known_id),
        .detected_name(detected_name)
    );
    llapi_controller_map map (
        .effective_profile(resolved_profile), .firmware_map(firmware_map),
        .input_source({1'b0,source_usb}), .button_index(5'd0),
        .axis_index(4'd0), .mapping_known(mapping_known)
    );
    llapi_controller_art_select integrated (
        .source_usb(source_usb), .id_legacy(id_legacy),
        .manual_selected(resolved_manual), .controller_type(controller_type),
        .effective_profile(resolved_profile), .art_id(integrated_art)
    );

    reg [6:0] expected_auto [0:255];
    reg [6:0] expected;
    integer raw_id, namespace_index, profile, manual_flag, checks=0;
    task automatic require(input condition, input [767:0] message);
        begin
            checks=checks+1;
            if(condition !== 1'b1)
                $fatal(1,"%0s: type=%0d legacy=%b manual=%b profile=%0d art=%0d integrated=%0d",
                       message,controller_type,id_legacy,manual_selected,
                       effective_profile,art_id,integrated_art);
        end
    endtask

    initial begin
        // Fixed modern-namespace identity fixtures from controller_art.json.
        // Every unlisted byte remains RAW, including no-report/ambiguous IDs.
        for(raw_id=0;raw_id<256;raw_id=raw_id+1) expected_auto[raw_id]=0;
        expected_auto[1] = 7'd18; // COLECOVISION
        expected_auto[2] = 7'd25; // GX4000
        expected_auto[3] = 7'd8; // SATURN DIGITAL
        expected_auto[4] = 7'd22; // ATARI 7800
        expected_auto[5] = 7'd33; // VECTREX
        expected_auto[6] = 7'd21; // ATARI 5200
        expected_auto[7] = 7'd39; // SMS PADDLE
        expected_auto[8] = 7'd9; // SATURN ANALOG
        expected_auto[9] = 7'd13; // GAMECUBE
        expected_auto[10] = 7'd34; // PIPPIN ATMARK
        expected_auto[11] = 7'd17; // JAGUAR
        expected_auto[13] = 7'd36; // WII NUNCHUK
        expected_auto[14] = 7'd20; // INTELLIVISION
        expected_auto[15] = 7'd76; // Dreamcast ASCII Pad
        expected_auto[16] = 7'd29; // DREAMCAST
        expected_auto[17] = 7'd2; // NES
        expected_auto[18] = 7'd48; // GAMECUBE WHEEL
        expected_auto[19] = 7'd12; // NINTENDO 64
        expected_auto[20] = 7'd5; // MEGA DRIVE 3BTN
        expected_auto[21] = 7'd6; // MEGA DRIVE 6BTN
        expected_auto[22] = 7'd7; // MASTER SYSTEM
        expected_auto[23] = 7'd14; // PCE / TG16 2BTN
        expected_auto[24] = 7'd26; // AMIGA CD32
        expected_auto[25] = 7'd27; // 3DO
        expected_auto[26] = 7'd28; // PC-FX
        expected_auto[27] = 7'd3; // SNES
        expected_auto[28] = 7'd50; // LIGHT GUN
        expected_auto[29] = 7'd32; // VIRTUAL BOY
        expected_auto[30] = 7'd40; // ARKANOID / VAUS
        expected_auto[31] = 7'd30; // WII CLASSIC
        expected_auto[32] = 7'd58; // Wii MotionPlus
        expected_auto[33] = 7'd44; // PHILIPS CD-I
        expected_auto[34] = 7'd19; // COLECO SAC
        expected_auto[35] = 7'd46; // DC TWIN STICK
        expected_auto[36] = 7'd51; // POWER PAD / FC
        expected_auto[37] = 7'd59; // 3DO Analog Joystick
        expected_auto[38] = 7'd60; // Gravis Xterminator
        expected_auto[39] = 7'd61; // Microsoft SideWinder
        expected_auto[40] = 7'd62; // Interact Hammerhead FX
        expected_auto[41] = 7'd37; // ATARI PADDLES
        expected_auto[42] = 7'd41; // BALLY ASTROCADE
        expected_auto[43] = 7'd23; // ATARI KEYPAD
        expected_auto[44] = 7'd63; // ZX Spectrum Joystick
        expected_auto[45] = 7'd0; // RAW / NO ART
        expected_auto[46] = 7'd35; // PC GAMEPORT
        expected_auto[47] = 7'd4; // SNES NTT KEYPAD
        expected_auto[48] = 7'd64; // ColecoVision Flashback
        expected_auto[49] = 7'd16; // NEO GEO
        expected_auto[50] = 7'd65; // Atari 5200 Trak-Ball
        expected_auto[51] = 7'd31; // NEGCON
        expected_auto[52] = 7'd66; // Famicom Controller
        expected_auto[53] = 7'd77; // Famicom Arkanoid
        expected_auto[54] = 7'd15; // PCE / TG16 6BTN
        expected_auto[55] = 7'd53; // WII DRUMS
        expected_auto[56] = 7'd67; // Arcade Stick
        expected_auto[57] = 7'd78; // Super Scope
        expected_auto[58] = 7'd79; // Saturn Virtua Gun
        expected_auto[59] = 7'd80; // SMS Light Phaser
        expected_auto[60] = 7'd81; // Dreamcast Light Gun
        expected_auto[61] = 7'd38; // GEMINI PADDLES
        expected_auto[62] = 7'd68; // Dreamcast Wireless Pad
        expected_auto[63] = 7'd82; // Family Trainer
        expected_auto[64] = 7'd69; // Atari Trak-Ball
        expected_auto[65] = 7'd57; // PlayStation Digital
        expected_auto[67] = 7'd52; // WII GUITAR
        expected_auto[68] = 7'd54; // DJ HERO
        expected_auto[69] = 7'd55; // UDRAW TABLET
        expected_auto[70] = 7'd69; // Atari Trak-Ball
        expected_auto[71] = 7'd70; // Famicom NTT Data
        expected_auto[72] = 7'd71; // Fairchild Channel F
        expected_auto[73] = 7'd47; // DC FISHING ROD
        expected_auto[74] = 7'd45; // DC MARACAS
        expected_auto[75] = 7'd72; // PlayStation Guitar
        expected_auto[77] = 7'd73; // Atari 7800 Flashback
        expected_auto[78] = 7'd42; // XE-1 AP
        expected_auto[79] = 7'd74; // ColecoVision Wheel
        expected_auto[83] = 7'd75; // PlayStation Flight Stick
        expected_auto[115] = 7'd10; // PSX / DUALSHOCK
        expected_auto[119] = 7'd83; // PlayStation Alternate Analog
        expected_auto[121] = 7'd11; // PSX DUALSHOCK 2
        expected_auto[127] = 7'd49; // JOGCON
        #2;
        require(art_id==0,"power-on/no-detection has no invented body");

        // All 256 raw IDs in both ID namespaces. Vary the profile to expose
        // stale-profile leakage and prove actual identities outrank maps.
        for(namespace_index=0;namespace_index<2;namespace_index=namespace_index+1) begin
            id_legacy=namespace_index;
            for(raw_id=0;raw_id<256;raw_id=raw_id+1) begin
                controller_type=raw_id;
                expected=expected_auto[raw_id];
                if(id_legacy && raw_id==11) expected=10;
                if(id_legacy && raw_id==12) expected=11;
                effective_profile=1; #2;
                require(art_id===expected,"Auto identity is independent of RAW/unknown mapping");
                effective_profile=24; #2;
                require(art_id===expected,"Auto cannot inherit a residual Atari guide");
                effective_profile=63; #2;
                require(art_id===expected,"Auto ignores obsolete USB guide values");
            end
        end

        // Every LLAPI manual guide is selectable independently of detected
        // identity, while RAW and invalid/obsolete selections remain RAW.
        manual_selected=1;
        for(namespace_index=0;namespace_index<2;namespace_index=namespace_index+1) begin
            id_legacy=namespace_index;
            for(profile=0;profile<64;profile=profile+1) begin
                effective_profile=profile;
                expected=profile>=2 && profile<=56 ? profile : 0;
                controller_type=200; #2;
                require(art_id===expected,"manual guide must work with an unknown controller");
                controller_type=115; #2;
                require(art_id===expected,"manual guide overrides detected PSX and its namespace");
            end
        end

        // USB always draws the same generic pad, for all raw bytes, all
        // profile values and both manual/Auto states. No USB model inference.
        source_usb=1;
        for(raw_id=0;raw_id<256;raw_id=raw_id+1) begin
            controller_type=raw_id; id_legacy=raw_id&1;
            effective_profile=raw_id&63;
            for(manual_flag=0;manual_flag<2;manual_flag=manual_flag+1) begin
                manual_selected=manual_flag; #2;
                require(art_id===7'd1,"USB must remain generic even with stale LLAPI identity");
            end
        end

        // Exercise the real resolver and map. Unknown SNES firmware mapping
        // has no button-map claim, but must retain the SNES controller body.
        source_usb=0; id_legacy=0; manual_selected=0; manual_request=0;
        controller_type=27; firmware_map=0; #2;
        require(known_id && resolved_profile==3 && !mapping_known && integrated_art==3,
                "unknown firmware map must not hide a detected SNES body");
        firmware_map=1; #2;
        require(mapping_known && integrated_art==3,"FW3 changes labels without changing SNES identity");
        firmware_map=2; #2;
        require(mapping_known && integrated_art==3,"FW4 changes labels without changing SNES identity");
        firmware_map=3; #2;
        require(!mapping_known && integrated_art==3,"reserved/raw map keeps the physical body");

        // Live PSX/N64 swap and explicit manual RAW/other family selection.
        controller_type=115; #2;
        require(integrated_art==10,"PSX swap follows current physical identity");
        controller_type=19; #2;
        require(integrated_art==12,"N64 swap follows current physical identity");
        manual_request=1; #2;
        require(integrated_art==0,"manual RAW suppresses a known N64 body");
        controller_type=115; #2;
        require(integrated_art==0,"manual RAW remains explicit while the identity changes");
        manual_request=12; #2;
        require(integrated_art==12 && detected_name=="PLAYSTATION DUALSHOCK   ",
                "manual N64 body cannot change detected PSX identity");
        manual_request=0; #2;
        require(integrated_art==10,"returning to Auto restores the detected PSX body");
        controller_type=65; #2;
        require(resolved_profile==10 && integrated_art==57,
                "PSX digital has its own body despite sharing the PSX button-map family");
        controller_type=119; #2;
        require(resolved_profile==10 && integrated_art==83,
                "alternate PSX analog retains its own body");
        controller_type=83; #2;
        require(known_id && resolved_profile==1 && !mapping_known && integrated_art==75,
                "known flight stick must draw even when its button map is RAW");
        controller_type=45; #2;
        require(known_id && integrated_art==0,"undocumented SPEEK label must not invent a physical model");

        // Explicit legacy interpretation is limited to aliases11 and12.
        controller_type=11; #2;
        require(integrated_art==17,"modern ID11 is Jaguar");
        id_legacy=1; #2;
        require(integrated_art==10,"legacy ID11 is DualShock");
        controller_type=12; #2;
        require(integrated_art==11,"legacy ID12 is DualShock2");
        id_legacy=0; #2;
        require(!known_id && integrated_art==0,"modern ambiguous ID12 remains RAW");
        controller_type=66; #2;
        require(!known_id && integrated_art==0,"modern ambiguous ID66 remains RAW");
        manual_request=43; #2;
        require(!known_id && integrated_art==43,"explicit FM Towns guide is allowed without claiming detection");
        controller_type=0; manual_request=24; #2;
        require(!known_id && integrated_art==24,"manual Atari body is not automatic detection of ID0");
        source_usb=1; #2;
        require(integrated_art==1,"USB wins over explicit LLAPI manual family");
        source_usb=0; manual_request=0; controller_type=255; #2;
        require(!known_id && integrated_art==0,"no-report snapshot clears the previous body");
        $display("PASS art select: %0d checks, 256 IDs x two namespaces, all manual guides, generic USB, raw-map independence and live PSX/N64/manual transitions",checks);
        $finish;
    end
endmodule
