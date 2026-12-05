// SPDX-License-Identifier: MIT
// Read-only analog laboratory. Raw input is retained unchanged; calibration
// affects only the displayed X/Y pairs (bytes 0/1 and 3/4), never the adapter.
module llapi_axis_test (
    input wire clk, reset, clear_stats,
    input wire snapshot_valid, snapshot_update, type_changed,
    input wire [71:0] raw_analog,
    input wire capture_center, calibrated_mode,
    input wire [2:0] deadzone_select,
    input wire invert_x, invert_y, swap_sticks,
    output reg [71:0] adjusted_analog,
    output reg [71:0] minimum_analog = 0,
    output reg [71:0] maximum_analog = 0,
    output reg [71:0] center_analog = 72'h080000808080808080,
    output reg center_valid = 0,
    output reg range_valid = 0,
    output reg [7:0] deadzone
);
    reg was_valid = 0;
    reg old_capture = 0;
    wire capture_edge = capture_center && !old_capture;
    integer n;
    always @(posedge clk) begin
        old_capture <= capture_center;
        was_valid <= snapshot_valid;
        if (reset) begin
            minimum_analog <= 0; maximum_analog <= 0;
            center_analog <= 72'h080000808080808080;
            center_valid <= 0; range_valid <= 0; was_valid <= 0;
        end else begin
            if (!snapshot_valid || type_changed) begin
                center_analog <= 72'h080000808080808080;
                center_valid <= 0; range_valid <= 0;
            end
            if (clear_stats) range_valid <= 0;
            if (snapshot_valid && snapshot_update) begin
                if (!range_valid || !was_valid || type_changed || clear_stats) begin
                    minimum_analog <= raw_analog;
                    maximum_analog <= raw_analog;
                end else for (n = 0; n < 9; n = n + 1) begin
                    if (raw_analog[n*8 +: 8] < minimum_analog[n*8 +: 8])
                        minimum_analog[n*8 +: 8] <= raw_analog[n*8 +: 8];
                    if (raw_analog[n*8 +: 8] > maximum_analog[n*8 +: 8])
                        maximum_analog[n*8 +: 8] <= raw_analog[n*8 +: 8];
                end
                range_valid <= 1;
            end
            if (capture_edge && snapshot_valid && !type_changed) begin
                center_analog <= raw_analog;
                center_valid <= 1;
            end
        end
    end

    integer k, delta, value;
    reg [71:0] processed;
    always_comb begin
        case (deadzone_select)
            1: deadzone = 2;
            2: deadzone = 4;
            3: deadzone = 8;
            4: deadzone = 16;
            default: deadzone = 0;
        endcase
        processed = raw_analog;
        k = 0; delta = 0; value = 0;
        if (calibrated_mode) begin
            for (k = 0; k < 6; k = k + 1) begin
                if (k == 0 || k == 1 || k == 3 || k == 4) begin
                    delta = {1'b0,raw_analog[k*8 +: 8]} -
                            (center_valid ? {1'b0,center_analog[k*8 +: 8]} : 128);
                    // Explicit signed extension is accepted by Quartus 20.1 as
                    // well as the simulator; keep both comparisons signed.
                    if (delta <= $signed({24'd0, deadzone}) &&
                        delta >= -$signed({24'd0, deadzone})) delta = 0;
                    if (((k == 0 || k == 3) && invert_x) ||
                        ((k == 1 || k == 4) && invert_y)) delta = -delta;
                    value = 128 + delta;
                    if (value < 0) processed[k*8 +: 8] = 0;
                    else if (value > 255) processed[k*8 +: 8] = 255;
                    else processed[k*8 +: 8] = value[7:0];
                end
            end
        end
        adjusted_analog = processed;
        if (calibrated_mode && swap_sticks) begin
            adjusted_analog[7:0] = processed[31:24];
            adjusted_analog[15:8] = processed[39:32];
            adjusted_analog[31:24] = processed[7:0];
            adjusted_analog[39:32] = processed[15:8];
        end
    end
endmodule
