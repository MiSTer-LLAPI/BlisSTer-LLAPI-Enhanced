// SPDX-License-Identifier: MIT
// Read-only event-window measurements. A sample is a transport report or an
// observed HPS state change; it is NOT a USB HID poll or physical latency.
// Sixteen consecutive intervals, no divider. Jitter is peak-to-peak spread.
// Reset/reconnect/source/type changes discard partial windows and old results.
module llapi_lab_performance #(
    parameter integer CLK_HZ = 50000000,
    parameter integer MAX_GAP_US = 1000000
)(
    input wire clk, reset, clear_stats, enable, valid, update, type_changed,
    output wire [31:0] timestamp_us,
    output reg ready = 0,
    output reg [31:0] minimum_us = 0, average_us = 0, maximum_us = 0, jitter_us = 0
);
    localparam integer CYCLES_PER_US = CLK_HZ / 1000000;
    localparam integer SUB_WIDTH = CYCLES_PER_US < 2 ? 1 : $clog2(CYCLES_PER_US);
    reg [SUB_WIDTH-1:0] subcycle = 0;
    reg [31:0] timestamp = 0;
    reg [31:0] previous = 0;
    reg armed = 0;
    reg [3:0] count = 0;
    localparam integer GAP_WIDTH = MAX_GAP_US < 2 ? 1 : $clog2(MAX_GAP_US+1);
    localparam [GAP_WIDTH-1:0] GAP_MAX = {GAP_WIDTH{1'b1}};
    reg [GAP_WIDTH+3:0] total = 0;
    reg [GAP_WIDTH-1:0] low = GAP_MAX, high = 0;
    wire tick = subcycle == CYCLES_PER_US-1;
    wire [31:0] now_us = timestamp + (tick ? 32'd1 : 32'd0);
    assign timestamp_us=now_us;
    wire [31:0] interval = now_us - previous;
    // Only the accepted (bounded) interval enters these accumulators.
    wire [GAP_WIDTH-1:0] gap = interval[GAP_WIDTH-1:0];
    wire [GAP_WIDTH-1:0] next_low = gap < low ? gap : low;
    wire [GAP_WIDTH-1:0] next_high = gap > high ? gap : high;
    wire [GAP_WIDTH+3:0] next_total = total + {4'd0,gap};
    always @(posedge clk) begin
        subcycle <= tick ? 0 : subcycle + 1'b1;
        timestamp <= now_us;
        if (reset) begin
            subcycle <= 0; timestamp <= 0;
        end
        if (reset || clear_stats || !enable || !valid || type_changed) begin
            armed <= 0; count <= 0; total <= 0;
            low <= GAP_MAX; high <= 0;
            ready <= 0; minimum_us <= 0; average_us <= 0;
            maximum_us <= 0; jitter_us <= 0;
        end else if (armed && interval > MAX_GAP_US) begin
            // A long gap invalidates the displayed window, but not the pad's
            // presence. If an event arrives now, use it only as a baseline.
            armed <= update; previous <= now_us;
            count <= 0; total <= 0; low <= GAP_MAX; high <= 0;
            ready <= 0; minimum_us <= 0; average_us <= 0;
            maximum_us <= 0; jitter_us <= 0;
        end else if (update) begin
            previous <= now_us; armed <= 1;
            if (armed) begin
                if (count == 15) begin
                    minimum_us <= next_low; maximum_us <= next_high;
                    average_us <= next_total[GAP_WIDTH+3:4];
                    jitter_us <= next_high-next_low; ready <= 1;
                    count <= 0; total <= 0; low <= GAP_MAX; high <= 0;
                end else begin
                    count <= count + 1'b1; total <= next_total;
                    low <= next_low; high <= next_high;
                end
            end
        end
    end
endmodule
