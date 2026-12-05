// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// Small 8N1 transport. All logic stays in the core clock domain.
module bu_uart_rx #(
    parameter integer CLOCK_HZ = 50000000,
    parameter integer BAUD = 115200
) (
    input wire clk, input wire reset, input wire rx,
    output reg [7:0] data = 0, output reg valid = 0
);
    localparam integer DIV = (CLOCK_HZ + BAUD/2) / BAUD;
    (* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION FORCED" *)
    reg [1:0] sync = 2'b11;
    reg [31:0] timer = 0;
    reg [3:0] phase = 0;
    reg [7:0] shift = 0;
    always @(posedge clk) begin
        sync <= {sync[0], rx};
        valid <= 0;
        if (reset) begin timer <= 0; phase <= 0; shift <= 0; end
        else case (phase)
            0: if (!sync[1]) begin timer <= DIV/2-1; phase <= 1; end
            1: if (timer != 0) timer <= timer-1'b1;
               else if (sync[1]) phase <= 0;
               else begin timer <= DIV-1; phase <= 2; end
            10: if (timer != 0) timer <= timer-1'b1;
                else begin
                    if (sync[1]) begin data <= shift; valid <= 1; end
                    phase <= 0;
                end
            default: if (timer != 0) timer <= timer-1'b1;
                     else begin
                         shift[phase-2] <= sync[1];
                         timer <= DIV-1; phase <= phase+1'b1;
                     end
        endcase
    end
endmodule

module bu_uart_tx #(
    parameter integer CLOCK_HZ = 50000000,
    parameter integer BAUD = 115200
) (
    input wire clk, input wire reset,
    input wire [7:0] data, input wire start,
    output reg tx = 1, output reg busy = 0
);
    localparam integer DIV = (CLOCK_HZ + BAUD/2) / BAUD;
    reg [31:0] timer = 0;
    reg [3:0] bits_left = 0;
    reg [9:0] shift = 10'h3ff;
    always @(posedge clk) begin
        if (reset) begin tx <= 1; busy <= 0; timer <= 0; bits_left <= 0; end
        else if (!busy) begin
            tx <= 1;
            if (start) begin
                shift <= {1'b1, data, 1'b0};
                tx <= 0; timer <= DIV-1; bits_left <= 10; busy <= 1;
            end
        end else if (timer != 0) timer <= timer-1'b1;
        else if (bits_left == 1) begin tx <= 1; busy <= 0; bits_left <= 0; end
        else begin
            shift <= {1'b1, shift[9:1]}; tx <= shift[1];
            bits_left <= bits_left-1'b1; timer <= DIV-1;
        end
    end
endmodule
