// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module usb_rumble_tb;
    reg clk=0;
    always #5 clk=~clk;
    reg reset=1,enabled=0,clear_stats=0,test_request=0,stop_request=0;
    reg [7:0] large_level=8'ha5,small_level=8'h36;
    wire [15:0] rumble;
    wire busy;
    wire [3:0] result;
    wire [2:0] request_count;
    llapi_usb_rumble_test #(.CLK_HZ(1000),.HOST_TEST_MS(5),.COUNT_WIDTH(3)) dut (.*);
    task automatic step;
        @(posedge clk);#1;
        if((^{rumble,busy,result,request_count})===1'bx)$fatal(1,"USB rumble unknown output");
    endtask
    task automatic press_test;
        test_request=1;step();test_request=0;
    endtask
    initial begin
        step();reset=0;enabled=1;repeat(10)step();
        if(rumble || busy || request_count)$fatal(1,"USB rumble started automatically");
        press_test();
        if(rumble!==16'ha536 || !busy || request_count!=1 || result!=1)$fatal(1,"motor byte order/request start");
        large_level=8'hff;small_level=0;step();
        if(rumble!==16'ha536)$fatal(1,"live UI changed accepted rumble levels");
        press_test(); // already active: ignored and cannot extend the window
        repeat(2)step();
        if(!busy || rumble!==16'ha536 || request_count!=1)$fatal(1,"rumble duration shortened/retriggered");
        step();if(busy || rumble || result!=2)$fatal(1,"5 ms request window exceeded");
        repeat(12)step();if(busy || rumble || request_count!=1)$fatal(1,"automatic rumble replay");

        press_test();stop_request=1;#1;
        if(rumble)$fatal(1,"Stop did not zero request immediately");
        step();press_test();repeat(8)step();
        if(busy || rumble || request_count!=2)$fatal(1,"held Stop allowed another request");
        stop_request=0;step();

        press_test();enabled=0;#1;
        if(rumble || busy)$fatal(1,"source disable did not zero USB request");
        step();if(result!=4)$fatal(1,"active disable did not report aborted");
        test_request=1;step();enabled=1;repeat(10)step();
        if(rumble || busy || request_count!=3)$fatal(1,"held request replayed on source enable");
        test_request=0;step();

        test_request=1;reset=1;step();reset=0;repeat(10)step();
        if(rumble || busy || request_count)$fatal(1,"held request replayed after reset");
        test_request=0;step();
        enabled=0;press_test();if(result!=3)$fatal(1,"disabled Test not unavailable");
        enabled=1;repeat(10)step();if(busy || request_count)$fatal(1,"disabled request queued");

        // Clearing counters does not restart or extend an active request.
        press_test();clear_stats=1;step();clear_stats=0;
        if(request_count || !busy)$fatal(1,"clear disrupted active request");
        repeat(4)step();if(busy || rumble)$fatal(1,"clear extended active rumble");
        for(integer n=0;n<10;n=n+1)begin press_test();repeat(5)step();end
        if(request_count!=7)$fatal(1,"USB test request count wrapped");
        $display("PASS USB rumble: captured motor levels, bounded requests, Stop/disable/reset priority, no replay");
        $finish;
    end
    initial begin #10000;$fatal(1,"USB rumble test timed out");end
endmodule
