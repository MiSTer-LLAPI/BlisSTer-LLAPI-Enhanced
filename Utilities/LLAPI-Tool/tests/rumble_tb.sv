// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module rumble_tb;
    reg clk = 0;
    always #10 clk = ~clk;
    reg reset = 1, allow_start = 1, transport_enabled = 1;
    reg snapshot_valid = 1, type_changed = 0;
    reg test_request = 0, stop_request = 0;
    reg [7:0] duration_raw = 8'h25, level_raw = 8'ha7;
    reg cmd_ready = 0, cmd_done = 0;
    reg [7:0] cmd_error = 0;
    wire cmd_valid, busy, test_active, stop_pending;
    wire [7:0] cmd_opcode, last_error;
    wire [15:0] cmd_payload;
    wire [3:0] result;

    // One simulated clock represents one millisecond to exercise bounds
    // without replacing the state machine or forcing its internal registers.
    llapi_rumble_test #(.CLK_HZ(1000), .HOST_TEST_MS(8),
        .COMMAND_TIMEOUT_MS(20)) dut (.*);

    integer accepted = 0;
    always @(posedge clk) if (cmd_valid && cmd_ready) accepted <= accepted + 1;

    task automatic ticks(input integer n);
        repeat (n) @(negedge clk);
    endtask

    task automatic fresh;
        begin
            reset = 1;
            test_request = 0; stop_request = 0;
            allow_start = 1; transport_enabled = 1;
            snapshot_valid = 1; type_changed = 0;
            cmd_ready = 0; cmd_done = 0; cmd_error = 0;
            duration_raw = 8'h25; level_raw = 8'ha7;
            ticks(2); reset = 0; ticks(1);
            if (busy || cmd_valid || test_active || stop_pending || result != 0)
                $fatal(1, "reset did not produce idle state");
        end
    endtask

    task automatic press_test;
        begin test_request = 1; ticks(1); test_request = 0; end
    endtask
    task automatic press_stop;
        begin stop_request = 1; ticks(1); stop_request = 0; end
    endtask

    task automatic take(input [7:0] opcode, input [15:0] payload);
        integer limit;
        begin
            limit = 0;
            while (!cmd_valid && limit < 25) begin ticks(1); limit = limit + 1; end
            if (!cmd_valid || cmd_opcode !== opcode || cmd_payload !== payload)
                $fatal(1, "expected command %h/%h, got valid=%b %h/%h result=%d",
                    opcode, payload, cmd_valid, cmd_opcode, cmd_payload, result);
            cmd_ready = 1; ticks(1); cmd_ready = 0;
            if (cmd_valid) $fatal(1, "descriptor repeated while in flight");
        end
    endtask

    task automatic complete(input [7:0] error);
        begin
            cmd_error = error; cmd_done = 1; ticks(1);
            cmd_done = 0; cmd_error = 0;
        end
    endtask

    task automatic finish_stops(input [15:0] payload);
        begin
            take(8'h12,payload); complete(0);
            take(8'h18,payload); complete(0); ticks(1);
            if (busy || cmd_valid || test_active || stop_pending || result != 2)
                $fatal(1, "stop sequence did not finish as writes-sent");
        end
    endtask

    integer before_count;
    initial begin
        fresh();
        // Defaults cannot actuate a motor. A request is always required.
        ticks(30);
        if (accepted != 0 || busy || cmd_valid) $fatal(1,"automatic start");

        // Backpressure keeps an atomic descriptor despite live UI changes.
        press_test();
        duration_raw = 8'h11; level_raw = 8'h22;
        repeat (4) begin
            if (!cmd_valid || cmd_opcode !== 8'h1c || cmd_payload !== 16'ha725)
                $fatal(1,"request changed under backpressure");
            ticks(1);
        end
        take(8'h1c,16'ha725); complete(0);
        take(8'h11,16'ha725); complete(0);
        if (!test_active) $fatal(1,"successful start not tracked");
        // Further test edges cannot append another start or replace params.
        press_test();
        finish_stops(16'ha725);
        if (accepted != 4) $fatal(1,"unexpected normal command count %d",accepted);

        // Stop while an atomic parameter request is accepted must wait for
        // completion and suppress the start command that would follow it.
        fresh(); press_test(); take(8'h1c,16'ha725);
        press_stop(); ticks(2);
        if (cmd_valid || !stop_pending) $fatal(1,"accepted write interrupted");
        complete(0); finish_stops(16'ha725);

        // Stop wins even if a not-yet-accepted descriptor and READY coincide.
        fresh(); press_test();
        cmd_ready = 1; stop_request = 1; #1;
        if (cmd_valid) $fatal(1,"same-cycle Stop did not suppress parameter write");
        ticks(1); cmd_ready = 0; stop_request = 0;
        finish_stops(16'ha725);

        // A planned disable retains transport for explicit cleanup.
        fresh(); press_test(); take(8'h1c,16'ha725); complete(0);
        take(8'h11,16'ha725); complete(0);
        allow_start = 0;
        finish_stops(16'ha725);

        // Interrupted payloads must never be automatically replayed.
        fresh(); press_test(); take(8'h1c,16'ha725);
        snapshot_valid = 0; ticks(1);
        if (result != 4 || busy || cmd_valid) $fatal(1,"link-loss cancel failed");
        snapshot_valid = 1; complete(0); ticks(30);
        if (busy || cmd_valid) $fatal(1,"reconnect replayed an old effect");

        fresh(); press_test(); take(8'h1c,16'ha725);
        type_changed = 1; ticks(1); type_changed = 0;
        complete(0); ticks(25);
        if (result != 4 || busy || cmd_valid) $fatal(1,"type-swap cancel failed");

        // Each documented driver/adapter error terminates the operation.
        for (integer n=0;n<6;n=n+1) begin
            fresh(); press_test(); take(8'h1c,16'ha725);
            case(n)
                0: complete(8'he0);
                1: complete(8'he1);
                2: complete(8'he2);
                3: complete(8'hf1);
                4: complete(8'hfe);
                5: complete(8'hff);
            endcase
            before_count = accepted;
            ticks(25);
            if (busy || cmd_valid || result != 5 || last_error == 0 || accepted != before_count)
                $fatal(1,"failed write retried/recovered speculatively");
        end

        // Missing READY and missing DONE both have host deadlines.
        fresh(); press_test(); ticks(25);
        if (busy || cmd_valid || result != 6) $fatal(1,"command-slot timeout absent");
        fresh(); press_test(); take(8'h1c,16'ha725); ticks(25);
        if (busy || cmd_valid || result != 6) $fatal(1,"command-completion timeout absent");

        // Legacy/unavailable requests cannot emit bytes.
        fresh(); allow_start = 0; press_test(); ticks(2);
        if (busy || cmd_valid || result != 3) $fatal(1,"disallowed test was accepted");
        fresh(); transport_enabled = 0; press_test(); ticks(2);
        if (busy || cmd_valid || result != 3) $fatal(1,"disabled transport test accepted");

        // Holding the request across a reset must require a release/new edge.
        fresh(); test_request = 1; reset = 1; ticks(2); reset = 0; ticks(25);
        if (busy || cmd_valid || result != 0) $fatal(1,"held request fired after reset");
        test_request = 0; ticks(1); press_stop(); finish_stops(16'd0);

        // A held Stop level also excludes a subsequent Test edge; this covers
        // an OSD trigger or quiesce request that remains asserted for a while.
        fresh(); stop_request=1;
        finish_stops(16'd0);
        before_count=accepted; press_test();ticks(25);
        if(busy || cmd_valid || accepted!=before_count)
            $fatal(1,"held Stop allowed another test");
        stop_request=0;

        $display("PASS rumble: explicit start, parameter capture, bounded effect, stop priority, errors, cancellation, no replay");
        $finish;
    end

    initial begin #200000; $fatal(1,"rumble testbench timeout"); end
endmodule
