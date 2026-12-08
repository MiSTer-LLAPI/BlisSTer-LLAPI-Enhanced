// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Visual identity selection from controller_art.json and profiles.json.
// This does not select a button map, detect firmware or issue wire commands.
// The renderer supplies one coherent frame snapshot of these inputs.
module llapi_controller_art_select (
    input wire source_usb,
    input wire id_legacy,
    input wire manual_selected,
    input wire [7:0] controller_type,
    input wire [5:0] effective_profile,
    output reg [6:0] art_id
);
    localparam [6:0] ART_RAW = 7'd0;
    localparam [6:0] ART_USB = 7'd1;
    localparam [6:0] NO_ENTRY = 7'd127;

    // Only the two documented legacy aliases change namespace. In the
    // current namespace ID11 is Jaguar; ID12 is firmware-dependent/raw.
    wire [7:0] identity = id_legacy && controller_type == 8'd11 ? 8'd115 :
                          id_legacy && controller_type == 8'd12 ? 8'd121 :
                          controller_type;

    // Catalogue art IDs2..56 intentionally equal the LLAPI manual guide.
    // RAW1, Auto0 and obsolete USB guide values57..63 are not LLAPI bodies.
    wire [6:0] profile_art = effective_profile >= 6'd2 && effective_profile <= 6'd56 ?
                             {1'b0, effective_profile} : ART_RAW;

    function automatic [6:0] art_for_id(input [7:0] id);
        begin
            art_for_id = NO_ENTRY;
            case (id)
                8'd1: art_for_id = 7'd18; // COLECOVISION
                8'd2: art_for_id = 7'd25; // GX4000
                8'd3: art_for_id = 7'd8; // SATURN DIGITAL
                8'd4: art_for_id = 7'd22; // ATARI 7800
                8'd5: art_for_id = 7'd33; // VECTREX
                8'd6: art_for_id = 7'd21; // ATARI 5200
                8'd7: art_for_id = 7'd39; // SMS PADDLE
                8'd8: art_for_id = 7'd9; // SATURN ANALOG
                8'd9: art_for_id = 7'd13; // GAMECUBE
                8'd10: art_for_id = 7'd34; // PIPPIN ATMARK
                8'd11: art_for_id = 7'd17; // JAGUAR
                8'd13: art_for_id = 7'd36; // WII NUNCHUK
                8'd14: art_for_id = 7'd20; // INTELLIVISION
                8'd15: art_for_id = 7'd76; // Dreamcast ASCII Pad
                8'd16: art_for_id = 7'd29; // DREAMCAST
                8'd17: art_for_id = 7'd2; // NES
                8'd18: art_for_id = 7'd48; // GAMECUBE WHEEL
                8'd19: art_for_id = 7'd12; // NINTENDO 64
                8'd20: art_for_id = 7'd5; // MEGA DRIVE 3BTN
                8'd21: art_for_id = 7'd6; // MEGA DRIVE 6BTN
                8'd22: art_for_id = 7'd7; // MASTER SYSTEM
                8'd23: art_for_id = 7'd14; // PCE / TG16 2BTN
                8'd24: art_for_id = 7'd26; // AMIGA CD32
                8'd25: art_for_id = 7'd27; // 3DO
                8'd26: art_for_id = 7'd28; // PC-FX
                8'd27: art_for_id = 7'd3; // SNES
                8'd28: art_for_id = 7'd50; // LIGHT GUN
                8'd29: art_for_id = 7'd32; // VIRTUAL BOY
                8'd30: art_for_id = 7'd40; // ARKANOID / VAUS
                8'd31: art_for_id = 7'd30; // WII CLASSIC
                8'd32: art_for_id = 7'd58; // Wii MotionPlus
                8'd33: art_for_id = 7'd44; // PHILIPS CD-I
                8'd34: art_for_id = 7'd19; // COLECO SAC
                8'd35: art_for_id = 7'd46; // DC TWIN STICK
                8'd36: art_for_id = 7'd51; // POWER PAD / FC
                8'd37: art_for_id = 7'd59; // 3DO Analog Joystick
                8'd38: art_for_id = 7'd60; // Gravis Xterminator
                8'd39: art_for_id = 7'd61; // Microsoft SideWinder
                8'd40: art_for_id = 7'd62; // Interact Hammerhead FX
                8'd41: art_for_id = 7'd37; // ATARI PADDLES
                8'd42: art_for_id = 7'd41; // BALLY ASTROCADE
                8'd43: art_for_id = 7'd23; // ATARI KEYPAD
                8'd44: art_for_id = 7'd63; // ZX Spectrum Joystick
                8'd45: art_for_id = 7'd0; // RAW / NO ART
                8'd46: art_for_id = 7'd35; // PC GAMEPORT
                8'd47: art_for_id = 7'd4; // SNES NTT KEYPAD
                8'd48: art_for_id = 7'd64; // ColecoVision Flashback
                8'd49: art_for_id = 7'd16; // NEO GEO
                8'd50: art_for_id = 7'd65; // Atari 5200 Trak-Ball
                8'd51: art_for_id = 7'd31; // NEGCON
                8'd52: art_for_id = 7'd66; // Famicom Controller
                8'd53: art_for_id = 7'd77; // Famicom Arkanoid
                8'd54: art_for_id = 7'd15; // PCE / TG16 6BTN
                8'd55: art_for_id = 7'd53; // WII DRUMS
                8'd56: art_for_id = 7'd67; // Arcade Stick
                8'd57: art_for_id = 7'd78; // Super Scope
                8'd58: art_for_id = 7'd79; // Saturn Virtua Gun
                8'd59: art_for_id = 7'd80; // SMS Light Phaser
                8'd60: art_for_id = 7'd81; // Dreamcast Light Gun
                8'd61: art_for_id = 7'd38; // GEMINI PADDLES
                8'd62: art_for_id = 7'd68; // Dreamcast Wireless Pad
                8'd63: art_for_id = 7'd82; // Family Trainer
                8'd64: art_for_id = 7'd69; // Atari Trak-Ball
                8'd65: art_for_id = 7'd57; // PlayStation Digital
                8'd67: art_for_id = 7'd52; // WII GUITAR
                8'd68: art_for_id = 7'd54; // DJ HERO
                8'd69: art_for_id = 7'd55; // UDRAW TABLET
                8'd70: art_for_id = 7'd69; // Atari Trak-Ball
                8'd71: art_for_id = 7'd70; // Famicom NTT Data
                8'd72: art_for_id = 7'd71; // Fairchild Channel F
                8'd73: art_for_id = 7'd47; // DC FISHING ROD
                8'd74: art_for_id = 7'd45; // DC MARACAS
                8'd75: art_for_id = 7'd72; // PlayStation Guitar
                8'd77: art_for_id = 7'd73; // Atari 7800 Flashback
                8'd78: art_for_id = 7'd42; // XE-1 AP
                8'd79: art_for_id = 7'd74; // ColecoVision Wheel
                8'd83: art_for_id = 7'd75; // PlayStation Flight Stick
                8'd115: art_for_id = 7'd10; // PSX / DUALSHOCK
                8'd119: art_for_id = 7'd83; // PlayStation Alternate Analog
                8'd121: art_for_id = 7'd11; // PSX DUALSHOCK 2
                8'd127: art_for_id = 7'd49; // JOGCON
                default: begin end
            endcase
        end
    endfunction

    // Guard the family fallback with actual documented identity. An unknown
    // ID must never inherit a previous frame's effective_profile. ID45 is a
    // known vendor label with an explicit ART_RAW entry above, not a model.
    function automatic known_identity(input [7:0] id);
        begin
            known_identity =
                (id >= 8'd1 && id <= 8'd79 && id != 8'd12 &&
                 id != 8'd66 && id != 8'd76) ||
                id == 8'd83 || id == 8'd115 || id == 8'd119 ||
                id == 8'd121 || id == 8'd127;
        end
    endfunction

    wire [6:0] identified_art = art_for_id(identity);
    always_comb begin
        art_id = ART_RAW;
        if (source_usb)
            art_id = ART_USB;
        else if (manual_selected)
            art_id = profile_art;
        else if (identified_art != NO_ENTRY)
            art_id = identified_art;
        else if (known_identity(identity))
            art_id = profile_art;
    end
endmodule
