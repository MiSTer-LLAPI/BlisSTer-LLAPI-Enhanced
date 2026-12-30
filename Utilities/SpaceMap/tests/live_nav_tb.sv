`timescale 1ns/1ps
module live_nav_tb;
 reg clk=0;always #5 clk=~clk;
 reg reset=1,frame=0,osd=0,valid=0,download=0;
 reg [7:0] joy=0;
 wire req,waiting,timeout;wire [7:0] cmd;wire [2:0] selected;
 live_nav dut(clk,reset,frame,osd,valid,download,joy,req,cmd,selected,waiting,timeout);
 task cycle; begin @(posedge clk);#1;end endtask
 task boundary;begin frame=1;cycle;frame=0;cycle;end endtask
 task key(input [7:0] k);begin joy=k;cycle;joy=0;cycle;end endtask
 task checkreq(input [7:0] k,input [7:0] expected);begin joy=k;cycle;if(!req||cmd!=expected||!waiting)$fatal(1,"request %h expected %h",cmd,expected);joy=0;cycle;end endtask
 task response;begin download=1;cycle;download=0;boundary;if(waiting||selected!=0)$fatal(1,"response state");end endtask
 initial begin
  cycle;reset=0;frame=1;cycle;if(!req||cmd!=8'h80||!waiting)$fatal(1,"boot request");frame=0;cycle;
  valid=1;response;key(4);if(selected!=1)$fatal(1,"down");key(8);key(8);if(selected!=5)$fatal(1,"wrap");
  checkreq(16,8'h95);key(4);if(selected!=5)$fatal(1,"selection moved while waiting");response;
  checkreq(32,8'h81);response;checkreq(64,8'h83);response;checkreq(128,8'h84);response;
  osd=1;key(16);if(waiting)$fatal(1,"OSD intercepted");osd=0;
  checkreq(16,8'h90);repeat(301)boundary;if(waiting||!timeout)$fatal(1,"timeout missing");
  checkreq(32,8'h81);response;
  $display("PASS live request lifecycle, selection wrap, OSD, timeout and retry");$finish;
 end
endmodule
