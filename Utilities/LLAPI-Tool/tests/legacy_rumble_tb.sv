// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module legacy_rumble_tb;
    reg clk = 0;
    always #10 clk = ~clk;
    reg reset = 1, enabled = 1, snapshot_valid = 1, type_changed = 0;
    reg test_request = 0, stop_request = 0;
    wire rumble_gate, busy;
    wire [3:0] result;
    llapi_legacy_rumble_test #(.CLK_HZ(1000), .HOST_TEST_MS(8)) dut (.*);
    task automatic ticks(input integer n);
        repeat(n) @(negedge clk);
    endtask
    task automatic press_test;
        begin test_request=1; ticks(1); test_request=0; end
    endtask
    initial begin
        ticks(2); reset=0; ticks(20);
        if (rumble_gate || busy || result != 0) $fatal(1,"automatic legacy rumble");
        press_test();
        if (!rumble_gate || !busy || result != 1) $fatal(1,"legacy request absent");
        ticks(2); press_test(); ticks(6);
        if (rumble_gate || busy || result != 2) $fatal(1,"legacy gate was not bounded");
        press_test(); stop_request=1; #1;
        if (rumble_gate) $fatal(1,"same-cycle Stop did not close gate");
        ticks(1); stop_request=0;
        if (busy || result != 2) $fatal(1,"legacy Stop incomplete");
        press_test(); snapshot_valid=0; ticks(1); snapshot_valid=1; ticks(12);
        if (rumble_gate || busy || result != 4) $fatal(1,"legacy reconnect replay");
        press_test(); type_changed=1; ticks(1); type_changed=0; ticks(12);
        if (rumble_gate || busy || result != 4) $fatal(1,"legacy type-change replay");
        enabled=0; press_test(); ticks(2);
        if (rumble_gate || busy || result != 3) $fatal(1,"disabled legacy accepted test");
        enabled=1; test_request=1; reset=1; ticks(2); reset=0; ticks(12);
        if (rumble_gate || busy || result != 0) $fatal(1,"held legacy request after reset");
        test_request=0;ticks(1);stop_request=1;ticks(1);press_test();ticks(2);
        if(rumble_gate || busy)$fatal(1,"held legacy Stop allowed another test");
        $display("PASS legacy rumble: explicit finite request gate, immediate stop, cancellation, no replay");
        $finish;
    end
    initial begin #20000; $fatal(1,"legacy rumble testbench timeout"); end
endmodule
