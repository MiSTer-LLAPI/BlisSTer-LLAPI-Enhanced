// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
// Original standalone hosts for the standard seven-wire MiSTer SNAC pinout.
// Pinout: MiSTer-devel/{NES,SNES,MegaDrive,SMS,TurboGrafx16,Atari7800,Saturn}_MiSTer.
// Protocol references: MegaDrive rtl/pad_io.sv; Saturn rtl/hps2pad.sv;
// pce-devel/PCE_Controller_Info; nesdev controller serial specifications.
// No console CPU, HPS transaction or controller firmware is required here.
// A sample from a passive pad is NOT proof that a controller is connected.
// Only the Saturn three-wire ACK protocol sets presence_known.
module llapi_snac_classic #(
    parameter integer CLK_HZ = 50000000,
    parameter integer POLL_US = 2000
) (
    input wire clk, reset, enable, quiesce,
    input wire [1:0] port_enable,
    input wire [3:0] protocol,
    input wire [6:0] user_in,
    output wire [6:0] user_out,
    output wire busy, quiet,
    output wire [1:0] update, valid, fault, presence_known, supported_ports,
    output wire [1:0][1:0] fault_code,
    output wire [1:0][31:0] buttons,
    output wire [1:0][71:0] analog,
    output wire [1:0][7:0] device_id,
    output wire [1:0][63:0] native_report
);
    localparam [3:0] NES=0, SNES=1, MD3=2, MD6=3, SMS=4, PCE2=5,
                     PCE6=6, SATURN=7, SATURN3D=8, ATARI2600=9, ATARI7800=10;
    localparam [3:0] IDLE=0, SCAN=1, SAT_SETTLE=2, SAT_ACK=3, COMMIT=4, FAILED=5;
    localparam [71:0] NEUTRAL = 72'hFF_80_80_00_00_80_80_80_80;
    localparam integer US_CYCLES = CLK_HZ < 1000000 ? 1 : (CLK_HZ+999999)/1000000;
    localparam integer US_BITS = US_CYCLES < 2 ? 1 : $clog2(US_CYCLES);
    localparam integer POLL_DELAY = POLL_US < 1 ? 1 : POLL_US;
    // Mega Drive six-button state returns to its first bank after an idle gap.
    localparam integer MD_POLL_DELAY = POLL_DELAY < 2000 ? 2000 : POLL_DELAY;

    reg [US_BITS-1:0] us_div = 0;
    wire us_tick = us_div == US_CYCLES-1;
    // Synchronize all external lines together; read only after settling/ACK.
    (* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
    reg [6:0] pin_meta = 7'h7f, pins = 7'h7f;
    always @(posedge clk) begin
        if (reset || !enable) begin us_div<=0; pin_meta<=7'h7f; pins<=7'h7f; end
        else begin
            us_div <= us_tick ? 0 : us_div+1'b1;
            pin_meta <= user_in;
            pins <= pin_meta;
        end
    end

    reg [3:0] state = IDLE, selected_protocol = NES;
    reg [1:0] selected_ports = 0;
    reg was_enabled = 0;
    reg [5:0] step = 0;
    reg [7:0] delay_us = 0;
    reg [31:0] poll_wait = 0;
    reg [1:0][63:0] sample = 0;
    reg sat_tr = 1;
    reg [3:0] sat_nibble = 0, sat_last = 13;
    reg [1:0] failure_reason = 0;
    reg [1:0] report_update=0, report_valid=0, report_fault=0, report_presence=0;
    reg [1:0][1:0] report_code=0;
    reg [1:0][31:0] report_buttons=0;
    reg [1:0][71:0] report_analog={NEUTRAL,NEUTRAL};
    reg [1:0][7:0] report_id=0;
    reg [1:0][63:0] report_native=0;
    wire live = enable && !reset;
    assign supported_ports = protocol <= SNES ? 2'b11 : protocol <= ATARI7800 ? 2'b01 : 2'b00;
    wire [1:0] usable_ports = port_enable & supported_ports;
    wire [1:0] output_ports = usable_ports & {2{live}};
    // Include the registered connector state when acknowledging a drain.
    // State may reach IDLE one clock before a previously driven pin releases.
    assign busy = live && (state != IDLE || drive != 7'h7f);
    assign quiet = !busy;
    assign update = report_update & output_ports;
    assign valid = report_valid & output_ports;
    assign fault = report_fault & {2{live}};
    assign presence_known = report_presence & output_ports;
    assign fault_code = live ? report_code : 4'd0;
    assign buttons[0] = output_ports[0] ? report_buttons[0] : 32'd0;
    assign buttons[1] = output_ports[1] ? report_buttons[1] : 32'd0;
    assign analog[0] = output_ports[0] ? report_analog[0] : NEUTRAL;
    assign analog[1] = output_ports[1] ? report_analog[1] : NEUTRAL;
    assign device_id[0] = output_ports[0] ? report_id[0] : 8'd0;
    assign device_id[1] = output_ports[1] ? report_id[1] : 8'd0;
    assign native_report[0] = output_ports[0] ? report_native[0] : 64'd0;
    assign native_report[1] = output_ports[1] ? report_native[1] : 64'd0;

    // D0..D3, TL, TR, TH in the console's order, NOT USER_IO bit order.
    wire [6:0] sega_pins = {pins[4],pins[6],pins[2],pins[3],pins[5],pins[0],pins[1]};
    wire [3:0] nibble_in = sega_pins[3:0];
    wire [63:0] sample0 = sample[0], sample1 = sample[1];
    wire [5:0] sat_address = {sat_nibble[3:1],3'b000} + (sat_nibble[0] ? 6'd0 : 6'd4);
    reg [6:0] drive = 7'h7f;
    reg [6:0] next_drive;
    always_comb begin
        next_drive = 7'h7f;
        if (state == SCAN) begin
            case (selected_protocol)
                NES,SNES: begin
                    next_drive[0] = step == 0;
                    if (selected_ports[0]) next_drive[1] = step == 0 || step[0];
                    if (selected_ports[1]) next_drive[3] = step == 0 || step[0];
                end
                MD3,MD6: next_drive[4] = !step[0];
                PCE2,PCE6: begin
                    next_drive[4] = step == 1 || step == 5;
                    next_drive[2] = step != 3 && step != 7;
                end
                SATURN: begin
                    // TH/TR: 11 ID+L, 10 Start/A/C/B, 01 R/L/D/U, 00 R/X/Y/Z.
                    next_drive[4] = step < 2;
                    next_drive[6] = !step[0];
                end
                SATURN3D: begin next_drive[4] = step == 0; next_drive[6] = 1; end
                default: ;
            endcase
        end else if (state == SAT_SETTLE || state == SAT_ACK) begin
            next_drive[4] = 0;
            next_drive[6] = sat_tr;
        end
    end
    // No decoded binary step/state bit drives a physical clock or latch.
    // Register the whole connector so 3->4, for example, cannot glitch through
    // a transient zero step and accidentally reload a serial controller.
    always @(posedge clk) begin
        if (reset || !enable) drive <= 7'h7f;
        else drive <= next_drive;
    end
    // Only zero is driven; one releases the pin. Disable/reset is immediate.
    assign user_out = live ? drive : 7'h7f;

    function automatic [5:0] last_step(input [3:0] kind);
        case(kind)
            NES:last_step=17; SNES:last_step=33; MD3:last_step=2; MD6:last_step=8;
            PCE2:last_step=3; PCE6:last_step=7; SATURN:last_step=3;
            default:last_step=0;
        endcase
    endfunction
    function automatic [31:0] serial_buttons(input [3:0] kind,input [15:0] raw);
        reg [15:0] down;
        begin
            down=~raw; serial_buttons=0;
            serial_buttons[3:0]={down[4],down[5],down[6],down[7]};
            serial_buttons[10]=down[2]; serial_buttons[11]=down[3];
            if(kind==NES) begin serial_buttons[5]=down[0];serial_buttons[4]=down[1]; end
            else begin
                serial_buttons[4]=down[0]; serial_buttons[6]=down[1];
                serial_buttons[5]=down[8]; serial_buttons[7]=down[9];
                serial_buttons[8]=down[10];serial_buttons[9]=down[11];
            end
        end
    endfunction
    function automatic [31:0] saturn_buttons(input [15:0] raw);
        reg [15:0] down;
        begin
            down=~raw; saturn_buttons=0;
            saturn_buttons[3:0]={down[12],down[13],down[14],down[15]};
            saturn_buttons[4]=down[10];saturn_buttons[5]=down[8];
            saturn_buttons[16]=down[9];saturn_buttons[11]=down[11];
            saturn_buttons[6]=down[6];saturn_buttons[7]=down[5];
            saturn_buttons[17]=down[4];saturn_buttons[8]=down[3];saturn_buttons[9]=down[7];
        end
    endfunction

    reg [31:0] decoded0, decoded1;
    reg [71:0] decoded_analog;
    reg [7:0] decoded_id;
    reg transaction_good;
    reg [3:0] pce_dirs, pce_buttons, pce_extra;
    always_comb begin
        decoded0=0;decoded1=0;decoded_analog=NEUTRAL;decoded_id=0;transaction_good=1;
        pce_dirs=sample0[3:0];pce_buttons=sample0[7:4];pce_extra=sample0[15:12];
        case(selected_protocol)
            NES,SNES: begin
                decoded0=serial_buttons(selected_protocol,sample0[15:0]);
                decoded1=serial_buttons(selected_protocol,sample1[15:0]);
            end
            MD3,MD6: begin
                decoded0[3:0]=~{sample0[0],sample0[1],sample0[2],sample0[3]};
                decoded0[4]=~sample0[10];decoded0[5]=~sample0[4];
                decoded0[16]=~sample0[5];decoded0[11]=~sample0[11];
                transaction_good=sample0[9:8]==2'b00;
                if(selected_protocol==MD6) begin
                    // Third low identifies 6B, third high is Z/Y/X/Mode,
                    // fourth low must return the terminating 1111 nibble.
                    transaction_good=transaction_good && sample0[33:30]==0 && sample0[45:42]==15;
                    decoded0[17]=~sample0[36];decoded0[7]=~sample0[37];
                    decoded0[6]=~sample0[38];decoded0[18]=~sample0[39];
                end
            end
            SMS,ATARI2600,ATARI7800: begin
                decoded0[3:0]=~{sample0[0],sample0[1],sample0[2],sample0[3]};
                if(selected_protocol==ATARI7800) begin
                    // ProLine: active-HIGH A/B on console pins 9/5. Requires
                    // an Atari-compatible adapter/pull-up circuit, not SMS wiring.
                    decoded0[4]=sample0[5];decoded0[5]=sample0[6];
                end else begin
                    decoded0[4]=~sample0[4];
                    if(selected_protocol==SMS) decoded0[5]=~sample0[5];
                end
            end
            PCE2,PCE6: begin
                if(selected_protocol==PCE6) begin
                    // Either scan may be the extension bank; never assume phase.
                    transaction_good=(sample0[3:0]==0) != (sample0[11:8]==0);
                    if(sample0[3:0]==0) begin
                        pce_dirs=sample0[11:8];pce_buttons=sample0[15:12];pce_extra=sample0[7:4];
                    end
                    decoded0[4]=~pce_buttons[0];decoded0[5]=~pce_buttons[1];
                    decoded0[16]=~pce_extra[0];decoded0[6]=~pce_extra[1];
                    decoded0[7]=~pce_extra[2];decoded0[17]=~pce_extra[3];
                end else begin decoded0[5]=~pce_buttons[0];decoded0[4]=~pce_buttons[1]; end
                decoded0[3:0]=~{pce_dirs[0],pce_dirs[2],pce_dirs[3],pce_dirs[1]};
                decoded0[10]=~pce_buttons[2];decoded0[11]=~pce_buttons[3];
            end
            SATURN: begin
                transaction_good=sample0[2:0]==3'b100;
                decoded0=saturn_buttons({sample0[11:8],sample0[7:4],sample0[15:12],sample0[3],3'b111});
                decoded_id=8'h02;
            end
            SATURN3D: begin
                decoded_id=sample0[7:0];
                transaction_good=(decoded_id==8'h02 || decoded_id==8'h16) && sample0[18:16]==3'b111;
                decoded0=saturn_buttons({sample0[15:8],sample0[23:16]});
                if(decoded_id==8'h16) begin
                    decoded_analog[7:0]=sample0[31:24];decoded_analog[15:8]=sample0[39:32];
                    decoded_analog[39:32]=sample0[55:48];decoded_analog[47:40]=sample0[47:40];
                end
            end
            default: transaction_good=0;
        endcase
    end

    always @(posedge clk) begin
        report_update<=0;report_fault<=0;
        if(reset || !enable) begin
            state<=IDLE;was_enabled<=0;selected_protocol<=protocol;selected_ports<=usable_ports;
            step<=0;delay_us<=0;poll_wait<=0;sample<=0;
            sat_tr<=1;sat_nibble<=0;sat_last<=13;failure_reason<=0;
            report_valid<=0;report_presence<=0;report_code<=0;report_buttons<=0;
            report_analog<={NEUTRAL,NEUTRAL};report_id<=0;report_native<=0;
        end else if(!was_enabled || selected_protocol!=protocol || selected_ports!=usable_ports) begin
            // Reconfiguration cancels an old transaction; it cannot relabel it.
            was_enabled<=1;selected_protocol<=protocol;selected_ports<=usable_ports;
            state<=IDLE;step<=0;sample<=0;delay_us<=0;
            poll_wait<=(protocol==MD3 || protocol==MD6)?MD_POLL_DELAY:POLL_DELAY;
            report_valid<=0;report_presence<=0;report_buttons<=0;report_code<=0;
            report_analog<={NEUTRAL,NEUTRAL};report_id<=0;report_native<=0;
            if(protocol>ATARI7800) begin report_fault<=port_enable;report_code<=4'b1111; end
        end else begin
            case(state)
                IDLE: begin
                    if(us_tick && poll_wait!=0) poll_wait<=poll_wait-1'b1;
                    if(us_tick && !quiesce && poll_wait==0 && |selected_ports) begin
                        state<=SCAN;step<=0;sample<=0;failure_reason<=0;
                        delay_us<=selected_protocol<=SNES?12:10;
                    end
                end
                SCAN: if(us_tick) begin
                    if(delay_us>1) delay_us<=delay_us-1'b1;
                    else begin
                        delay_us<=selected_protocol<=SNES?6:10;
                        step<=step+1'b1;
                        case(selected_protocol)
                            NES,SNES: if(step[0] && step<last_step(selected_protocol)) begin
                                sample[0][(step-1'b1)>>1]<=pins[5];
                                sample[1][(step-1'b1)>>1]<=pins[6];
                            end
                            MD3,MD6: sample[0][step*6 +:6]<=sega_pins[5:0];
                            SMS,ATARI2600,ATARI7800: sample[0][6:0]<=sega_pins;
                            PCE2,PCE6: case(step)
                                2:sample[0][3:0]<=nibble_in;3:sample[0][7:4]<=nibble_in;
                                6:sample[0][11:8]<=nibble_in;7:sample[0][15:12]<=nibble_in;
                                default:;
                            endcase
                            SATURN: sample[0][step*4 +:4]<=nibble_in;
                            default:;
                        endcase
                        if(selected_protocol==SATURN3D) begin
                            if(nibble_in[1:0]!=2'b01 || !pins[2]) begin failure_reason<=2;state<=FAILED; end
                            else if(step==1) begin
                                sat_tr<=0;sat_nibble<=0;sat_last<=13;delay_us<=2;state<=SAT_SETTLE;
                            end
                        end else if(step==last_step(selected_protocol)) state<=COMMIT;
                    end
                end
                SAT_SETTLE: if(us_tick) begin
                    if(delay_us>1) delay_us<=delay_us-1'b1;
                    else begin state<=SAT_ACK;delay_us<=100;end
                end
                SAT_ACK: if(us_tick) begin
                    if(pins[2]==sat_tr) begin
                        sample[0][sat_address +:4]<=nibble_in;
                        if(sat_nibble==1 && !((sample0[7:4]==0 && nibble_in==2) ||
                                               (sample0[7:4]==1 && nibble_in==6))) begin
                            failure_reason<=2;state<=FAILED;
                        end else if(sat_nibble==sat_last) state<=COMMIT;
                        else begin
                            if(sat_nibble==1) sat_last<=nibble_in==2?5:13;
                            sat_nibble<=sat_nibble+1'b1;sat_tr<=~sat_tr;delay_us<=2;state<=SAT_SETTLE;
                        end
                    end else if(delay_us<=1) begin failure_reason<=1;state<=FAILED;end
                    else delay_us<=delay_us-1'b1;
                end
                COMMIT: begin
                    if(transaction_good) begin
                        report_update<=selected_ports;report_valid<=selected_ports;report_code<=0;
                        report_presence<=selected_protocol==SATURN3D?selected_ports:2'b00;
                        report_buttons[0]<=selected_ports[0]?decoded0:32'd0;
                        report_buttons[1]<=selected_ports[1]?decoded1:32'd0;
                        report_analog[0]<=selected_ports[0]?decoded_analog:NEUTRAL;
                        report_analog[1]<=NEUTRAL;
                        report_id[0]<=selected_ports[0]?decoded_id:8'd0;report_id[1]<=0;
                        report_native[0]<=selected_ports[0]?sample0:64'd0;
                        report_native[1]<=selected_ports[1]?sample1:64'd0;
                        state<=IDLE;
                        poll_wait<=(selected_protocol==MD3 || selected_protocol==MD6)?MD_POLL_DELAY:POLL_DELAY;
                    end else begin failure_reason<=2;state<=FAILED;end
                end
                FAILED: begin
                    report_fault<=selected_ports;report_valid<=0;report_presence<=0;
                    report_code[0]<=selected_ports[0]?failure_reason:2'd0;
                    report_code[1]<=selected_ports[1]?failure_reason:2'd0;
                    report_buttons<=0;report_analog<={NEUTRAL,NEUTRAL};report_id<=0;report_native<=0;
                    state<=IDLE;
                    poll_wait<=(selected_protocol==MD3 || selected_protocol==MD6)?MD_POLL_DELAY:POLL_DELAY;
                end
                default: begin state<=IDLE;report_valid<=0;report_buttons<=0;end
            endcase
        end
    end
endmodule
