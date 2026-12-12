// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module smart_map_tb;
reg clk=0;always #5 clk=~clk;
reg reset=1,enable=1,valid=1,update=0,type_changed=0,start=0;
reg [5:0] profile=3;
reg [31:0] buttons=0;
wire [2:0] state;
llapi_lab_smart_map dut(.*);
task arm;
begin start=1;@(negedge clk);start=0;@(negedge clk);end
endtask
task report(input [31:0] value);
begin buttons=value;update=1;@(negedge clk);update=0;@(negedge clk);end
endtask
task expect_state(input [2:0] value);
begin if(state!==value)$fatal(1,"state %d expected %d",state,value);end
endtask
task scenario(input [5:0] p,input [31:0] a,b);
begin
profile=p;@(negedge clk);arm();expect_state(1);
report(a);expect_state(1);report(0);expect_state(2);
report(a);expect_state(3);report(a);expect_state(3);report(0);expect_state(4);
arm();report(0);report(b);report(b);report(0);expect_state(5);
arm();report(0);report(a|b);expect_state(6);
arm();report(0);report(a);report(0);expect_state(6);
end
endtask
initial begin
repeat(3)@(negedge clk);reset=0;
scenario(2,32'h02,32'h01);
scenario(3,32'h08,32'h04);
scenario(5,32'h80,32'h40);
scenario(6,32'h80,32'h40);
scenario(15,32'h08,32'h80);
scenario(32,32'h10,32'h20);
profile=13;@(negedge clk);arm();expect_state(7);
profile=3;@(negedge clk);arm();report(0);report(8);report(8);
valid=0;@(negedge clk);valid=1;report(0);expect_state(0);
arm();report(0);type_changed=1;@(negedge clk);type_changed=0;expect_state(0);
arm();report(0);enable=0;@(negedge clk);enable=1;expect_state(0);
$display("PASS smart mapping: six documented profiles, both references, neutral/hold/release, reject chord/short press, invalidation");
$finish;
end
endmodule
