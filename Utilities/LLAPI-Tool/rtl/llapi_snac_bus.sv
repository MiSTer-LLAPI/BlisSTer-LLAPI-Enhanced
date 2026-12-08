// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// One physical USER_IO owner. A configuration is immutable during a poll.
// Old LLAPI rumble drains through llapi_test_port before ownership changes.
// The released guard is time-based: a passive pad can hold input lines low.
module llapi_snac_bus #(
    parameter integer CLK_HZ = 50000000,
    parameter integer GUARD_US = 50000
) (
    input wire clk, reset,
    input wire requested_snac,
    input wire [3:0] requested_protocol,
    input wire [1:0] requested_adapter,
    input wire requested_bank, hold_tests,
    input wire [1:0] port_enable,
    input wire llapi_quiet,
    input wire [6:0] llapi_out, user_in,
    output wire llapi_allow, active_snac,
    output wire [3:0] active_protocol,
    output wire [1:0] active_adapter,
    output wire active_bank, switch_pending,
    output reg session_changed = 0,
    output wire bus_quiet, configuration_ok,
    output wire [1:0] enabled_ports, supported_ports,
    output wire [6:0] user_out,
    output wire [1:0] update, valid, fault, presence_known,
    output wire [1:0][1:0] fault_code,
    output wire [1:0][31:0] buttons,
    output wire [1:0][71:0] analog,
    output wire [1:0][7:0] device_id,
    output wire [1:0][63:0] native_report
);
    localparam integer GUARD_CYCLES = (CLK_HZ / 1000000) * GUARD_US;
    localparam integer TIMER_W = GUARD_CYCLES < 2 ? 1 : $clog2(GUARD_CYCLES+1);
    localparam [1:0] OFF=0, RUN=1, DRAIN=2, GUARD=3;
    reg [1:0] state = OFF;
    // Keep ownership enabled across RUN -> DRAIN. Do not decode a multibit
    // FSM transition directly onto native latch/clock output gating.
    reg route_enable = 0;
    reg [TIMER_W-1:0] timer = 0;
    reg [9:0] active = 0;
    wire [9:0] requested = requested_snac ?
        {1'b1, requested_protocol, requested_adapter, requested_bank, port_enable} : 10'd0;
    assign active_snac = active[9];
    assign active_protocol = active[8:5];
    assign active_adapter = active[4:3];
    assign active_bank = active[2];
    wire changing = requested != active || hold_tests;
    assign switch_pending = state != RUN || changing;
    assign llapi_allow = !reset && state==RUN && !active_snac && !changing;
    assign configuration_ok = active_protocol <= 10 ? (active_adapter==0 || active_adapter==3) :
        active_protocol==11 ? active_adapter==1 :
        active_protocol==12 ? (active_adapter==0 || active_adapter==2) : 1'b0;
    wire snac_enable = !reset && route_enable && active_snac && configuration_ok;
    wire quiesce = state!=RUN || changing;
    wire [2:0] host_enable = {
        snac_enable && active_protocol==12,
        snac_enable && active_protocol==11,
        snac_enable && active_protocol<=10
    };
    wire [1:0] host_index = active_protocol==12 ? 2 : active_protocol==11 ? 1 : 0;
    wire [2:0][6:0] host_out;
    wire [2:0] host_busy, host_quiet;
    wire [2:0][1:0] host_update, host_valid, host_fault, host_presence, host_supported;
    wire [2:0][1:0][1:0] host_fault_code;
    wire [2:0][1:0][31:0] host_buttons;
    wire [2:0][1:0][71:0] host_analog;
    wire [2:0][1:0][7:0] host_id;
    wire [2:0][1:0][63:0] host_native;
    // Classic 1P uses the same P1 pins as Classic/mini, but never clocks P2.
    // Adapter 3 is deliberately invalid for the dedicated PSX/N64 protocols.
    wire [1:0] physical_mask = active_adapter==3 ||
        (active_protocol==12 && active_adapter==0) ? 2'b01 : 2'b11;
    wire [1:0] active_ports = active[1:0] & physical_mask;
    assign supported_ports = configuration_ok ? host_supported[host_index] & physical_mask : 2'b00;
    assign enabled_ports = snac_enable && !quiesce ? active_ports & supported_ports : 2'b00;
    wire old_quiet = active_snac ? (&host_quiet) : llapi_quiet;
    assign bus_quiet = !reset && state==OFF && old_quiet;

    always @(posedge clk) begin
        session_changed <= 0;
        if (reset) begin
            state <= OFF; timer <= 0; active <= 0; route_enable <= 0;
        end else case (state)
            OFF: begin
                timer <= 0;
                if (!hold_tests) state <= GUARD;
            end
            RUN: begin
                timer <= 0;
                if (changing) state <= DRAIN;
            end
            DRAIN: begin
                if (old_quiet) begin state <= GUARD; timer <= 0; route_enable <= 0; end
            end
            GUARD: begin
                // Inactive hosts may still be clearing their synchronous state.
                if (!old_quiet) timer <= 0;
                else if (timer >= GUARD_CYCLES-1) begin
                    active <= requested;
                    timer <= 0;
                    session_changed <= active != requested;
                    state <= hold_tests ? OFF : RUN;
                    route_enable <= !hold_tests;
                end else timer <= timer + 1'b1;
            end
            default: begin state <= OFF; timer <= 0; route_enable <= 0; end
        endcase
    end

    assign user_out = reset || !route_enable ? 7'h7f :
        active_snac ? (configuration_ok ? host_out[host_index] : 7'h7f) : llapi_out;
    // Data become actionable only after the selected configuration is active.
    assign update = host_update[host_index] & enabled_ports;
    assign valid = host_valid[host_index] & enabled_ports;
    assign fault = host_fault[host_index] & enabled_ports;
    assign presence_known = host_presence[host_index] & enabled_ports;
    assign fault_code = host_fault_code[host_index];
    wire [1:0][31:0] selected_buttons = host_buttons[host_index];
    wire [1:0][71:0] selected_analog = host_analog[host_index];
    wire [1:0][7:0] selected_id = host_id[host_index];
    wire [1:0][63:0] selected_native = host_native[host_index];
    genvar p;
    generate for (p=0; p<2; p=p+1) begin: snapshots
        assign buttons[p] = valid[p] ? selected_buttons[p] : 32'd0;
        assign analog[p] = valid[p] ? selected_analog[p] : 72'hFF_80_80_00_00_80_80_80_80;
        assign device_id[p] = valid[p] ? selected_id[p] : 8'd0;
        assign native_report[p] = valid[p] ? selected_native[p] : 64'd0;
    end endgenerate

    llapi_snac_classic #(.CLK_HZ(CLK_HZ)) classic (
        .clk(clk),.reset(reset),.enable(host_enable[0]),.quiesce(quiesce),
        .port_enable(active_ports),.protocol(active_protocol),.user_in(user_in),
        .user_out(host_out[0]),.busy(host_busy[0]),.quiet(host_quiet[0]),
        .update(host_update[0]),.valid(host_valid[0]),.fault(host_fault[0]),
        .presence_known(host_presence[0]),.supported_ports(host_supported[0]),
        .fault_code(host_fault_code[0]),.buttons(host_buttons[0]),.analog(host_analog[0]),
        .device_id(host_id[0]),.native_report(host_native[0])
    );
    llapi_snac_psx #(.CLK_HZ(CLK_HZ)) psx (
        .clk(clk),.reset(reset),.enable(host_enable[1]),.quiesce(quiesce),
        .port_enable(active_ports),.user_in(user_in),.rumble_request(32'd0),.rumble_supported(),
        .user_out(host_out[1]),.busy(host_busy[1]),.quiet(host_quiet[1]),
        .update(host_update[1]),.valid(host_valid[1]),.fault(host_fault[1]),
        .presence_known(host_presence[1]),.supported_ports(host_supported[1]),
        .fault_code(host_fault_code[1]),.buttons(host_buttons[1]),.analog(host_analog[1]),
        .device_id(host_id[1]),.native_report(host_native[1])
    );
    llapi_snac_n64 #(.CLK_HZ(CLK_HZ)) n64 (
        .clk(clk),.reset(reset),.enable(host_enable[2]),.quiesce(quiesce),
        .port_enable(active_ports),.bank(active_adapter==2 && active_bank),.user_in(user_in),
        .rumble_request(32'd0),.rumble_supported(),
        .user_out(host_out[2]),.busy(host_busy[2]),.quiet(host_quiet[2]),
        .update(host_update[2]),.valid(host_valid[2]),.fault(host_fault[2]),
        .presence_known(host_presence[2]),.supported_ports(host_supported[2]),
        .fault_code(host_fault_code[2]),.buttons(host_buttons[2]),.analog(host_analog[2]),
        .device_id(host_id[2]),.native_report(host_native[2])
    );
endmodule
