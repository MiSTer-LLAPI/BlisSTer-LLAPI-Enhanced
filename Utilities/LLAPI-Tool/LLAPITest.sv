// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// Standalone controller laboratory using the official MiSTer Main ABI.
// Native SNAC readers and LLAPI share one exclusive USER_IO owner. No game logic.
module emu (
    `include "sys/emu_ports.vh"
);
    wire clk_sys;
    wire pll_locked;
    llapi_test_pll pll (
        .refclk(CLK_50M), .rst(1'b0), .outclk_0(clk_sys), .locked(pll_locked)
    );
    // LOCKED is asynchronous to the PLL output. Qualify it through two
    // registers before allowing any diagnostic state machine to leave reset.
    (* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION FORCED" *)
    reg [1:0] pll_locked_sync = 0;
    always @(posedge clk_sys)
        pll_locked_sync <= {pll_locked_sync[0], pll_locked};

    assign ADC_BUS = 'Z;
    assign {UART_RTS, UART_DTR} = 0;
    assign {SD_SCK, SD_MOSI, SD_CS} = 'Z;
    assign {SDRAM_DQ, SDRAM_A, SDRAM_BA, SDRAM_CLK, SDRAM_CKE,
            SDRAM_DQML, SDRAM_DQMH, SDRAM_nWE, SDRAM_nCAS, SDRAM_nRAS, SDRAM_nCS} = 'Z;
    assign {DDRAM_CLK, DDRAM_BURSTCNT, DDRAM_ADDR, DDRAM_DIN,
            DDRAM_BE, DDRAM_RD, DDRAM_WE} = '0;
`ifdef MISTER_DUAL_SDRAM
    assign {SDRAM2_DQ, SDRAM2_A, SDRAM2_BA, SDRAM2_CLK,
            SDRAM2_nCS, SDRAM2_nCAS, SDRAM2_nRAS, SDRAM2_nWE} = 'Z;
`endif
`ifdef MISTER_FB
    assign FB_EN=0, FB_FORMAT=0, FB_WIDTH=0, FB_HEIGHT=0;
    assign FB_BASE=0, FB_STRIDE=0, FB_FORCE_BLANK=0;
`ifdef MISTER_FB_PALETTE
    assign FB_PAL_CLK=clk_sys, FB_PAL_ADDR=0, FB_PAL_DOUT=0, FB_PAL_WR=0;
`endif
`endif
    assign VGA_SL=0, VGA_F1=0, VGA_SCALER=0, VGA_DISABLE=0;
    assign HDMI_FREEZE=0, HDMI_BLACKOUT=0, HDMI_BOB_DEINT=0;
    assign VIDEO_ARX=13'd4, VIDEO_ARY=13'd3;
    assign AUDIO_S=0, AUDIO_L=0, AUDIO_R=0, AUDIO_MIX=0;
    assign LED_DISK=0, LED_POWER=0, BUTTONS=0;
    assign CLK_VIDEO=clk_sys;

    `include "build_id.v"
    localparam PROFILE_OPTIONS = {
        "Auto,Raw,NES,SNES,SNES NTT,Mega Drive 3,Mega Drive 6,SMS,",
        "Saturn Digital,Saturn Analog,PSX DualShock,PSX DS2,N64,GameCube,",
        "PCE 2,PCE 6,Neo Geo,Jaguar,Coleco,Coleco SAC,Intellivision,",
        "Atari 5200,Atari 7800,Atari Keypad,Atari 2600,GX4000,",
        "Amiga CD32,3DO,PC-FX,Dreamcast,Wii Classic,NeGcon,",
        "Virtual Boy,Vectrex,Pippin,GamePort,Wii Nunchuk,Atari Paddles,",
        "Gemini Paddles,SMS Paddle,Arkanoid-VAUS,Bally,XE-1AP,FM Towns,",
        "CD-i,DC Maracas,DC Twin Stick,DC Fishing,GC Wheel,JogCon,",
        "Light Gun,PowerPad-Trainer,Wii Guitar,Wii Drums,DJ Hero,uDraw,",
        "Atari Driving"
    };
    localparam BIT_OPTIONS = "0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31";
    // Official Main menu.cpp handles T/R by writing the selected status bit
    // to 1 and then 0. Positive-edge qualification below is one action/click.
    // Both native inputs share status[90]. H9/h9 expose that native mode in
    // each USB selector without changing its existing status[72]/[73] bit.
    // Only one P7 title is visible. The user port is shared by both players.
    localparam CONF_STR = {
        "Controller Lab;;",
        "-,Connections: USER / USB;",
        "DEO[90],User port mode,LLAPI,SNAC;",
        "H9P7,LLAPI setup;",
        "h9P7,SNAC setup;",
        "H9HAO[72],P1 input,LLAPI,USB (MiSTer);",
        "h9HAO[72],P1 input,SNAC,USB (MiSTer);",
        "hAO[72],P1 input,Unavailable,USB (MiSTer);",
        "H9HBO[73],P2 input,LLAPI,USB (MiSTer);",
        "h9HBO[73],P2 input,SNAC,USB (MiSTer);",
        "hBO[73],P2 input,Unavailable,USB (MiSTer);",
        "hAHB-,P1 can use USB;",
        "HAhB-,P2 can use USB;",
        "hAhB-,Check system and adapter;",
        "H9D9DEP7O[98],LLAPI adapter,BlisSTer 2P,GPA Adv. 1P;",
        "H9P7-,BlisSTer supports P1 and P2;",
        "H9P7-,GPA uses P1 only;",
        "h9P7O[94:91],SNAC system,NES-Famicom,SNES,MD 3 buttons,MD 6 buttons,Master System,PCE 2 buttons,PCE 6 buttons,Saturn Digital,Saturn 3D,Atari 2600,Atari 7800,PlayStation,Nintendo 64;",
        "h9P7O[96:95],Adapter,Classic / Mini,PSX 2P,N64 4P,Classic 1P;",
        "hDP7O[97],N64 bank,Ports 1-2,Ports 3-4;",
        "h9P7-,One system for both players;",
        "H6P7-,Single port: Classic 1P;",
        "H6P7-,Dual port: Classic / Mini;",
        "H6P7-,Sampling cannot detect pads;",
        "h9h6HDP7-,PSX requires PSX 2P;",
        "h9h6HDP7-,N64 Mini uses P1 only;",
        "h9h6HDP7-,PCE6 needs buffered adapter;",
        "hDP7-,Select a pair of N64 ports;",
        "h9P7-,SNAC rumble unavailable;",
        "P7-,USB: main menu P1/P2 input;",
        "O[101:100],Display mode,Diagnostic,Classic,Performance,Diagnostic;",
        "P1,Controller settings;",
        "P1O[99],Edit port,Port 1,Port 2;",
        "HFDAP1O[3],Enabled,On,Off;",
        "HFD4P1O[44:39],Diagram,",PROFILE_OPTIONS,";",
        "HFD4P1O[75:74],Button map,Auto,3.x,4.x,Raw;",
        "HFD4P1T[102],Smart map test;",
        "HFh4H7P1O[106:104],USB diagram,Generic,PS4,PS5,Xbox,Switch,Generic,Generic,Generic;",
        "HFD4P1O[6],LLAPI driver,Enhanced,Legacy + Josh;",
        "HFD4P1O[80],Driver version,1.2,1.3 EXP;",
        "HFD4P1O[8],Polling mode,Immediate,Frame sync;",
        "HFD4HCP1O[10],ACK mode,Extended,Standard;",
        "HFhCP1-,GPA ACK: Extended;",
        "HFD4P1O[51],ID table,Current,Legacy IDs;",
        "hFDBP1O[4],Enabled,On,Off;",
        "hFD5P1O[50:45],Diagram,",PROFILE_OPTIONS,";",
        "hFD5P1O[77:76],Button map,Auto,3.x,4.x,Raw;",
        "hFD5P1T[103],Smart map test;",
        "hFh5H8P1O[109:107],USB diagram,Generic,PS4,PS5,Xbox,Switch,Generic,Generic,Generic;",
        "hFD5P1O[7],LLAPI driver,Enhanced,Legacy + Josh;",
        "hFD5P1O[81],Driver version,1.2,1.3 EXP;",
        "hFD5P1O[9],Polling mode,Immediate,Frame sync;",
        "hFD5P1O[11],ACK mode,Extended,Standard;",
        "hFD5P1O[52],ID table,Current,Legacy IDs;",
        "HFH4P1-,Diagram resets Auto on swap;",
        "hFH5P1-,Diagram resets Auto on swap;",
        "HFh4H7P1-,USB manual / OSD pauses;",
        "hFh5H8P1-,USB manual / OSD pauses;",
        "HFh7HAP1-,SNAC picture uses protocol;",
        "hFh8HBP1-,SNAC picture uses protocol;",
        "HFhAP1-,Native port unavailable;",
        "hFhBP1-,Native port unavailable;",
        "P1-,Smart map: live LLAPI Auto;",
        "P1-,Driver/ID/map: LLAPI only;",
        "-,Tests;",
        "P3,Autofire tests;",
        "P3-,Port 1;",
        "DAP3O[12],Generator,Off,Hold;",
        "DAP3O[24:20],Raw bit,",BIT_OPTIONS,";",
        "DAP3O[16:14],Rate,5 Hz,10 Hz,15 Hz,20 Hz,30 Hz;",
        "P3-,Port 2;",
        "DBP3O[13],Generator,Off,Hold;",
        "DBP3O[29:25],Raw bit,",BIT_OPTIONS,";",
        "DBP3O[19:17],Rate,5 Hz,10 Hz,15 Hz,20 Hz,30 Hz;",
        "P3-,Raw and generated separate;",
        "P4,Analog calibration;",
        "P4-,Port 1;",
        "DAP4O[56],Display,Raw,Calibrated;",
        "DAP4T[58],Capture center;",
        "DAP4O[62:60],Deadzone,0,2,4,8,16;",
        "DAP4O[66],Invert X,Off,On;",
        "DAP4O[67],Invert Y,Off,On;",
        "DAP4O[70],Swap sticks,Off,On;",
        "P4-,Port 2;",
        "DBP4O[57],Display,Raw,Calibrated;",
        "DBP4T[59],Capture center;",
        "DBP4O[65:63],Deadzone,0,2,4,8,16;",
        "DBP4O[68],Invert X,Off,On;",
        "DBP4O[69],Invert Y,Off,On;",
        "DBP4O[71],Swap sticks,Off,On;",
        "P4-,Display only / USB pre-OSD;",
        "P5,Rumble tests;",
        "P5O[89],LLAPI auto PSX-N64,On,Off;",
        "h9P5-,SNAC rumble unavailable;",
        "P5O[35:33],Duration byte,08,10,20,40,60,80,C0,FF;",
        "P5O[38:36],Level byte,10,20,40,60,80,A0,C0,FF;",
        "P5O[79:78],USB motors,Both,Large,Small;",
        "D7P5T[30],Test port 1;",
        "D8P5T[31],Test port 2;",
        "P5T[32],Stop both tests;",
        "P5-,Legacy: Josh finite jolts;",
        "P5-,Enhanced: params/start/stop;",
        "P5-,USB: 250ms Main request;",
        "P5-,Sent does not prove motion;",
        "P8,Performance tests;",
        "P8O[110],Performance page,Timing,Analog;",
        "P8-,Port 1;",
        "DAP8O[111],Stick,Left,Right;",
        "DAP8T[113],Start analog test;",
        "P8-,Port 2;",
        "DBP8O[112],Stick,Left,Right;",
        "DBP8T[114],Start analog test;",
        "P8-,Keep stick centered first;",
        "P8-,Then sweep outer gate;",
        "P8-,Select Performance display;",
        "P2,General options;",
        "P2O[1],Inputs,On,Off;",
        "P2O[55],User port OSD,Continue,Suspend;",
        "P2O[54:53],LLAPI sync,60 Hz,50 Hz,Video 59.52 Hz,None;",
        "P2-;",
        "P2T[2],Clear statistics;",
        "P2R[0],Reset laboratory;",
        "P2-;",
        "P2-,USB input pauses in OSD;",
        "P2-,OSD option: user port only;",
        "P2-,Sync: LLAPI stimulus only;",
        "P6,BlisSTer firmware;",
        "P6O[82],Firmware mode,Off,On;",
        "P6O[84:83],Target port,Port 1,Port 2,Both ports;",
        "D3P6T[85],Check package;",
        "D0P6T[86],Prepare update;",
        "D1P6T[87],Confirm RESET step;",
        "D2P6T[88],Cancel operation;",
        "P6-;",
        "P6-,Target 3.0.034.1 / EXP;",
        "P6-,BlisSTer firmware only;",
        "P6-,Installed firmware: unknown;",
        "P6-,Hold target RESET to flash;",
        "P6-,Release RESET when prompted;",
        "P6-,Use keyboard or USB pad;",
        "P6-,Tests pause in this mode;",
        "J1,South,East,West,North,L1,R1,Select,Start,L3,R3,L2,R2;",
        "v,1;",
        "V,Controller Lab 1.3.0-dev ",`BUILD_DATE
    };

    wire [127:0] status, guide_status_in;
    wire guide_status_set;
    wire [1:0][31:0] usb_joystick;
    wire [1:0][15:0] usb_left, usb_right, usb_rumble_request;
    wire [1:0][7:0] usb_lt, usb_rt, usb_paddle;
    wire [1:0][8:0] usb_spinner;
    wire [1:0] hps_buttons;
    wire forced_scandoubler;
    wire firmware_hold_tests,firmware_linked,firmware_pending,firmware_ports_quiet;
    wire [3:0] firmware_state;
    wire [1:0] firmware_active_port;
    wire [7:0] firmware_progress,firmware_flags,firmware_error;
    wire [3:0] firmware_menu_disable;
    // Mask D exposes the N64 bank only when it routes a physical pair.
    // Mask 6 hides the NES/SNES wiring help for every other protocol.
    wire show_n64_bank = status[90] && status[94:91]==12 && status[96:95]==2;
    wire hide_serial_help = !status[90] || status[94:91]>1;
    hps_io #(.CONF_STR(CONF_STR)) hps_io (
        .clk_sys(clk_sys), .HPS_BUS(HPS_BUS), .EXT_BUS(), .gamma_bus(),
        .buttons(hps_buttons), .status(status), .status_in(guide_status_in),
        .status_set(guide_status_set), .status_menumask({status[99],firmware_hold_tests,show_n64_bank,
            !status[90] && status[98] && !source_usb[0],port_unavailable,status[90],
            source_snac[1] || port_unavailable[1],source_snac[0] || port_unavailable[0],hide_serial_help,
            source_usb[1] || source_snac[1] || port_unavailable[1],
            source_usb[0] || source_snac[0] || port_unavailable[0],firmware_menu_disable}),
        .forced_scandoubler(forced_scandoubler), .ps2_key(),
        .info_req(1'b0), .info(8'd0), .ioctl_wait(1'b0),
        .new_vmode(1'b0), .video_rotated(1'b0),
        .joystick_0(usb_joystick[0]), .joystick_1(usb_joystick[1]),
        .joystick_l_analog_0(usb_left[0]), .joystick_l_analog_1(usb_left[1]),
        .joystick_r_analog_0(usb_right[0]), .joystick_r_analog_1(usb_right[1]),
        .joystick_lt_analog_0(usb_lt[0]), .joystick_lt_analog_1(usb_lt[1]),
        .joystick_rt_analog_0(usb_rt[0]), .joystick_rt_analog_1(usb_rt[1]),
        .paddle_0(usb_paddle[0]), .paddle_1(usb_paddle[1]),
        .spinner_0(usb_spinner[0]), .spinner_1(usb_spinner[1]),
        .joystick_0_rumble(usb_rumble_request[0]), .joystick_1_rumble(usb_rumble_request[1]),
        .joystick_2_rumble(16'd0), .joystick_3_rumble(16'd0),
        .joystick_4_rumble(16'd0), .joystick_5_rumble(16'd0)
    );
    reg [5:0] startup = 0;
    always @(posedge clk_sys) if(!(&startup)) startup <= startup+1'b1;
    wire core_reset = RESET || status[0] || hps_buttons[1] ||
                      !pll_locked_sync[1] || !(&startup);
    reg old_clear = 0;
    always @(posedge clk_sys) old_clear <= status[2];
    wire clear_stats = status[2] && !old_clear;

    // Transport timing stimulus is independent of the fixed 59.52 Hz raster.
    // All choices are generated in clk_sys; no extra asynchronous clock exists.
    wire video_vblank, video_frame_start;
    reg [19:0] sync_counter = 0;
    reg generated_sync = 0;
    reg [1:0] previous_sync_mode = 0;
    wire [19:0] sync_limit = status[54:53] == 1 ? 20'd999999 : 20'd833332;
    always @(posedge clk_sys) begin
        generated_sync <= 0;
        previous_sync_mode <= status[54:53];
        if(core_reset || previous_sync_mode != status[54:53]) sync_counter <= 0;
        else if(sync_counter == sync_limit) begin sync_counter <= 0; generated_sync <= 1; end
        else sync_counter <= sync_counter+1'b1;
    end
    wire poll_sync = status[54:53] == 2 ? video_vblank :
                     status[54:53] == 3 ? 1'b0 : generated_sync;

    wire [1:0] source_usb = {status[73],status[72]};
    wire [1:0] source_snac = ~source_usb & {2{status[90]}};
    reg [1:0] previous_source_usb = 0;
    reg [7:0] previous_snac_settings = 0;
    reg previous_llapi_adapter = 0;
    always @(posedge clk_sys) begin
        previous_source_usb <= source_usb;
        previous_snac_settings <= status[97:90];
        previous_llapi_adapter <= status[98];
    end
    wire snac_settings_changed = previous_snac_settings[0] != status[90] ||
        (status[90] && previous_snac_settings[7:1] != status[97:91]);
    wire llapi_adapter_changed = !status[90] && previous_llapi_adapter != status[98];
    wire [1:0] source_changed = (previous_source_usb ^ source_usb) |
        (~source_usb & {2{snac_settings_changed || llapi_adapter_changed}});
    wire snac_llapi_allow, snac_active, snac_bank, snac_switch_pending;
    wire snac_session_changed, snac_bus_quiet, snac_configuration_ok;
    wire [3:0] snac_protocol;
    wire [1:0] snac_adapter, snac_enabled_ports, snac_supported_ports;
    // GPA through the documented level shifter exposes P1 only. Native
    // capabilities come from the active SNAC host, not guessed pad presence.
    // A Main USB source is independent of either physical adapter.
    wire [1:0] port_unavailable = ~source_usb & (status[90] ?
        ~snac_supported_ports : {status[98],1'b0});
    wire [1:0] snac_update, snac_valid, snac_fault, snac_presence_known;
    wire [1:0][1:0] snac_fault_code;
    wire [1:0][31:0] snac_buttons;
    wire [1:0][71:0] snac_analog;
    wire [1:0][7:0] snac_device_id;
    wire [1:0][63:0] snac_native_report;
    reg [1:0][63:0] captured_snac_native = 0;
    wire [1:0][6:0] snac_art_id;
    wire [1:0][5:0] snac_profile;
    wire [1:0][191:0] snac_name, snac_cable_name;
    wire [1:0][127:0] snac_guide_name;
    wire [1:0][767:0] snac_button_labels, llapi_button_labels;
    wire [1:0][287:0] snac_axis_labels, llapi_axis_labels;
    wire [1:0][191:0] llapi_cable_name;
    wire [1:0] snac_mapping_known, llapi_mapping_known, llapi_manual_selected;
    wire [1:0] physical_enabled, physical_valid, physical_update, physical_fault, physical_changed;
    wire [1:0][1:0] physical_fault_code;
    wire [1:0][31:0] physical_buttons;
    wire [1:0][71:0] physical_analog;
    wire [1:0][7:0] physical_type;
    reg [1:0][7:0] previous_snac_id = 0;
    reg [1:0] previous_snac_valid = 0;
    always @(posedge clk_sys) begin
        previous_snac_valid <= snac_valid;
        if(snac_update[0]) previous_snac_id[0] <= snac_device_id[0];
        if(snac_update[1]) previous_snac_id[1] <= snac_device_id[1];
    end
    wire [1:0][1:0] firmware_map = {status[77:76],status[75:74]};
    wire [1:0] usb_osd_paused = source_usb & {2{OSD_STATUS}};
    wire [1:0] input_enabled, observation_enabled;
    wire [1:0] selected_valid, selected_update, selected_type_changed;
    wire [1:0] selected_seen, selected_interval_valid, selected_fault_seen, selected_modes_valid;
    wire [1:0][7:0] selected_type, selected_modes;
    wire [1:0][31:0] selected_buttons;
    wire [1:0][71:0] selected_analog;
    wire [1:0][31:0] selected_age, selected_interval, selected_max_interval, selected_count;
    wire [1:0] usb_valid, usb_state_seen, usb_update, usb_change_seen, usb_interval_valid;
    wire [1:0][31:0] usb_buttons, usb_change_count, usb_age, usb_interval, usb_max_interval;
    wire [1:0][71:0] usb_analog;
    wire [1:0] usb_rumble_busy, llapi_rumble_busy;
    wire [1:0][3:0] usb_rumble_result;
    wire [1:0][31:0] usb_rumble_count, displayed_rumble_count;
    wire [1:0][767:0] button_labels;
    wire [1:0][287:0] axis_labels;
    wire [1:0][191:0] cable_name;
    wire [1:0] mapping_known;
    wire [1:0][5:0] effective_profile, mapped_profile;
    wire [1:0] port_enabled, legacy_mode, v13_mode, immediate_mode, extended_ack_mode;
    wire [1:0] switch_pending, profile_changed;
    wire [1:0] latch_out, data_out;
    wire [1:0][7:0] controller_type, modes;
    wire [1:0][31:0] raw_buttons;
    wire [1:0][71:0] raw_analog;
    wire [1:0] modes_valid, snapshot_valid, snapshot_update, link_fault, type_changed;
    wire [1:0][1:0] fault_reason, transport_last_fault;
    wire [1:0] legacy_jolt_sent, cmd_valid, cmd_ready, cmd_done;
    wire [1:0][7:0] cmd_opcode, cmd_error;
    wire [1:0][15:0] cmd_payload;
    wire [1:0][103:0] cmd_reply;
    wire [1:0][3:0] cmd_reply_length;

    wire [1:0] diag_enabled, diag_valid, report_seen, interval_valid, fault_seen;
    wire [1:0][31:0] age_us, last_interval_us, max_interval_us;
    wire [1:0][31:0] report_count, fault_count, timeout_count, rejected_count;
    wire [1:0][31:0] receive_timeout_count, type_change_count;
    wire [1:0][1:0] last_fault_reason;
    wire [1:0][7:0] captured_type, captured_modes;
    wire [1:0][31:0] captured_buttons;
    wire [1:0][71:0] captured_analog;
    wire [1:0] captured_modes_valid;
    reg [1:0] captured_update=0, captured_type_changed=0;
    always @(posedge clk_sys) begin
        captured_update <= physical_update;
        captured_type_changed <= physical_changed;
    end

    wire [1:0] auto_raw_known, auto_raw, auto_armed, auto_running, auto_output;
    wire [1:0][7:0] auto_hz;
    wire [1:0][31:0] auto_press_count, auto_release_count, auto_output_count;
    wire [1:0] auto_interval_valid;
    wire [1:0][31:0] auto_interval_us;
    wire [1:0][4:0] auto_button = {status[29:25],status[24:20]};
    wire [1:0][2:0] auto_rate = {status[19:17],status[16:14]};
    wire [1:0] auto_hold = {status[13],status[12]};

    wire [1:0] enhanced_busy, enhanced_active, enhanced_stop_pending;
    wire [1:0] legacy_busy, legacy_rumble_enable;
    wire [1:0][3:0] enhanced_result, legacy_result, rumble_result;
    wire [1:0][7:0] enhanced_error, rumble_error;
    wire [1:0] rumble_busy, rumble_active, rumble_stop_pending;
    reg [31:0] rumble_count [0:1];
    initial begin
        rumble_count[0] = 32'd0;
        rumble_count[1] = 32'd0;
    end
    function automatic [7:0] duration_byte(input [2:0] option_index);
        case(option_index)
            0:duration_byte=8'h08; 1:duration_byte=8'h10;
            2:duration_byte=8'h20; 3:duration_byte=8'h40;
            4:duration_byte=8'h60; 5:duration_byte=8'h80;
            6:duration_byte=8'hC0; default:duration_byte=8'hFF;
        endcase
    endfunction
    function automatic [7:0] level_byte(input [2:0] option_index);
        case(option_index)
            0:level_byte=8'h10; 1:level_byte=8'h20;
            2:level_byte=8'h40; 3:level_byte=8'h60;
            4:level_byte=8'h80; 5:level_byte=8'hA0;
            6:level_byte=8'hC0; default:level_byte=8'hFF;
        endcase
    endfunction
    wire [7:0] selected_duration=duration_byte(status[35:33]);
    wire [7:0] selected_level=level_byte(status[38:36]);
    // Both=0, Large=1, Small=2; reserved3 requests neither motor.
    wire [7:0] usb_large_level=status[79]?8'd0:selected_level;
    wire [7:0] usb_small_level=status[78]?8'd0:selected_level;
    wire [1:0][7:0] rumble_duration,rumble_level;
    wire [1:0] auto_rumble_request,auto_rumble_notice_active;
    wire [1:0][1:0] auto_rumble_notice_kind;
    wire [1:0][191:0] detected_name, llapi_detected_name;
    wire [1:0][127:0] llapi_guide_name;
    wire [1:0][3:0] llapi_layout_kind;
    wire [1:0][127:0] guide_name;
    wire [1:0][127:0] transport_name;
    wire [1:0][7:0] display_type;
    wire [1:0] manual_selected, known_id;
    wire [1:0][3:0] layout_kind;
    wire [1:0][5:0] manual_profile;
    wire [1:0] guide_session_changed, guide_observe_enable;
    llapi_profile_follow profile_follow (
        .clk(clk_sys),.reset(core_reset),.status(status),.source_usb(source_usb | source_snac),
        .observe_enable(guide_observe_enable),.report_valid(selected_valid),
        .report_update(selected_update),.controller_type(selected_type),
        .manual_profile(manual_profile),.session_changed(guide_session_changed),
        .status_in(guide_status_in),.status_set(guide_status_set)
    );
    wire [1:0][71:0] adjusted_analog, minimum_analog, maximum_analog, center_analog;
    wire [1:0] center_valid, range_valid;
    wire [1:0][7:0] deadzone;
    wire [1:0][2:0] deadzone_select={status[65:63],status[62:60]};

    wire [1:0][2:0] usb_visual={status[109:107],status[106:104]};
    function automatic [127:0] usb_guide(input [2:0] style);
        case(style)
            1:usb_guide="USB PS4 GUIDE   ";
            2:usb_guide="USB PS5 GUIDE   ";
            3:usb_guide="USB XBOX GUIDE  ";
            4:usb_guide="USB SWITCH GUIDE";
            default:usb_guide="USB GENERIC PAD ";
        endcase
    endfunction
    wire [1:0][2:0] smart_map_state;
    wire [1:0][1:0] stick_state;
    wire [1:0][7:0] stick_dx,stick_dy,stick_sectors;
    wire [1:0][15:0] stick_min_sq,stick_max_sq;
    wire [1:0] performance_ready;
    wire [1:0][31:0] performance_time,repeat_period;
    wire [1:0][7:0] repeat_rate;
    wire [1:0] repeat_ready,repeat_regular;
    wire [1:0][31:0] performance_min,performance_mean,performance_max,performance_jitter;
    genvar p;
    generate for(p=0;p<2;p=p+1) begin: ports
        localparam integer LATCH_PIN = p==0 ? 0 : 4;
        localparam integer DATA_PIN = p==0 ? 1 : 5;
        wire slot_enabled = !status[1] && !status[3+p] && !firmware_hold_tests && !port_unavailable[p];
        wire requested_enable = slot_enabled && !source_usb[p] && snac_llapi_allow &&
                                !(status[55] && OSD_STATUS) && !llapi_adapter_changed;
        wire input_reset = core_reset || source_changed[p] ||
            (!source_usb[p] && (snac_session_changed || (!source_snac[p] && profile_changed[p])));
        assign physical_enabled[p] = source_snac[p] ? snac_enabled_ports[p] :
            (!status[90] && !snac_active && !port_unavailable[p] && port_enabled[p]);
        assign physical_valid[p] = source_snac[p] ? snac_valid[p] : snapshot_valid[p];
        assign physical_update[p] = source_snac[p] ? snac_update[p] : snapshot_update[p];
        assign physical_fault[p] = source_snac[p] ? snac_fault[p] : link_fault[p];
        assign physical_fault_code[p] = source_snac[p] ? snac_fault_code[p] : fault_reason[p];
        assign physical_buttons[p] = source_snac[p] ? snac_buttons[p] : raw_buttons[p];
        // Hosts publish LX,LY,RX,RY,LT,RT. The existing measurement path
        // uses LX,LY,LT,RX,RY,RT; preserve its calibration/swap semantics.
        assign physical_analog[p] = source_snac[p] ?
            {snac_analog[p][71:40],snac_analog[p][31:16],snac_analog[p][39:32],snac_analog[p][15:0]} : raw_analog[p];
        assign physical_type[p] = source_snac[p] ? snac_device_id[p] : controller_type[p];
        assign physical_changed[p] = source_snac[p] ? (snac_update[p] &&
            (!previous_snac_valid[p] || previous_snac_id[p] != snac_device_id[p])) : type_changed[p];
        // Keep native bytes on the same capture edge as the normalized state.
        always @(posedge clk_sys) begin
            if (input_reset || !snac_valid[p]) captured_snac_native[p] <= 0;
            else if (snac_update[p] && physical_enabled[p])
                captured_snac_native[p] <= snac_native_report[p];
        end
        // Main suppresses USB button/trigger state in OSD. Suspend observation
        // to avoid treating that synthetic neutral state as physical input.
        assign observation_enabled[p] = source_usb[p] ?
            (slot_enabled && !OSD_STATUS) : physical_enabled[p];
        assign input_enabled[p] = source_usb[p] ? slot_enabled : diag_enabled[p];
        assign selected_valid[p] = source_usb[p] ? usb_valid[p] : diag_valid[p];
        assign selected_update[p] = source_usb[p] ? usb_update[p] : captured_update[p];
        assign selected_type_changed[p] = !source_usb[p] &&
            (captured_type_changed[p] || guide_session_changed[p]);
        assign guide_observe_enable[p] = !source_snac[p] && requested_enable && port_enabled[p] && !switch_pending[p];
        assign selected_buttons[p] = source_usb[p] ? usb_buttons[p] : captured_buttons[p];
        assign selected_analog[p] = source_usb[p] ? usb_analog[p] : captured_analog[p];
        assign selected_type[p] = source_usb[p] ? 8'd0 : captured_type[p];
        assign selected_modes[p] = source_usb[p] ? 8'd0 : captured_modes[p];
        assign selected_modes_valid[p] = !source_usb[p] && !source_snac[p] && captured_modes_valid[p];
        assign selected_fault_seen[p] = !source_usb[p] && fault_seen[p];
        assign selected_seen[p] = source_usb[p] ? usb_change_seen[p] : report_seen[p];
        assign selected_interval_valid[p] = source_usb[p] ? usb_interval_valid[p] : interval_valid[p];
        assign selected_age[p] = source_usb[p] ? usb_age[p] : age_us[p];
        assign selected_interval[p] = source_usb[p] ? usb_interval[p] : last_interval_us[p];
        assign selected_max_interval[p] = source_usb[p] ? usb_max_interval[p] : max_interval_us[p];
        assign selected_count[p] = source_usb[p] ? usb_change_count[p] : report_count[p];
        llapi_usb_input usb_input (
            .clk(clk_sys),.reset(core_reset || source_changed[p]),
            .enable(source_usb[p] && observation_enabled[p]),.clear_stats(clear_stats),
            .joystick(usb_joystick[p]),.left_analog(usb_left[p]),.right_analog(usb_right[p]),
            .left_trigger(usb_lt[p]),.right_trigger(usb_rt[p]),
            .paddle(usb_paddle[p]),.spinner(usb_spinner[p]),
            .state_valid(usb_valid[p]),.state_seen(usb_state_seen[p]),.state_update(usb_update[p]),
            .buttons(usb_buttons[p]),.analog(usb_analog[p]),
            .spinner_state(),.spinner_update(),.change_event(),
            .change_seen(usb_change_seen[p]),.change_count(usb_change_count[p]),
            .age_us(usb_age[p]),.interval_valid(usb_interval_valid[p]),
            .last_interval_us(usb_interval[p]),.max_interval_us(usb_max_interval[p]),
            .identity_known(),.presence_known()
        );
        llapi_usb_rumble_test usb_rumble (
            .clk(clk_sys),.reset(core_reset),.enabled(slot_enabled && source_usb[p]),
            .clear_stats(clear_stats || source_changed[p]),
            .test_request(status[30+p]),.stop_request(status[32]),
            .large_level(usb_large_level),.small_level(usb_small_level),
            .rumble(usb_rumble_request[p]),.busy(usb_rumble_busy[p]),
            .result(usb_rumble_result[p]),.request_count(usb_rumble_count[p])
        );
        llapi_test_port transport (
            .clk(clk_sys),.reset(core_reset),.requested_enable(requested_enable),
            .requested_legacy(status[6+p]),.requested_v13(status[80+p] && !source_usb[p]),
            .requested_immediate(!status[8+p]),
            .requested_extended_ack((p==0 && status[98]) || !status[10+p]),.poll_sync(poll_sync),
            .io_latch_in(USER_IN[LATCH_PIN]),.io_data_in(USER_IN[DATA_PIN]),
            .rumble_busy(llapi_rumble_busy[p]),.legacy_rumble_enable(legacy_rumble_enable[p]),
            .cmd_valid(cmd_valid[p]),.cmd_opcode(cmd_opcode[p]),.cmd_payload(cmd_payload[p]),
            .io_latch_out(latch_out[p]),.io_data_out(data_out[p]),
            .transport_enabled(port_enabled[p]),.active_legacy(legacy_mode[p]),.active_v13(v13_mode[p]),
            .active_immediate(immediate_mode[p]),.active_extended_ack(extended_ack_mode[p]),
            .switch_pending(switch_pending[p]),.profile_changed(profile_changed[p]),
            .controller_type(controller_type[p]),.modes(modes[p]),
            .buttons(raw_buttons[p]),.analog(raw_analog[p]),.modes_valid(modes_valid[p]),
            .snapshot_valid(snapshot_valid[p]),.snapshot_update(snapshot_update[p]),
            .link_fault(link_fault[p]),.fault_reason(fault_reason[p]),
            .type_changed(type_changed[p]),.last_fault_reason(transport_last_fault[p]),
            .legacy_jolt_sent(legacy_jolt_sent[p]),.cmd_ready(cmd_ready[p]),
            .cmd_done(cmd_done[p]),.cmd_error(cmd_error[p]),
            .cmd_reply(cmd_reply[p]),.cmd_reply_length(cmd_reply_length[p])
        );
        llapi_port_diagnostics diagnostics (
            .clk(clk_sys),.reset(input_reset),.clear_stats(clear_stats),
            .transport_enable(physical_enabled[p]),.snapshot_valid(physical_valid[p]),
            .snapshot_update(physical_update[p]),.link_fault(physical_fault[p]),
            .fault_reason(physical_fault_code[p]),.type_changed(physical_changed[p]),
            .controller_type(physical_type[p]),.buttons(physical_buttons[p]),.analog(physical_analog[p]),
            .modes(modes[p]),.modes_valid(modes_valid[p] && !source_snac[p]),
            .enabled(diag_enabled[p]),.valid(diag_valid[p]),.report_seen(report_seen[p]),
            .interval_valid(interval_valid[p]),.age_us(age_us[p]),
            .last_interval_us(last_interval_us[p]),.max_interval_us(max_interval_us[p]),
            .report_count(report_count[p]),.fault_count(fault_count[p]),
            .timeout_count(timeout_count[p]),.rejected_count(rejected_count[p]),
            .receive_timeout_count(receive_timeout_count[p]),.type_change_count(type_change_count[p]),
            .last_fault_reason(last_fault_reason[p]),.fault_seen(fault_seen[p]),
            .captured_type(captured_type[p]),.captured_buttons(captured_buttons[p]),
            .captured_analog(captured_analog[p]),.captured_modes(captured_modes[p]),
            .captured_modes_valid(captured_modes_valid[p])
        );
        llapi_autofire_test autofire (
            .clk(clk_sys),.reset(input_reset),.clear_stats(clear_stats),
            .transport_enable(observation_enabled[p]),.snapshot_valid(selected_valid[p]),
            .snapshot_update(selected_update[p]),.type_changed(selected_type_changed[p]),
            .buttons(selected_buttons[p]),.button_index(auto_button[p]),
            .hold_mode(auto_hold[p]),.rate_select(auto_rate[p]),
            .raw_known(auto_raw_known[p]),.raw_pressed(auto_raw[p]),.armed(auto_armed[p]),
            .running(auto_running[p]),.generated_pressed(auto_output[p]),.rate_hz(auto_hz[p]),
            .press_count(auto_press_count[p]),.release_count(auto_release_count[p]),
            .generated_count(auto_output_count[p]),.press_interval_valid(auto_interval_valid[p]),
            .last_press_interval_us(auto_interval_us[p])
        );
        // Only offer the measured pair when its labels identify actual
        // stick axes. USB is Main's logical pair, not a HID capability claim.
        wire [287:0] stick_labels=axis_labels[p];
        wire [71:0] stick_raw=selected_analog[p];
        wire [31:0] lx=stick_labels[31:0],ly=stick_labels[63:32];
        wire [31:0] rx=stick_labels[127:96],ry=stick_labels[159:128];
        wire left_pair=(lx=="LX  " && ly=="LY  ") ||
            (lx=="ST-X" && ly=="ST-Y") || (lx=="ST-Y" && ly=="ST-X") ||
            (lx=="DS-X" && ly=="DS-Y") || (lx=="BL-X" && ly=="BL-Y") ||
            (lx=="J1-X" && ly=="J1-Y");
        wire right_pair=(rx=="RX  " && ry=="RY  ") ||
            (rx=="CX  " && ry=="CY  ") || (rx=="J2-X" && ry=="J2-Y");
        wire right_stick=status[111+p];
        wire reverse_left=lx=="ST-Y" && ly=="ST-X";
        wire stick_known=source_usb[p] || (right_stick?right_pair:left_pair);
        wire stick_pause=OSD_STATUS && (source_usb[p] || status[55]);
        // In USB or explicitly suspended native mode the requested test arms
        // while in F12 and begins only once an input sample is available.
        llapi_lab_stick stick_test (
            .clk(clk_sys),.reset(input_reset),.enable(slot_enabled && (stick_known || stick_pause)),
            .valid(selected_valid[p] && stick_known),.pause(stick_pause),
            .type_changed(selected_type_changed[p]),.start(status[113+p]),
            .config_tag({mapped_profile[p],firmware_map[p],right_stick}),
            .raw_x(right_stick?stick_raw[31:24]:reverse_left?stick_raw[15:8]:stick_raw[7:0]),
            .raw_y(right_stick?stick_raw[39:32]:reverse_left?stick_raw[7:0]:stick_raw[15:8]),
            .state(stick_state[p]),.center_dx(stick_dx[p]),.center_dy(stick_dy[p]),
            .sectors(stick_sectors[p]),.min_radius_sq(stick_min_sq[p]),.max_radius_sq(stick_max_sq[p])
        );
        llapi_lab_performance performance (
            .clk(clk_sys),.reset(input_reset),.clear_stats(clear_stats),
            .enable(observation_enabled[p]),.valid(selected_valid[p]),
            .update(selected_update[p]),.type_changed(selected_type_changed[p]),
            .timestamp_us(performance_time[p]),.ready(performance_ready[p]),.minimum_us(performance_min[p]),
            .average_us(performance_mean[p]),.maximum_us(performance_max[p]),
            .jitter_us(performance_jitter[p])
        );
        llapi_lab_repeat raw_repeat (
            .clk(clk_sys),.reset(input_reset),.clear_stats(clear_stats),
            .enable(observation_enabled[p]),.valid(selected_valid[p]),
            .update(selected_update[p]),.type_changed(selected_type_changed[p]),
            .timestamp_us(performance_time[p]),.buttons(selected_buttons[p]),.button_index(auto_button[p]),
            .ready(repeat_ready[p]),.regular(repeat_regular[p]),.period_us(repeat_period[p]),.rate_hz(repeat_rate[p])
        );
        llapi_axis_test axes (
            .clk(clk_sys),.reset(input_reset),.clear_stats(clear_stats),
            // Capture Center is an OSD action. USB uses the held pre-OSD state,
            // while state_update remains suspended and autofire stays disarmed.
            .snapshot_valid(source_usb[p] ? (slot_enabled && usb_state_seen[p]) : diag_valid[p]),
            .snapshot_update(selected_update[p]),
            .type_changed(selected_type_changed[p]),.raw_analog(selected_analog[p]),
            .capture_center(status[58+p] && !port_unavailable[p]),.calibrated_mode(status[56+p]),
            .deadzone_select(deadzone_select[p]),.invert_x(status[66+p*2]),
            .invert_y(status[67+p*2]),.swap_sticks(status[70+p]),
            .adjusted_analog(adjusted_analog[p]),.minimum_analog(minimum_analog[p]),
            .maximum_analog(maximum_analog[p]),.center_analog(center_analog[p]),
            .center_valid(center_valid[p]),.range_valid(range_valid[p]),.deadzone(deadzone[p])
        );
        llapi_controller_profile controller_guide (
            .controller_type(source_usb[p] ? 8'd0 :
                (selected_valid[p] ? selected_type[p] : 8'hff)),
            .manual_profile(source_usb[p] ? 6'd0 : manual_profile[p]),
            .legacy_ids(status[51+p]),.detected_name(llapi_detected_name[p]),
            .profile_name(llapi_guide_name[p]),.display_type(display_type[p]),
            .manual_selected(llapi_manual_selected[p]),.known_id(known_id[p]),
            .layout_kind(llapi_layout_kind[p]),.effective_profile(effective_profile[p])
        );
        llapi_snac_map snac_map (
            .protocol(status[94:91]),.adapter(status[96:95]),.bank(status[97]),
            .valid(selected_valid[p] && source_snac[p]),.native_id(selected_type[p]),
            .controller_name(snac_name[p]),.cable_name(snac_cable_name[p]),
            .guide_name(snac_guide_name[p]),.effective_profile(snac_profile[p]),
            .art_id(snac_art_id[p]),.button_labels(snac_button_labels[p]),
            .axis_labels(snac_axis_labels[p]),.mapping_known(snac_mapping_known[p])
        );
        assign detected_name[p] = source_usb[p] ? "USB / GENERIC INPUT     " :
            source_snac[p] ? snac_name[p] : llapi_detected_name[p];
        assign guide_name[p] = source_usb[p] ? usb_guide(usb_visual[p]) :
            source_snac[p] ? snac_guide_name[p] : llapi_guide_name[p];
        assign manual_selected[p] = source_snac[p] || llapi_manual_selected[p];
        assign layout_kind[p] = source_usb[p] || source_snac[p] ? 4'd2 : llapi_layout_kind[p];
        assign mapped_profile[p] = source_usb[p] ? 6'd1 : source_snac[p] ? snac_profile[p] : effective_profile[p];
        assign button_labels[p] = source_snac[p] ? snac_button_labels[p] : llapi_button_labels[p];
        assign axis_labels[p] = source_snac[p] ? snac_axis_labels[p] : llapi_axis_labels[p];
        assign cable_name[p] = source_snac[p] ? snac_cable_name[p] : llapi_cable_name[p];
        assign mapping_known[p] = source_snac[p] ? snac_mapping_known[p] : llapi_mapping_known[p];
        llapi_lab_smart_map smart_map (
            .clk(clk_sys),.reset(input_reset),.enable(guide_observe_enable[p] && known_id[p] &&
                !llapi_manual_selected[p] && firmware_map[p]==0 && !source_usb[p]),
            .valid(selected_valid[p]),.update(selected_update[p]),.type_changed(selected_type_changed[p]),
            .start(status[102+p]),.profile(effective_profile[p]),.buttons(selected_buttons[p]),
            .state(smart_map_state[p])
        );
        llapi_controller_map controller_map (
            .effective_profile(mapped_profile[p]),.firmware_map(firmware_map[p]),
            .input_source(source_usb[p] ? 2'd1 : 2'd0),
            .button_index(5'd0),.axis_index(4'd0),
            .button_label(),.axis_label(),.button_labels(llapi_button_labels[p]),
            .axis_labels(llapi_axis_labels[p]),.cable_name(llapi_cable_name[p]),
            .mapping_known(llapi_mapping_known[p]),.button_known(),.axis_known(),.source_kind()
        );
        assign transport_name[p] = source_usb[p] ? "USB / HPS INPUT " :
            source_snac[p] ? "SNAC / NATIVE   " : legacy_mode[p] ? "LEGACY + JOSH   " :
            v13_mode[p] ?
                (immediate_mode[p] ? (extended_ack_mode[p] ? "ENH1.3X IMM/EXT " : "ENH1.3X IMM/STD ") :
                                    (extended_ack_mode[p] ? "ENH1.3X FRM/EXT " : "ENH1.3X FRM/STD ")) :
            immediate_mode[p] ? (extended_ack_mode[p] ? "ENH1.2 IMM/EXT  " : "ENH1.2 IMM/STD  ") :
                                (extended_ack_mode[p] ? "ENH1.2 FRM/EXT  " : "ENH1.2 FRM/STD  ");
        // Detect from accepted wire identities, never a manually selected guide.
        // A brief request uses the existing bounded rumble controller, so the
        // same stop/drain rules cover Legacy, 1.2 and 1.3. USB stays explicit.
        llapi_auto_rumble auto_rumble (
            .clk(clk_sys),.reset(core_reset),.enable(!status[89] && !source_snac[p]),
            .source_usb(source_usb[p]),.observe_enable(guide_observe_enable[p]),
            .snapshot_valid(snapshot_valid[p]),.snapshot_update(snapshot_update[p]),
            .controller_type(controller_type[p]),.legacy_ids(status[51+p]),
            .manual_test(status[30+p]),.stop(status[32]),.busy(llapi_rumble_busy[p]),
            .intentional_pause(!requested_enable || switch_pending[p]),
            .test_request(auto_rumble_request[p]),
            .notice_kind(auto_rumble_notice_kind[p]),.notice_active(auto_rumble_notice_active[p]),
            .request_count()
        );
        reg previous_manual_test=0, automatic_parameters=0;
        always @(posedge clk_sys) begin
            previous_manual_test<=status[30+p];
            if(core_reset || source_changed[p] || profile_changed[p]) automatic_parameters<=0;
            else if(status[30+p] && !previous_manual_test) automatic_parameters<=0;
            else if(auto_rumble_request[p]) automatic_parameters<=1;
        end
        assign rumble_duration[p]=automatic_parameters && !source_usb[p]?8'h08:selected_duration;
        assign rumble_level[p]=automatic_parameters && !source_usb[p]?8'h20:selected_level;
        llapi_rumble_test enhanced_rumble (
            .clk(clk_sys),.reset(core_reset || profile_changed[p]),
            .allow_start(!switch_pending[p] && requested_enable && !legacy_mode[p]),
            .transport_enabled(port_enabled[p] && !legacy_mode[p]),
            .snapshot_valid(snapshot_valid[p]),.type_changed(type_changed[p]),
            .test_request((status[30+p] || auto_rumble_request[p]) && !legacy_mode[p]),
            .stop_request(status[32] || switch_pending[p]),
            .duration_raw(auto_rumble_request[p] && !status[30+p]?8'h08:selected_duration),
            .level_raw(auto_rumble_request[p] && !status[30+p]?8'h20:selected_level),
            .cmd_ready(cmd_ready[p]),.cmd_done(cmd_done[p]),.cmd_error(cmd_error[p]),
            .cmd_valid(cmd_valid[p]),.cmd_opcode(cmd_opcode[p]),.cmd_payload(cmd_payload[p]),
            .busy(enhanced_busy[p]),.test_active(enhanced_active[p]),
            .stop_pending(enhanced_stop_pending[p]),.last_error(enhanced_error[p]),
            .result(enhanced_result[p])
        );
        llapi_legacy_rumble_test legacy_rumble (
            .clk(clk_sys),.reset(core_reset || profile_changed[p]),
            .enabled(port_enabled[p] && legacy_mode[p]),.snapshot_valid(snapshot_valid[p]),
            .type_changed(type_changed[p]),
            .test_request((status[30+p] || auto_rumble_request[p]) && legacy_mode[p] && !switch_pending[p]),
            .stop_request(status[32] || switch_pending[p]),
            .rumble_gate(legacy_rumble_enable[p]),.busy(legacy_busy[p]),.result(legacy_result[p])
        );
        assign llapi_rumble_busy[p]=legacy_mode[p]?legacy_busy[p]:enhanced_busy[p];
        assign rumble_busy[p]=source_usb[p]?usb_rumble_busy[p]:source_snac[p]?1'b0:llapi_rumble_busy[p];
        assign rumble_active[p]=source_usb[p]?usb_rumble_busy[p]:source_snac[p]?1'b0:(legacy_mode[p]?legacy_rumble_enable[p]:enhanced_active[p]);
        assign rumble_stop_pending[p]=source_usb[p]||source_snac[p]||legacy_mode[p]?1'b0:enhanced_stop_pending[p];
        assign rumble_result[p]=source_usb[p]?usb_rumble_result[p]:source_snac[p]?4'd3:(legacy_mode[p]?legacy_result[p]:enhanced_result[p]);
        assign rumble_error[p]=source_usb[p]||source_snac[p]||legacy_mode[p]?8'd0:enhanced_error[p];
        assign displayed_rumble_count[p]=source_usb[p]?usb_rumble_count[p]:source_snac[p]?32'd0:rumble_count[p];
        always @(posedge clk_sys) begin
            if(core_reset || profile_changed[p] || clear_stats) rumble_count[p]<=0;
            else if(legacy_jolt_sent[p] || (!legacy_mode[p] && cmd_valid[p] && cmd_ready[p]))
                if(rumble_count[p]!=32'hFFFFFFFF) rumble_count[p]<=rumble_count[p]+1'b1;
        end
    end endgenerate

    // The existing Linux programmer remains responsible for USB flashing.
    // Firmware mode first stops both test sources and waits for LLAPI's
    // ordinary rumble drain and pin release before any action can be sent.
    assign firmware_ports_quiet = snac_bus_quiet && !(|port_enabled) && !(|llapi_rumble_busy) &&
        !(|usb_rumble_busy) && usb_rumble_request == 32'd0;
    llapi_firmware_update firmware_update (
        .clk(clk_sys),.reset(!pll_locked_sync[1] || !(&startup)),
        .request_mode(status[82]),.actions(status[88:85]),.target(status[84:83]),
        .package_allowed(!status[90] && !status[98]),
        .ports_quiet(firmware_ports_quiet),.uart_rx(UART_RXD),.uart_tx(UART_TXD),
        .hold_tests(firmware_hold_tests),.linked(firmware_linked),.pending(firmware_pending),
        .state(firmware_state),.active_port(firmware_active_port),
        .progress(firmware_progress),.flags(firmware_flags),.error(firmware_error),
        .menu_disable(firmware_menu_disable)
    );

    // Official USER_OUT is open-drain: high means release. P1 uses 0/1,
    // P2 uses 4/5. USER2 remains LLAPI-active during an ordinary OSD session.
    // Deliberate suspension or disabling both ports releases the mode line.
    wire [6:0] llapi_user_out={1'b1,data_out[1],latch_out[1],1'b1,
                     !(|port_enabled),data_out[0],latch_out[0]};
    llapi_snac_bus snac_bus (
        .clk(clk_sys),.reset(core_reset),.requested_snac(status[90]),
        .requested_protocol(status[94:91]),.requested_adapter(status[96:95]),
        .requested_bank(status[97]),
        .hold_tests(firmware_hold_tests || status[1] || (status[55] && OSD_STATUS)),
        .port_enable(~source_usb & ~{status[4],status[3]}),
        .llapi_quiet(!( |port_enabled) && !( |llapi_rumble_busy)),
        .llapi_out(llapi_user_out),.user_in(USER_IN),.user_out(USER_OUT),
        .llapi_allow(snac_llapi_allow),.active_snac(snac_active),
        .active_protocol(snac_protocol),.active_adapter(snac_adapter),.active_bank(snac_bank),
        .switch_pending(snac_switch_pending),.session_changed(snac_session_changed),
        .bus_quiet(snac_bus_quiet),.configuration_ok(snac_configuration_ok),
        .enabled_ports(snac_enabled_ports),.supported_ports(snac_supported_ports),
        .update(snac_update),.valid(snac_valid),.fault(snac_fault),
        .presence_known(snac_presence_known),.fault_code(snac_fault_code),
        .buttons(snac_buttons),.analog(snac_analog),.device_id(snac_device_id),
        .native_report(snac_native_report)
    );
    assign LED_USER=|selected_valid;

    llapi_test_video video (
        .display_mode(status[101:100]),.performance_ready(performance_ready),
        .repeat_ready(repeat_ready),.repeat_regular(repeat_regular),.repeat_period(repeat_period),.repeat_rate(repeat_rate),
        .smart_map_state(smart_map_state),.usb_visual(usb_visual),
        .performance_analog(status[110]),.stick_right({status[112],status[111]}),
        .stick_state(stick_state),.stick_dx(stick_dx),.stick_dy(stick_dy),
        .stick_sectors(stick_sectors),.stick_min_sq(stick_min_sq),.stick_max_sq(stick_max_sq),
        .performance_min(performance_min),.performance_mean(performance_mean),
        .performance_max(performance_max),.performance_jitter(performance_jitter),
        .clk(clk_sys),.reset(core_reset),.enabled(input_enabled),.valid(selected_valid),
        .port_unavailable(port_unavailable),.llapi_gpa(status[98]),.user_mode_snac(status[90]),
        .report_seen(selected_seen),.interval_valid(selected_interval_valid),.fault_seen(selected_fault_seen),
        .modes_valid(selected_modes_valid),.controller_type(selected_type),
        .source_usb(source_usb),.source_snac(source_snac),
        .snac_art_id(snac_art_id),.snac_presence_known(snac_presence_known),
        .snac_supported_ports(snac_supported_ports),.snac_configuration_ok(snac_configuration_ok),
        .snac_native_report(captured_snac_native),
        .usb_osd_paused(usb_osd_paused),.usb_motors(status[79:78]),
        .firmware_map(firmware_map),
        .id_legacy({status[52],status[51]}),.cable_name(cable_name),
        .button_labels(button_labels),.axis_labels(axis_labels),.mapping_known(mapping_known),
        .controller_name(detected_name),.profile_name(transport_name),
        .guide_name(guide_name),.manual_selected(manual_selected),.layout_kind(layout_kind),
        .effective_profile(mapped_profile),
        .legacy_mode(legacy_mode),.immediate_mode(immediate_mode),.extended_ack_mode(extended_ack_mode),
        .switch_pending((switch_pending & ~source_snac) | {2{snac_switch_pending}}),.sync_mode(status[54:53]),.osd_suspends(status[55]),
        .buttons(selected_buttons),.analog(selected_analog),.modes(selected_modes),
        .adjusted_analog(adjusted_analog),.minimum_analog(minimum_analog),.maximum_analog(maximum_analog),
        .calibrated_mode({status[57],status[56]}),.center_valid(center_valid),.range_valid(range_valid),
        .deadzone(deadzone),.invert_x({status[68],status[66]}),.invert_y({status[69],status[67]}),
        .swap_sticks({status[71],status[70]}),
        .age_us(selected_age),.last_interval_us(selected_interval),.max_interval_us(selected_max_interval),
        .report_count(selected_count),.fault_count(fault_count),.timeout_count(timeout_count),
        .rejected_count(rejected_count),.receive_timeout_count(receive_timeout_count),
        .type_change_count(type_change_count),.last_fault_reason(last_fault_reason),
        .autofire_enabled(auto_hold),.autofire_raw(auto_raw),.autofire_armed(auto_armed),
        .autofire_running(auto_running),.autofire_output(auto_output),
        .autofire_button(auto_button),.autofire_hz(auto_hz),.autofire_count(auto_output_count),
        .input_press_count(auto_press_count),.input_interval_valid(auto_interval_valid),
        .input_interval_us(auto_interval_us),.rumble_busy(rumble_busy),.rumble_active(rumble_active),
        .rumble_stop_pending(rumble_stop_pending),.rumble_result(rumble_result),.rumble_error(rumble_error),
        .rumble_duration(rumble_duration),.rumble_level(rumble_level),.rumble_count(displayed_rumble_count),
        .auto_rumble_notice_active(auto_rumble_notice_active),.auto_rumble_notice_kind(auto_rumble_notice_kind),
        .firmware_hold(firmware_hold_tests),.firmware_linked(firmware_linked),
        .firmware_pending(firmware_pending),.firmware_state(firmware_state),
        .firmware_active_port(firmware_active_port),.firmware_progress(firmware_progress),
        .firmware_flags(firmware_flags),.firmware_error(firmware_error),
        .ce_pixel(CE_PIXEL),.hsync(VGA_HS),.vsync(VGA_VS),.de(VGA_DE),
        .vblank(video_vblank),.frame_start(video_frame_start),.red(VGA_R),.green(VGA_G),.blue(VGA_B)
    );
endmodule
