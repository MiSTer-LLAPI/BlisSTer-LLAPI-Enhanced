// Passive LLAPI report diagnostics. Copyright 2026 Ricardo Saraiva.
// SPDX-License-Identifier: MIT
//
// All inputs and outputs belong to clk. This module has no bus outputs and
// cannot poll, reset, pause or otherwise change the controller transport.
// CLK_HZ must be an integer multiple of 1 MHz. Times are complete elapsed us;
// both time and event counters saturate instead of wrapping.
//
// A snapshot is captured only on enable && valid && update. Captured input
// data survives loss/disable, with valid low. report_seen is sticky until reset;
// age_us continues ageing the last captured report even during a link loss.
// Neither signal asserts that a controller is physically present/unplugged.
//
// Intervals need two accepted reports in one valid, enabled, same-type segment.
// Loss, disable, type change or clear_stats cancels that baseline. The maximum
// is historical for this port until clear_stats/reset, including earlier types.
// Modes can arrive later than a report and are captured independently.
//
// Priority: reset wins over everything. clear_stats wins over same-cycle
// statistics events, but never discards a same-cycle live snapshot or its age.
// clear_stats also clears fault history and interval qualification; it does not
// clear report_seen or captured input data. Transport disable clears no history.

module llapi_port_diagnostics #(
    parameter integer CLK_HZ = 50000000,
    parameter integer TIME_WIDTH = 32,
    parameter integer COUNT_WIDTH = 32
) (
    input wire clk,
    input wire reset,
    input wire clear_stats,
    input wire transport_enable,
    input wire snapshot_valid,
    input wire snapshot_update,
    input wire link_fault,
    input wire [1:0] fault_reason,
    input wire type_changed,
    input wire [7:0] controller_type,
    input wire [31:0] buttons,
    input wire [71:0] analog,
    input wire [7:0] modes,
    input wire modes_valid,

    output wire enabled,
    output wire valid,
    output reg report_seen,
    output reg interval_valid,
    output reg [TIME_WIDTH-1:0] age_us,
    output reg [TIME_WIDTH-1:0] last_interval_us,
    output reg [TIME_WIDTH-1:0] max_interval_us,
    output reg [COUNT_WIDTH-1:0] report_count,
    output reg [COUNT_WIDTH-1:0] fault_count,
    output reg [COUNT_WIDTH-1:0] timeout_count,
    output reg [COUNT_WIDTH-1:0] rejected_count,
    output reg [COUNT_WIDTH-1:0] receive_timeout_count,
    output reg [COUNT_WIDTH-1:0] type_change_count,
    output reg [1:0] last_fault_reason,
    output reg fault_seen,
    output reg [7:0] captured_type,
    output reg [31:0] captured_buttons,
    output reg [71:0] captured_analog,
    output reg [7:0] captured_modes,
    output reg captured_modes_valid
);

    localparam integer CYCLES_PER_US = (CLK_HZ < 1000000) ? 1 : CLK_HZ / 1000000;
    localparam integer SUB_WIDTH = (CYCLES_PER_US < 2) ? 1 : $clog2(CYCLES_PER_US);
    localparam [SUB_WIDTH-1:0] LAST_SUBCYCLE = CYCLES_PER_US - 1;
    localparam [TIME_WIDTH-1:0] TIME_MAX = {TIME_WIDTH{1'b1}};
    localparam [COUNT_WIDTH-1:0] COUNT_MAX = {COUNT_WIDTH{1'b1}};

    reg [SUB_WIDTH-1:0] age_subcycle;
    reg segment_seen;
    reg interval_armed;

    wire accepted_report = transport_enable && snapshot_valid && snapshot_update;
    wire age_tick = age_subcycle == LAST_SUBCYCLE;
    // Include this clock edge when measuring a new report's interarrival time.
    wire [TIME_WIDTH-1:0] elapsed_us =
        (report_seen && age_tick && age_us != TIME_MAX) ? age_us + 1'b1 : age_us;

    assign enabled = transport_enable;
    assign valid = transport_enable && snapshot_valid && segment_seen;

    function automatic [COUNT_WIDTH-1:0] increment_count;
        input [COUNT_WIDTH-1:0] value;
        begin
            increment_count = (value == COUNT_MAX) ? value : value + 1'b1;
        end
    endfunction

    // synthesis translate_off
    initial begin
        if (CLK_HZ < 1000000 || (CLK_HZ % 1000000) != 0)
            $fatal(1, "llapi_port_diagnostics CLK_HZ must be an integer multiple of 1 MHz");
        if (TIME_WIDTH < 1 || COUNT_WIDTH < 1)
            $fatal(1, "llapi_port_diagnostics counter widths must be positive");
    end
    // synthesis translate_on

    always @(posedge clk) begin
        if (reset) begin
            report_seen <= 1'b0;
            segment_seen <= 1'b0;
            interval_armed <= 1'b0;
            interval_valid <= 1'b0;
            age_subcycle <= 0;
            age_us <= 0;
            last_interval_us <= 0;
            max_interval_us <= 0;
            report_count <= 0;
            fault_count <= 0;
            timeout_count <= 0;
            rejected_count <= 0;
            receive_timeout_count <= 0;
            type_change_count <= 0;
            last_fault_reason <= 0;
            fault_seen <= 1'b0;
            captured_type <= 0;
            captured_buttons <= 0;
            captured_analog <= 0;
            captured_modes <= 0;
            captured_modes_valid <= 1'b0;
        end else begin
            if (report_seen) begin
                if (age_tick) begin
                    age_subcycle <= 0;
                    age_us <= elapsed_us;
                end else begin
                    age_subcycle <= age_subcycle + 1'b1;
                end
            end

            if (!transport_enable || !snapshot_valid) begin
                segment_seen <= 1'b0;
                interval_armed <= 1'b0;
                interval_valid <= 1'b0;
            end

            if (accepted_report) begin
                report_seen <= 1'b1;
                segment_seen <= 1'b1;
                captured_type <= controller_type;
                captured_buttons <= buttons;
                captured_analog <= analog;
                age_us <= 0;
                age_subcycle <= 0;
            end

            if (transport_enable && snapshot_valid && modes_valid &&
                (segment_seen || accepted_report)) begin
                captured_modes <= modes;
                captured_modes_valid <= 1'b1;
            end else begin
                captured_modes_valid <= 1'b0;
            end

            if (clear_stats) begin
                report_count <= 0;
                fault_count <= 0;
                timeout_count <= 0;
                rejected_count <= 0;
                receive_timeout_count <= 0;
                type_change_count <= 0;
                last_fault_reason <= 0;
                fault_seen <= 1'b0;
                interval_armed <= 1'b0;
                interval_valid <= 1'b0;
                last_interval_us <= 0;
                max_interval_us <= 0;
            end else begin
                if (accepted_report) begin
                    report_count <= increment_count(report_count);
                    if (type_changed)
                        type_change_count <= increment_count(type_change_count);

                    if (interval_armed && !type_changed) begin
                        last_interval_us <= elapsed_us;
                        interval_valid <= 1'b1;
                        if (elapsed_us > max_interval_us)
                            max_interval_us <= elapsed_us;
                    end else begin
                        interval_valid <= 1'b0;
                    end
                    interval_armed <= 1'b1;
                end

                // A fault need not invalidate an ordinary snapshot: optional
                // command failures may leave the last controller report valid.
                if (transport_enable && link_fault) begin
                    fault_count <= increment_count(fault_count);
                    last_fault_reason <= fault_reason;
                    fault_seen <= 1'b1;
                    case (fault_reason)
                        2'd1: timeout_count <= increment_count(timeout_count);
                        2'd2: rejected_count <= increment_count(rejected_count);
                        2'd3: receive_timeout_count <= increment_count(receive_timeout_count);
                        default: begin end // Count event without inventing a cause.
                    endcase
                end
            end
        end
    end
endmodule
