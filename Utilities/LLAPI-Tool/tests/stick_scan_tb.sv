// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module stick_scan_tb;
reg clk=0;always #5 clk=~clk;
reg reset=1,enable=1,valid=0,pause=0,type_changed=0,start=0;
reg [8:0] config_tag=0;
reg [7:0] raw_x=128,raw_y=128;
wire [1:0] state;
wire [7:0] center_dx,center_dy,sectors;
wire [15:0] min_radius_sq,max_radius_sq;
llapi_lab_stick #(.CLK_HZ(9000),.CENTER_SAMPLES(4)) dut(.*);
task arm;
begin start=1;@(negedge clk);start=0;end
endtask
task point(input [7:0] x,y);
begin raw_x=x;raw_y=y;repeat(9)@(negedge clk);end
endtask
initial begin
repeat(3)@(negedge clk);reset=0;
arm();repeat(4)@(negedge clk);
if(state!==1)$fatal(1,"not waiting");
valid=1;point(128,128);point(130,125);
pause=1;point(0,0);point(255,255);pause=0;
point(124,130);point(128,128);
if(state!==3 || center_dx!==4 || center_dy!==3)$fatal(1,"center %d %d %d",state,center_dx,center_dy);
point(128,128);if(sectors!==0)$fatal(1,"center sector");
point(228,128);point(198,198);point(128,228);point(58,198);
point(28,128);point(58,58);point(128,28);point(198,58);
if(sectors!==8'hff || min_radius_sq!==9800 || max_radius_sq!==10000)
$fatal(1,"sweep %h %d %d",sectors,min_radius_sq,max_radius_sq);
point(200,128);
if(max_radius_sq!==10000)$fatal(1,"peak reduced");
point(255,128);
point(218,218);
point(38,218);
point(38,38);
point(218,38);
if(min_radius_sq!==10000 || max_radius_sq!==16200)
$fatal(1,"serial lowest/second-lowest tie %d %d",min_radius_sq,max_radius_sq);
point(128,255);
point(0,128);
point(128,0);
if(min_radius_sq!==16129 || max_radius_sq!==16384)
$fatal(1,"serial reselect minimum %d %d",min_radius_sq,max_radius_sq);
if(max_radius_sq!==16384)$fatal(1,"peak not raised");
valid=0;@(negedge clk);
if(state!==0 || sectors!==0)$fatal(1,"stale after invalid");
valid=1;arm();point(128,128);config_tag=1;@(negedge clk);
if(state!==0)$fatal(1,"config invalidation");
arm();type_changed=1;@(negedge clk);
if(state!==0)$fatal(1,"type invalidation");
$display("PASS serial stick scan (minimum 9-clock sample interval): neutral drift, paused/invalid samples, all 8 sectors, peak radii, configuration and type invalidation");
$finish;
end
endmodule
