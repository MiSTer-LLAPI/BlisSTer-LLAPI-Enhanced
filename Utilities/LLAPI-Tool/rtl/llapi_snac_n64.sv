// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Ricardo Saraiva
//
// Standalone read-only N64 Joybus host. Original implementation.
// References: libdragon joybus_commands.h; MiSTer-devel/N64_MiSTer N64.sv
// and rtl/N64_SNAC.v; original Joybus wire captures at
// https://sites.google.com/site/consoleprotocols/home/nintendo-joy-bus-documentation
//
// Each poll identifies the device (00 -> 05 00 status), then reads state
// (01 -> buttons/buttons/signed X/signed Y). No accessory read/write/reset
// or rumble command is issued. An accessory-presence bit is not a Rumble Pak
// identity, so rumble_supported remains zero.
// Native P1/P2/P3/P4 data wires are USER1/USER0/USER5/USER4 respectively.
// bank=0 exposes P1/P2, bank=1 P3/P4. The selected bank is snapshotted;
// changing it immediately releases all host lines and invalidates old data.
// native_report contains the four original read bytes, first byte in [7:0].
module llapi_snac_n64 #(
    parameter integer CLK_HZ = 50000000,
    parameter integer POLL_US = 2000
) (
    input wire clk, reset, enable, quiesce,
    input wire [1:0] port_enable,
    input wire bank,
    input wire [6:0] user_in,
    input wire [1:0][15:0] rumble_request,
    output wire [6:0] user_out,
    output wire busy, quiet,
    output reg [1:0] update = 0,
    output reg [1:0] valid = 0,
    output reg [1:0] fault = 0,
    output reg [1:0] presence_known = 0,
    output wire [1:0] supported_ports, rumble_supported,
    output reg [1:0][1:0] fault_code = 0,
    output reg [1:0][31:0] buttons = 0,
    output reg [1:0][71:0] analog = {2{72'hFF_80_80_00_00_80_80_80_80}},
    output reg [1:0][7:0] device_id = 0,
    output reg [1:0][63:0] native_report = 0
);
    localparam [71:0] NEUTRAL = 72'hFF_80_80_00_00_80_80_80_80;
    localparam integer US_TICKS = CLK_HZ / 1000000;
    localparam integer POLL_TICKS = POLL_US * US_TICKS;
    localparam integer POLL_BITS = $clog2(POLL_TICKS + 1);
    localparam integer WAIT_BITS = $clog2(128 * US_TICKS + 1);
    localparam [3:0] IDLE=0, TX_LOW=1, TX_HIGH=2, TX_STOP=3,
                     RX_WAIT=4, RX_LOW=5, RX_END=6, READ_GAP=7, RELEASE=8;
    reg [3:0] state = IDLE;
    (* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
    reg [6:0] input_meta = 7'h7f, input_sync = 7'h7f;
    reg [6:0] input_previous = 7'h7f;
    reg [POLL_BITS-1:0] poll_timer [0:1];
    reg [WAIT_BITS-1:0] timer = 0, low_ticks = 0, high_ticks = 0;
    reg active_port = 0, next_port = 0, active_bank = 0, previous_bank = 0;
    reg [6:0] drive_mask = 0;
    reg [7:0] command = 0, identified_type = 0;
    reg [2:0] tx_bit = 7;
    reg [5:0] received_bits = 0, expected_bits = 24;
    reg [31:0] received = 0;
    wire [2:0] active_pin = active_bank ? (active_port ? 3'd4 : 3'd5)
                                                  : (active_port ? 3'd0 : 3'd1);
    wire data_fall = input_previous[active_pin] && !input_sync[active_pin];
    wire data_rise = !input_previous[active_pin] && input_sync[active_pin];
    wire due0 = port_enable[0] && poll_timer[0] == 0;
    wire due1 = port_enable[1] && poll_timer[1] == 0;
    wire choose_port = due1 && (!due0 || next_port);
    assign busy = enable && !reset && bank == previous_bank && state != IDLE;
    assign quiet = !busy && user_out == 7'h7f;
    assign supported_ports = 2'b11;
    assign rumble_supported = 2'b00;
    // rumble_request is ignored until accessory identity/CRC/motor stop are
    // implemented and tested; ordinary controller reads never touch a Pak.

    // Register the physical one-hot drive, rather than combinationally moving
    // a low pulse between pins as active_port/active_bank change. Every new
    // command starts from an all-released mask.
    function automatic [6:0] pin_mask(input b,input p);
        case ({b,p})
            2'b00: pin_mask=7'b0000010;
            2'b01: pin_mask=7'b0000001;
            2'b10: pin_mask=7'b0100000;
            2'b11: pin_mask=7'b0010000;
        endcase
    endfunction
    assign user_out = enable && !reset && bank == active_bank
                      && port_enable[active_port] ? ~drive_mask : 7'h7f;

    reg [31:0] result_buttons;
    reg [71:0] result_analog;
    reg [63:0] result_native;
    always @* begin
        result_buttons = 0;
        result_buttons[0]  = received[24]; // D-right
        result_buttons[1]  = received[25]; // D-left
        result_buttons[2]  = received[26]; // D-down
        result_buttons[3]  = received[27]; // D-up
        result_buttons[4]  = received[30]; // B
        result_buttons[5]  = received[31]; // A
        result_buttons[6]  = received[17]; // C-left
        result_buttons[7]  = received[18]; // C-down
        result_buttons[8]  = received[21]; // L
        result_buttons[9]  = received[20]; // R
        result_buttons[11] = received[28]; // Start
        result_buttons[14] = received[29]; // Z
        result_buttons[16] = received[19]; // C-up
        result_buttons[17] = received[16]; // C-right
        result_analog = NEUTRAL;
        // Signed native X/Y become unsigned centered at128; native Y is up.
        result_analog[7:0] = received[15:8] ^ 8'h80;
        result_analog[15:8] = received[7:0] == 8'h80 ? 8'hff : 8'h80-received[7:0];
        result_native = {32'd0,received[7:0],received[15:8],received[23:16],received[31:24]};
    end

    task automatic reject_frame(input [1:0] reason);
        begin
            valid[active_port] <= 0;
            presence_known[active_port] <= 0;
            buttons[active_port] <= 0;
            analog[active_port] <= NEUTRAL;
            device_id[active_port] <= 0;
            native_report[active_port] <= 0;
            fault[active_port] <= 1;
            fault_code[active_port] <= reason;
            drive_mask <= 0;
            timer <= 20*US_TICKS-1;
            state <= RELEASE;
        end
    endtask

    integer p;
    initial begin poll_timer[0]=0; poll_timer[1]=0; end
    always @(posedge clk) begin
        input_meta <= user_in;
        input_sync <= input_meta;
        input_previous <= input_sync;
        previous_bank <= bank;
        update <= 0;
        fault <= 0;
        if (reset || !enable || bank != previous_bank) begin
            state <= IDLE;
            input_meta <= 7'h7f;
            input_sync <= 7'h7f;
            input_previous <= 7'h7f;
            drive_mask <= 0;
            timer <= 0;
            low_ticks <= 0;
            high_ticks <= 0;
            active_bank <= bank;
            next_port <= 0;
            valid <= 0;
            presence_known <= 0;
            fault_code <= 0;
            buttons <= 0;
            analog <= {2{NEUTRAL}};
            device_id <= 0;
            native_report <= 0;
            poll_timer[0] <= 0;
            poll_timer[1] <= 0;
            received <= 0;
            received_bits <= 0;
        end else begin
            for (p=0; p<2; p=p+1) begin
                if (poll_timer[p] != 0) poll_timer[p] <= poll_timer[p]-1'b1;
                if (!port_enable[p]) begin
                    poll_timer[p] <= 0;
                    valid[p] <= 0;
                    presence_known[p] <= 0;
                    fault_code[p] <= 0;
                    buttons[p] <= 0;
                    analog[p] <= NEUTRAL;
                    device_id[p] <= 0;
                    native_report[p] <= 0;
                end
            end
            if (state != IDLE && !port_enable[active_port]) begin
                state <= IDLE;
                drive_mask <= 0;
            end else case (state)
                IDLE: begin
                    drive_mask <= 0;
                    if (!quiesce && (due0 || due1)) begin
                        active_port <= choose_port;
                        active_bank <= bank;
                        poll_timer[choose_port] <= POLL_TICKS-1;
                        next_port <= !choose_port;
                        command <= 8'h00;
                        identified_type <= 0;
                        tx_bit <= 7;
                        received <= 0;
                        received_bits <= 0;
                        expected_bits <= 24;
                        drive_mask <= pin_mask(bank,choose_port);
                        timer <= 3*US_TICKS-1; // First bit of identify is zero.
                        state <= TX_LOW;
                    end
                end
                TX_LOW: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else begin
                        drive_mask <= 0;
                        timer <= (command[tx_bit] ? 3*US_TICKS : US_TICKS)-1;
                        state <= TX_HIGH;
                    end
                end
                TX_HIGH: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else if (tx_bit == 0) begin
                        drive_mask <= pin_mask(active_bank,active_port);
                        timer <= US_TICKS-1; // Host stop:1us low, then release.
                        state <= TX_STOP;
                    end else begin
                        tx_bit <= tx_bit-1'b1;
                        drive_mask <= pin_mask(active_bank,active_port);
                        timer <= (command[tx_bit-1'b1] ? US_TICKS : 3*US_TICKS)-1;
                        state <= TX_LOW;
                    end
                end
                TX_STOP: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else begin
                        drive_mask <= 0;
                        high_ticks <= 0;
                        timer <= 32*US_TICKS-1;
                        state <= RX_WAIT;
                    end
                end
                RX_WAIT: begin
                    if (timer == 0) reject_frame(2'b01);
                    else begin
                        timer <= timer-1'b1;
                        if (high_ticks < 32*US_TICKS) high_ticks <= high_ticks+1'b1;
                        if (data_fall) begin
                            if (received_bits != 0 &&
                                    (high_ticks < US_TICKS/2 || high_ticks > 9*US_TICKS/2))
                                reject_frame(2'b10);
                            else begin
                                low_ticks <= 0;
                                state <= RX_LOW;
                            end
                        end
                    end
                end
                RX_LOW: begin
                    if (low_ticks >= 4*US_TICKS) reject_frame(2'b10);
                    else begin
                        low_ticks <= low_ticks+1'b1;
                        if (data_rise) begin
                            if (received_bits == expected_bits) begin
                                // N64 controller stop is2us low/2us high.
                                if (low_ticks < 3*US_TICKS/2 || low_ticks > 5*US_TICKS/2)
                                    reject_frame(2'b10);
                                else begin
                                    timer <= 2*US_TICKS-1;
                                    state <= RX_END;
                                end
                            end else if ((low_ticks >= US_TICKS/2 && low_ticks <= 3*US_TICKS/2)
                                      || (low_ticks >= 5*US_TICKS/2 && low_ticks <= 7*US_TICKS/2)) begin
                                received <= {received[30:0],low_ticks < 2*US_TICKS};
                                received_bits <= received_bits+1'b1;
                                timer <= 32*US_TICKS-1;
                                high_ticks <= 0;
                                state <= RX_WAIT;
                            end else reject_frame(2'b10);
                        end
                    end
                end
                RX_END: begin
                    if (!input_sync[active_pin]) reject_frame(2'b10);
                    else if (timer != 0) timer <= timer-1'b1;
                    else if (command == 8'h00) begin
                        if (received[23:8] != 16'h0500) reject_frame(2'b11);
                        else if (quiesce) state <= IDLE;
                        else begin
                            identified_type <= received[23:16];
                            command <= 8'h01;
                            timer <= 50*US_TICKS-1;
                            state <= READ_GAP;
                        end
                    end else begin
                        buttons[active_port] <= result_buttons;
                        analog[active_port] <= result_analog;
                        native_report[active_port] <= result_native;
                        device_id[active_port] <= identified_type;
                        valid[active_port] <= 1;
                        presence_known[active_port] <= 1;
                        fault_code[active_port] <= 0;
                        update[active_port] <= 1;
                        drive_mask <= 0;
                        timer <= 20*US_TICKS-1;
                        state <= RELEASE;
                    end
                end
                READ_GAP: begin
                    if (quiesce) state <= IDLE;
                    else if (timer != 0) timer <= timer-1'b1;
                    else begin
                        tx_bit <= 7;
                        received <= 0;
                        received_bits <= 0;
                        expected_bits <= 32;
                        drive_mask <= pin_mask(active_bank,active_port);
                        timer <= 3*US_TICKS-1;
                        state <= TX_LOW;
                    end
                end
                RELEASE: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else state <= IDLE;
                end
                default: begin state <= IDLE; drive_mask <= 0; end
            endcase
        end
    end
endmodule
