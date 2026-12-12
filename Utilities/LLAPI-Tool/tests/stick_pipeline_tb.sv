// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module stick_pipeline_tb;
parameter integer INTERVAL=16;
reg clk=0;always #5 clk=~clk;
reg reset=1,enable=1,valid=0,pause=0,type_changed=0,start=0;
reg [8:0] config_tag=0;
reg [7:0] raw_x=128,raw_y=128;
wire [1:0] state,ref_state;
wire [7:0] center_dx,center_dy,sectors,ref_dx,ref_dy,ref_sectors;
wire [15:0] min_radius_sq,max_radius_sq,ref_min,ref_max;
llapi_lab_stick #(.CLK_HZ(INTERVAL*1000),.CENTER_SAMPLES(4)) dut(.*);
// The prior implementation is retained byte-for-byte as the short-clock
// fallback (except module name); exercise its serial branch as the oracle.
llapi_lab_stick_short #(.CLK_HZ(INTERVAL*1000),.CENTER_SAMPLES(4)) reference_dut(
.clk(clk),.reset(reset),.enable(enable),.valid(valid),.pause(pause),
.type_changed(type_changed),.start(start),.config_tag(config_tag),
.raw_x(raw_x),.raw_y(raw_y),.state(ref_state),.center_dx(ref_dx),.center_dy(ref_dy),
.sectors(ref_sectors),.min_radius_sq(ref_min),.max_radius_sq(ref_max));
integer cycles=0,comparisons=0,busy_cycles=0,all_sectors_cycles=0,age=0;
integer i,j;
reg [31:0] rng=32'hc9852301;
task step;
begin
 @(negedge clk);
 cycles=cycles+1;
 if(state!==ref_state)$fatal(1,"state divergence %d",cycles);
 if(dut.pipelined.impl.phase==0)begin
   age=0;
   if({center_dx,center_dy,sectors,min_radius_sq,max_radius_sq} !==
      {ref_dx,ref_dy,ref_sectors,ref_min,ref_max})
      $fatal(1,"metrics divergence cycle %d got %h/%d/%d ref %h/%d/%d",cycles,sectors,min_radius_sq,max_radius_sq,ref_sectors,ref_min,ref_max);
   comparisons=comparisons+1;
   if(sectors==8'hff)all_sectors_cycles=all_sectors_cycles+1;
 end else begin
   busy_cycles=busy_cycles+1;age=age+1;
   if(age>11)$fatal(1,"pipeline latency exceeded 11 clocks");
   if(dut.pipelined.impl.timer==INTERVAL-1)$fatal(1,"pipeline overlaps next sample");
 end
end
endtask
task point(input [7:0] x,y);
begin raw_x=x;raw_y=y;repeat(INTERVAL)step();end endtask
task arm;
begin start=1;step();start=0;end endtask
initial begin
repeat(3)step();reset=0;arm();repeat(4)step();
valid=1;point(128,128);point(130,125);
pause=1;point(0,0);pause=0;point(124,130);point(128,128);
point(228,128);point(198,198);point(128,228);point(58,198);
point(28,128);point(58,58);point(128,28);point(198,58);
point(128,128);
if(sectors!==8'hff || min_radius_sq!==9800 || max_radius_sq!==10000)
$fatal(1,"directed sweep");
if(INTERVAL==16)begin
 // Exhaust all raw values at the original sample cadence. Immediately
 // change both axes after the sample edge to expose live-input leakage.
 for(i=0;i<65536;i=i+1)begin
   while(reference_dut.timer!=INTERVAL-1)step();
   raw_x=i[7:0];raw_y=i[15:8];step();
   raw_x=~i[7:0];raw_y=~i[15:8];
 end
 repeat(INTERVAL)step();
 // Exercise arbitrary-cycle cancellation, pause, rearm, config and type
 // changes while pipeline stages are active, not just between samples.
 for(i=0;i<100000;i=i+1)begin
   rng=rng^(rng<<13);rng=rng^(rng>>17);rng=rng^(rng<<5);
   raw_x=rng[7:0];raw_y=rng[15:8];
   start=i%371==0;pause=i%313>=305;valid=i%401!=387;
   enable=i%701!=655;type_changed=i%971==801;reset=i%1237==879;
   if(i%457==311)config_tag=config_tag+1'b1;
   step();
 end
end
reset=1;step();reset=0;
if(busy_cycles==0 || all_sectors_cycles==0 || comparisons==0)$fatal(1,"coverage");
$display("PASS pipelined stick interval=%d: %d cycles, %d settled comparisons, %d busy cycles, %d complete sector comparisons",INTERVAL,cycles,comparisons,busy_cycles,all_sectors_cycles);
$finish;
end
endmodule
