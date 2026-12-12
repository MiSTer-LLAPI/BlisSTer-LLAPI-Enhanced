// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module repeat_tb;
    reg clk=0; always #5 clk=~clk;
    reg reset=1,clear_stats=0,enable=1,valid=1,update=0,type_changed=0;
    reg [31:0] timestamp_us=0,buttons=0;
    reg [4:0] button_index=0;
    wire ready,regular;
    wire [31:0] period_us;
    wire [7:0] rate_hz;
    llapi_lab_repeat dut(.*);
    task report(input integer time_us,input integer bits);
        begin timestamp_us=time_us; buttons=bits; update=1;
            @(negedge clk); update=0; end
    endtask
    task edge_at(input integer time_us);
        begin report(time_us-1,0); report(time_us,1); end
    endtask
    integer i;
    initial begin
        repeat(3) @(negedge clk); reset=0;
        report(0,1); report(100,0);
        for(i=0;i<5;i=i+1) edge_at(10000+i*50000);
        repeat(110) @(negedge clk);
        if(!ready || !regular || rate_hz!=20 || period_us!=50000) $fatal(1,"20Hz");
        timestamp_us=710001; @(negedge clk);
        if(ready || rate_hz!=0) $fatal(1,"stale timeout");
        for(i=0;i<5;i=i+1) edge_at(800000+i*20000+(i%2)*5000);
        repeat(110) @(negedge clk);
        if(!ready || regular || rate_hz!=50 || period_us!=20000) $fatal(1,"irregular");
        button_index=1; @(negedge clk); if(ready) $fatal(1,"button change");
        button_index=0; @(negedge clk);
        report(900000,0); for(i=0;i<5;i=i+1) edge_at(910000+i*100000);
        repeat(110) @(negedge clk);
        if(!ready || !regular || rate_hz!=10) $fatal(1,"10Hz");
        valid=0; @(negedge clk); if(ready || period_us) $fatal(1,"invalid");
        $display("PASS repeat: raw edges, 20/50/10Hz, irregular, expiry, button/validity reset");
        $finish;
    end
endmodule
