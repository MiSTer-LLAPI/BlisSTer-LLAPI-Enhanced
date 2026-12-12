// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module performance_tb;
    reg clk=0; always #5 clk=~clk;
    reg reset=1,clear_stats=0,enable=1,valid=1,update=0,type_changed=0;
    wire ready;
    wire [31:0] timestamp_us;
    wire [31:0] minimum_us,average_us,maximum_us,jitter_us;
    llapi_lab_performance #(.CLK_HZ(1000000),.MAX_GAP_US(100)) dut(.*);
    task pulse(input integer gap);
        begin repeat(gap-1) @(negedge clk); update=1;
            @(negedge clk); update=0; end
    endtask
    task check_window(input integer lo,avg,hi,jit);
        begin
            if(!ready || minimum_us!==lo || average_us!==avg ||
               maximum_us!==hi || jitter_us!==jit)
                $fatal(1,"window: %b %d %d %d %d",ready,minimum_us,average_us,maximum_us,jitter_us);
        end
    endtask
    task check_empty;
        begin if(ready || minimum_us || average_us || maximum_us || jitter_us)
            $fatal(1,"stale statistics"); end
    endtask
    integer i;
    initial begin
        repeat(3) @(negedge clk); reset=0;
        pulse(1);
        for(i=0;i<15;i=i+1) pulse(i%2==0?10:20);
        check_empty(); pulse(20); check_window(10,15,20,10);
        for(i=0;i<16;i=i+1) pulse(5);
        check_window(5,5,5,0);
        clear_stats=1; @(negedge clk); clear_stats=0; check_empty();
        pulse(5); for(i=0;i<16;i=i+1) pulse(10); check_window(10,10,10,0);
        valid=0; @(negedge clk); valid=1; check_empty();
        pulse(1); for(i=0;i<16;i=i+1) pulse(7); check_window(7,7,7,0);
        type_changed=1; @(negedge clk); type_changed=0; check_empty();
        pulse(1); for(i=0;i<16;i=i+1) pulse(9); check_window(9,9,9,0);
        repeat(101) @(negedge clk); check_empty();
        pulse(1); for(i=0;i<16;i=i+1) pulse(8); check_window(8,8,8,0);
        enable=0; @(negedge clk); check_empty();
        $display("PASS performance: 16 intervals, min/mean/max/spread, clear, validity, type, idle, disable");
        $finish;
    end
endmodule
