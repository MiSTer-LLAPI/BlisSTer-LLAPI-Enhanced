// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Ricardo Saraiva
//
// Standalone, read-only PlayStation SNAC host. Original implementation.
// Protocol reference: https://psx-spx.consoledev.net/controllersandmemorycards/
// Pinout: MiSTer-devel/PSX_MiSTer, PSX.sv (official dual-port SNAC).
// LSB first, CPOL=1/CPHA=1, 250 kHz. A bounded ACK-low/ACK-high handshake
// precedes every following byte; the final response byte needs no ACK.
// Supported native replies: 41 digital, 73 analog, 79 DS2 pressure.
// No configuration or rumble commands are issued. MOT bytes remain zero.
// A pad already in analog/pressure mode is read in its current mode.
//
// native_report[7:0] is the first payload byte (digital switches low),
// followed by up to seven further original bytes. Unused bytes are zero.
module llapi_snac_psx #(
    parameter integer CLK_HZ = 50000000,
    parameter integer POLL_US = 2000
) (
    input wire clk, reset, enable, quiesce,
    input wire [1:0] port_enable,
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
    localparam integer HALF_TICKS = CLK_HZ / 500000;
    localparam integer POLL_TICKS = POLL_US * US_TICKS;
    localparam integer POLL_BITS = $clog2(POLL_TICKS + 1);
    localparam integer WAIT_BITS = $clog2(128 * US_TICKS + 1);
    localparam [3:0] IDLE=0, SELECT_WAIT=1, BIT_LOW=2, BIT_HIGH=3,
                     BYTE_DONE=4, ACK_WAIT=5, BYTE_GAP=6, COMMIT=7, RELEASE=8;
    reg [3:0] state = IDLE;
    (* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
    reg [6:0] input_meta = 7'h7f, input_sync = 7'h7f;
    reg [POLL_BITS-1:0] poll_timer [0:1];
    reg [WAIT_BITS-1:0] timer = 0, ack_low_ticks = 0;
    reg active_port = 0, next_port = 0;
    reg [1:0] select_n = 2'b11;
    reg clock_out = 1, command_out = 1, ack_seen = 0;
    reg [2:0] bit_index = 0;
    reg [4:0] byte_index = 0, frame_bytes = 5;
    reg [7:0] tx_byte = 0, rx_byte = 0;
    reg [7:0] received [0:20];
    reg id_supported = 0;
    wire due0 = port_enable[0] && poll_timer[0] == 0;
    wire due1 = port_enable[1] && poll_timer[1] == 0;
    wire choose_port = due1 && (!due0 || next_port);
    assign busy = enable && !reset && state != IDLE;
    assign quiet = !busy && user_out == 7'h7f;
    assign supported_ports = 2'b11;
    assign rumble_supported = 2'b00;
    // rumble_request is deliberately unused: this reader never negotiates a
    // motor mapping, so it must neither claim support nor send motor values.

    // CS is registered explicitly: transitions between FSM encodings must not
    // create a pulse on either physical select line.
    assign user_out = enable && !reset && port_enable[active_port]
        ? {1'b1,clock_out,2'b11,command_out,select_n} : 7'h7f;

    reg [31:0] result_buttons;
    reg [71:0] result_analog;
    reg [63:0] result_native;
    reg [15:0] pressed;
    integer n;
    always @* begin
        pressed = ~{received[4],received[3]};
        result_buttons = 0;
        result_buttons[0]  = pressed[5];  // Right
        result_buttons[1]  = pressed[7];  // Left
        result_buttons[2]  = pressed[6];  // Down
        result_buttons[3]  = pressed[4];  // Up
        result_buttons[4]  = pressed[14]; // Cross
        result_buttons[5]  = pressed[13]; // Circle
        result_buttons[6]  = pressed[15]; // Square
        result_buttons[7]  = pressed[12]; // Triangle
        result_buttons[8]  = pressed[10]; // L1
        result_buttons[9]  = pressed[11]; // R1
        result_buttons[10] = pressed[0];  // Select
        result_buttons[11] = pressed[3];  // Start
        result_buttons[12] = pressed[1];  // L3
        result_buttons[13] = pressed[2];  // R3
        result_buttons[14] = pressed[8];  // L2
        result_buttons[15] = pressed[9];  // R2
        result_analog = NEUTRAL;
        if (frame_bytes >= 9) begin
            result_analog[7:0] = received[7];   // LX
            result_analog[15:8] = received[8];  // LY: positive down already
            result_analog[23:16] = received[5]; // RX
            result_analog[31:24] = received[6]; // RY
        end
        if (frame_bytes == 21) begin
            result_analog[39:32] = received[19]; // L2 pressure
            result_analog[47:40] = received[20]; // R2 pressure
        end
        result_native = 0;
        for (n=0; n<8; n=n+1)
            if (n+3 < frame_bytes) result_native[n*8 +: 8] = received[n+3];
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
            command_out <= 1;
            clock_out <= 1;
            select_n <= 2'b11;
            timer <= 20*US_TICKS-1;
            state <= RELEASE;
        end
    endtask

    integer p, j;
    initial begin
        poll_timer[0]=0;
        poll_timer[1]=0;
        for (j=0; j<21; j=j+1) received[j]=0;
    end
    always @(posedge clk) begin
        input_meta <= user_in;
        input_sync <= input_meta;
        update <= 0;
        fault <= 0;
        if (reset || !enable) begin
            state <= IDLE;
            input_meta <= 7'h7f;
            input_sync <= 7'h7f;
            clock_out <= 1;
            command_out <= 1;
            select_n <= 2'b11;
            timer <= 0;
            ack_seen <= 0;
            ack_low_ticks <= 0;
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
            // Disabling a slot is intentional cancellation, not a cable fault.
            if (state != IDLE && !port_enable[active_port]) begin
                state <= IDLE;
                clock_out <= 1;
                command_out <= 1;
                select_n <= 2'b11;
            end else case (state)
                IDLE: begin
                    clock_out <= 1;
                    command_out <= 1;
                    select_n <= 2'b11;
                    if (!quiesce && (due0 || due1)) begin
                        active_port <= choose_port;
                        select_n <= choose_port ? 2'b10 : 2'b01;
                        poll_timer[choose_port] <= POLL_TICKS-1;
                        next_port <= !choose_port;
                        byte_index <= 0;
                        bit_index <= 0;
                        frame_bytes <= 5;
                        id_supported <= 0;
                        rx_byte <= 0;
                        tx_byte <= 8'h01;
                        ack_seen <= 0;
                        ack_low_ticks <= 0;
                        for (j=0; j<21; j=j+1) received[j] <= 0;
                        timer <= 10*US_TICKS-1;
                        state <= SELECT_WAIT;
                    end
                end
                SELECT_WAIT: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else if (!input_sync[3]) reject_frame(2'b10);
                    else begin
                        command_out <= tx_byte[0];
                        clock_out <= 0;
                        timer <= HALF_TICKS-1;
                        state <= BIT_LOW;
                    end
                end
                BIT_LOW: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else begin
                        clock_out <= 1;
                        rx_byte[bit_index] <= input_sync[4];
                        timer <= HALF_TICKS-1;
                        state <= BIT_HIGH;
                    end
                end
                BIT_HIGH: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else if (bit_index == 7) begin
                        received[byte_index] <= rx_byte;
                        command_out <= 1;
                        state <= BYTE_DONE;
                    end else begin
                        bit_index <= bit_index+1'b1;
                        command_out <= tx_byte[bit_index+1'b1];
                        clock_out <= 0;
                        timer <= HALF_TICKS-1;
                        state <= BIT_LOW;
                    end
                end
                BYTE_DONE: begin
                    if (byte_index == 0 && received[0] != 8'hff)
                        reject_frame(2'b10);
                    else if (byte_index == 2 && received[2] != 8'h5a)
                        reject_frame(2'b10);
                    else if (byte_index == 2 && !id_supported)
                        reject_frame(2'b11);
                    else if (byte_index+1'b1 == frame_bytes)
                        state <= COMMIT;
                    else begin
                        if (byte_index == 1) begin
                            case (received[1])
                                8'h41: begin frame_bytes <= 5; id_supported <= 1; end
                                8'h73: begin frame_bytes <= 9; id_supported <= 1; end
                                8'h79: begin frame_bytes <= 21; id_supported <= 1; end
                                default: begin frame_bytes <= 3; id_supported <= 0; end
                            endcase
                        end
                        timer <= 100*US_TICKS-1;
                        ack_seen <= 0;
                        ack_low_ticks <= 0;
                        state <= ACK_WAIT;
                    end
                end
                ACK_WAIT: begin
                    if (timer == 0) reject_frame(2'b01);
                    else begin
                        timer <= timer-1'b1;
                        if (!input_sync[3]) begin
                            if (ack_low_ticks < US_TICKS) ack_low_ticks <= ack_low_ticks+1'b1;
                            if (ack_low_ticks >= US_TICKS-1) ack_seen <= 1;
                        end else if (ack_seen) begin
                            byte_index <= byte_index+1'b1;
                            tx_byte <= byte_index == 0 ? 8'h42 : 8'h00;
                            rx_byte <= 0;
                            bit_index <= 0;
                            timer <= 4*US_TICKS-1;
                            state <= BYTE_GAP;
                        end else ack_low_ticks <= 0;
                    end
                end
                BYTE_GAP: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else begin
                        command_out <= tx_byte[0];
                        clock_out <= 0;
                        timer <= HALF_TICKS-1;
                        state <= BIT_LOW;
                    end
                end
                COMMIT: begin
                    buttons[active_port] <= result_buttons;
                    analog[active_port] <= result_analog;
                    native_report[active_port] <= result_native;
                    device_id[active_port] <= received[1];
                    valid[active_port] <= 1;
                    presence_known[active_port] <= 1;
                    fault_code[active_port] <= 0;
                    update[active_port] <= 1;
                    command_out <= 1;
                    clock_out <= 1;
                    select_n <= 2'b11;
                    timer <= 20*US_TICKS-1;
                    state <= RELEASE;
                end
                RELEASE: begin
                    if (timer != 0) timer <= timer-1'b1;
                    else state <= IDLE;
                end
                default: begin
                    state <= IDLE;
                    select_n <= 2'b11;
                    clock_out <= 1;
                    command_out <= 1;
                end
            endcase
        end
    end
endmodule
