// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// Firmware commands travel over the internal FPGA/HPS UART. The Linux helper
// owns USB flashing. LLAPI and USB rumble must be quiescent before this link
// can accept an action. OSD/core resets do not reset this session interlock.
module llapi_firmware_update (
    input wire clk, reset,
    input wire request_mode, package_allowed,
    input wire [3:0] actions,
    input wire [1:0] target,
    input wire ports_quiet,
    input wire uart_rx,
    output wire uart_tx,
    output wire hold_tests,
    output wire linked, pending,
    output wire [3:0] state,
    output wire [1:0] active_port,
    output wire [7:0] progress, flags, error,
    output wire [3:0] menu_disable
);
    wire action, command_ready;
    wire [2:0] command;
    wire [1:0] command_port;
    llapi_firmware_gate gate (
        .clk(clk), .reset(reset), .request_mode(request_mode),
        .package_allowed(package_allowed),
        .actions(actions), .target(target), .ports_quiet(ports_quiet),
        .linked(linked), .pending(pending), .command_ready(command_ready),
        .state(state), .active_port(active_port), .flags(flags),
        .hold_tests(hold_tests), .menu_disable(menu_disable),
        .action(action), .command(command), .command_port(command_port)
    );
    bu_link link (
        .clk(clk), .reset(reset || !hold_tests || !ports_quiet),
        .rx(uart_rx), .tx(uart_tx), .action(action),
        .command(command), .port(command_port),
        .command_ready(command_ready), .linked(linked), .pending(pending),
        .state(state), .active_port(active_port), .progress(progress),
        .flags(flags), .error_code(error)
    );
endmodule

// This controller uses the acknowledged helper state, never a timer, to end
// a possible flash session. Losing the link or changing the mode switch cannot
// release LLAPI while an operation may still be running on the ARM processor.
module llapi_firmware_gate (
    input wire clk, reset, request_mode, package_allowed,
    input wire [3:0] actions,
    input wire [1:0] target,
    input wire ports_quiet, linked, pending, command_ready,
    input wire [3:0] state,
    input wire [1:0] active_port,
    input wire [7:0] flags,
    output wire hold_tests,
    output wire [3:0] menu_disable,
    output reg action,
    output reg [2:0] command,
    output reg [1:0] command_port
);
    reg hold_latched = 0;
    reg operation_lock = 0;
    reg pending_seen = 0;
    reg [3:0] old_actions = 0;
    wire [3:0] pressed = actions & ~old_actions;
    wire one_action = pressed != 0 && (pressed & (pressed - 1'b1)) == 0;
    wire terminal_state = state == 0 || state == 2 || state == 6 || state == 7 || state == 8;
    wire common_ready = hold_tests && ports_quiet && linked && command_ready && !pending;
    wire check_ready = common_ready && request_mode && package_allowed && !operation_lock && terminal_state;
    wire prepare_ready = check_ready && flags[1] && target != 3;
    // Never start the BlisSTer programmer for a GPA/SNAC selection. A release
    // acknowledgement and cancellation remain available to end an old session.
    wire confirm_ready = common_ready && ((state == 3 && package_allowed) || state == 5) && active_port != 0;
    wire cancel_ready = common_ready && state != 4;

    assign hold_tests = request_mode || hold_latched || operation_lock;
    assign menu_disable = {!check_ready, !cancel_ready, !confirm_ready, !prepare_ready};

    always @* begin
        action = 0;
        command = 0;
        command_port = 0;
        if (!reset && one_action) begin
            if (pressed[0] && check_ready) begin
                action = 1; command = 1;
            end else if (pressed[1] && prepare_ready) begin
                action = 1; command = 2; command_port = target + 1'b1;
            end else if (pressed[2] && confirm_ready) begin
                action = 1; command = 3; command_port = active_port;
            end else if (pressed[3] && cancel_ready) begin
                action = 1; command = 4;
            end
        end
    end

    always @(posedge clk) begin
        // Consume edges even while disconnected/draining. A held OSD control
        // must never turn into a delayed flash command when the helper appears.
        old_actions <= actions;
        if (reset) begin
            hold_latched <= 0;
            operation_lock <= 0;
            pending_seen <= 0;
        end else begin
            if (request_mode) hold_latched <= 1;
            else if (!operation_lock && !pending && !action) hold_latched <= 0;

            if (action && (command == 2 || command == 3 || command == 4)) begin
                operation_lock <= 1;
                pending_seen <= 0;
            end else if (operation_lock) begin
                if (pending) pending_seen <= 1;
                // Require a real command acknowledgement before considering
                // a terminal state. The preceding IDLE status is insufficient.
                if (pending_seen && !pending && linked && terminal_state) begin
                    operation_lock <= 0;
                    pending_seen <= 0;
                end
            end
        end
    end
endmodule
