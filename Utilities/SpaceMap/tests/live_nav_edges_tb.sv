// SPDX-License-Identifier: GPL-3.0-or-later
`timescale 1ns/1ps
module live_nav_edges_tb;
 reg clk=0; always #5 clk=~clk;
 reg reset=1,frame=0,osd=0,valid=0,download=0;
 reg [7:0] joy=0;
 wire req,waiting,timeout; wire [7:0] cmd; wire [2:0] selected;
 live_nav dut(clk,reset,frame,osd,valid,download,joy,req,cmd,selected,waiting,timeout);
 integer pulses=0, boundaries=0, i;
 task cycle; begin @(posedge clk); #1; if(req) pulses=pulses+1; end endtask
 task boundary; begin frame=1;cycle;frame=0;cycle;boundaries=boundaries+1;end endtask
 task quiet(input [7:0] k); begin joy=k;cycle;if(req)$fatal(1,"unexpected request %h",cmd);end endtask
 task release_key; begin quiet(0);end endtask
 task press(input [7:0] k,input [7:0] expected); begin
  joy=k;cycle;if(!req||cmd!==expected||!waiting||timeout)$fatal(1,"request %h expected %h",cmd,expected);
  cycle;if(req)$fatal(1,"request not a single-cycle pulse");
 end endtask
 task response; begin download=1;cycle;download=0;cycle;if(!waiting)$fatal(1,"early response");
  boundary;if(waiting||selected!=0||timeout)$fatal(1,"frame response");end endtask
 initial begin
  cycle;reset=0;repeat(10)cycle;if(req||waiting)$fatal(1,"boot before frame");
  boundary;if(pulses!=1||cmd!=8'h80||!waiting)$fatal(1,"boot");
  valid=1;response;
  // Held OSD keys must not replay when the menu closes.
  osd=1;quiet(16);osd=0;repeat(10)cycle;
  if(waiting||pulses!=1)$fatal(1,"OSD key replay");release_key;
  quiet(12);if(selected!=0)$fatal(1,"opposite selection");release_key;
  quiet(48);if(waiting)$fatal(1,"opposite enter/back");release_key;
  quiet(192);if(waiting)$fatal(1,"opposite page keys");release_key;
  for(i=0;i<18;i=i+1)begin
   quiet(4);repeat(4)cycle;
   if(selected!=(i+1)%6)$fatal(1,"held down or wrap");release_key;
  end
  for(i=0;i<18;i=i+1)begin
   quiet(8);repeat(4)cycle;
   if(selected!=(17-i)%6)$fatal(1,"held up or wrap");release_key;
  end
  quiet(4);release_key;
  press(16,8'h91);
  repeat(299)begin boundary;if(!waiting||timeout)$fatal(1,"early timeout");end
  boundary;if(waiting||!timeout)$fatal(1,"missing exact 300-frame timeout");
  repeat(10)cycle;if(pulses!=2||waiting)$fatal(1,"held key retried");
  release_key;
  press(16,8'h91);release_key;
  repeat(299)boundary;download=1;cycle;
  repeat(350)begin boundary;if(!waiting||timeout)$fatal(1,"timed out during download");end
  download=0;cycle;if(!waiting)$fatal(1,"response before frame");
  boundary;if(waiting||selected!=0||timeout)$fatal(1,"long response");
  press(64,8'h83);response;
  // The key remains held across response; no second page request.
  repeat(4)boundary;if(pulses!=4||waiting)$fatal(1,"held page replay");release_key;
  valid=0;quiet(16);release_key;quiet(64);release_key;quiet(128);release_key;
  press(32,8'h80);release_key;
  reset=1;cycle;reset=0;if(waiting||timeout||selected!=0||req)$fatal(1,"reset waiting");
  boundary;if(pulses!=6||cmd!=8'h80||!waiting)$fatal(1,"reset boot");
  valid=1;response;
  $display("PASS live nav edges: %0d single-cycle requests, %0d frame boundaries, 36 selection steps, exact timeout, held keys, OSD and reset",pulses,boundaries);$finish;
 end
 initial begin #2000000;$fatal(1,"watchdog");end
endmodule
