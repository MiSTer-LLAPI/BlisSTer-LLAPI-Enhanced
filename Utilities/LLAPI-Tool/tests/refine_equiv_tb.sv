`timescale 1ns/1ps
module refine_equiv_tb;
reg clk=0; always #5 clk=~clk;
reg reset=1,clear_stats=0,enable=1,valid=1,update=0,type_changed=0;
reg pause=0,start=0; reg [8:0] config_tag=0;
reg [7:0] raw_x=128,raw_y=128;
wire [31:0] t0,t1,mi0,mi1,av0,av1,ma0,ma1,ji0,ji1;
wire r0,r1;
llapi_lab_performance #(.CLK_HZ(1000000),.MAX_GAP_US(100)) a
(.clk(clk),.reset(reset),.clear_stats(clear_stats),.enable(enable),.valid(valid),.update(update),.type_changed(type_changed),
.timestamp_us(t0),.ready(r0),.minimum_us(mi0),.average_us(av0),.maximum_us(ma0),.jitter_us(ji0));
llapi_lab_performance_ref #(.CLK_HZ(1000000),.MAX_GAP_US(100)) b
(.clk(clk),.reset(reset),.clear_stats(clear_stats),.enable(enable),.valid(valid),.update(update),.type_changed(type_changed),
.timestamp_us(t1),.ready(r1),.minimum_us(mi1),.average_us(av1),.maximum_us(ma1),.jitter_us(ji1));
wire [1:0] s0,s1;
wire [7:0] dx0,dx1,dy0,dy1,sec0,sec1;
wire [15:0] lo0,lo1,hi0,hi1;
llapi_lab_stick #(.CLK_HZ(1000),.CENTER_SAMPLES(4)) c
(.clk(clk),.reset(reset),.enable(enable),.valid(valid),.pause(pause),.type_changed(type_changed),.start(start),.config_tag(config_tag),
.raw_x(raw_x),.raw_y(raw_y),.state(s0),.center_dx(dx0),.center_dy(dy0),.sectors(sec0),.min_radius_sq(lo0),.max_radius_sq(hi0));
llapi_lab_stick_ref #(.CLK_HZ(1000),.CENTER_SAMPLES(4)) d
(.clk(clk),.reset(reset),.enable(enable),.valid(valid),.pause(pause),.type_changed(type_changed),.start(start),.config_tag(config_tag),
.raw_x(raw_x),.raw_y(raw_y),.state(s1),.center_dx(dx1),.center_dy(dy1),.sectors(sec1),.min_radius_sq(lo1),.max_radius_sq(hi1));
integer checks=0,ready_cycles=0,all_sectors_cycles=0,i,j;
task step;
begin
  @(negedge clk);
  if ({t0,r0,mi0,av0,ma0,ji0} !== {t1,r1,mi1,av1,ma1,ji1}) $fatal(1,"timing equivalence at %d",checks);
  if ({s0,dx0,dy0,sec0,lo0,hi0} !== {s1,dx1,dy1,sec1,lo1,hi1}) $fatal(1,"stick equivalence at %d",checks);
  checks=checks+1;
  if(r0) ready_cycles=ready_cycles+1;
  if(sec0==8'hff) all_sectors_cycles=all_sectors_cycles+1;
end endtask
reg [31:0] rng=32'h5b1c9a63;
initial begin
  repeat(4)step();
  reset=0;start=1;step();start=0;
  repeat(4)step();
  for(i=0;i<65536;i=i+1)begin
    raw_x=i[7:0];raw_y=i[15:8];update=i%7==0;step();
  end
  for(i=0;i<25000;i=i+1)begin
    rng=rng^(rng<<13);rng=rng^(rng>>17);rng=rng^(rng<<5);
    raw_x=rng[7:0];raw_y=rng[15:8];update=rng[18:16]==0;
    valid=(i%1000!=900);enable=(i%1300!=1000);
    pause=(i%1000>=700 && i%1000<710);
    type_changed=(i%5000==2300);clear_stats=(i%800==600);
    start=(i%1000==0);if(i%4000==100)config_tag=config_tag+1'b1;
    step();
  end
  reset=1;step();reset=0;clear_stats=0;valid=1;enable=1;type_changed=0;pause=0;start=0;
  // Wrap the identical internal timestamps and test exact accepted bound.
  a.timestamp=32'hfffffff0;b.timestamp=32'hfffffff0;step();
  update=1;step();update=0;
  for(j=0;j<16;j=j+1)begin repeat(99)step();update=1;step();update=0;end
  if(!r0 || mi0!=100 || av0!=100 || ma0!=100 || ji0!=0) $fatal(1,"inclusive bound");
  repeat(101)step();if(r0)$fatal(1,"stale bound");
  if(ready_cycles==0 || all_sectors_cycles==0)$fatal(1,"insufficient coverage");
  $display("PASS equivalence: %d cycles; %d timing-ready; %d complete sector coverage",checks,ready_cycles,all_sectors_cycles);
  $finish;
end
endmodule
