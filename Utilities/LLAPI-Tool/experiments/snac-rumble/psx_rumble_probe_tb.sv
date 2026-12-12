// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module psx_rumble_probe_tb;
reg clk=0;always #5 clk=~clk;
reg reset=1,owned=1,session_ok=1,opt_in=0,request=0,stop=0,quiesce=0;
reg [7:0] native_id=8'h73,large_level=8'h80;reg small_on=1;
wire cmd_valid;reg cmd_ready=0;
wire [71:0] tx;reg reply_done=0,reply_ok=1;
reg [4:0] reply_length=9;reg [71:0] rx=0;
wire [3:0] state;wire failed,stop_verified,motor_possible,handoff_ok;
psx_rumble_probe #(.CLK_HZ(1000),.TEST_MS(18),.POLL_MS(2),.FRAME_TIMEOUT_MS(6)) dut(.*);
localparam [71:0] ANALOG=72'h80808080ffff5a73ff;
localparam [71:0] CONFIG=72'h0000000000005af3ff;
localparam [71:0] TYPE=72'h0001020102015af3ff;
localparam [71:0] ACT0=72'h0a00020100005af3ff;
localparam [71:0] ACT1=72'h1401010100005af3ff;
localparam [71:0] MAPPED=72'hffffffff01005af3ff;
localparam [71:0] ENTER=72'h000000000001004301;
localparam [71:0] MAP=72'hffffffff0100004d01;
localparam [71:0] ZERO=72'h000000000000004201;
localparam [71:0] ON=72'h000000008001004201;
integer frames=0,nonzero=0;
task tick;begin @(negedge clk);end endtask
task clear;
begin reset=1;tick();reset=0;opt_in=1;owned=1;session_ok=1;native_id=8'h73;request=0;stop=0;quiesce=0;cmd_ready=0;reply_done=0;reply_ok=1;reply_length=9;tick();end endtask
task start;
begin request=1;tick();request=0;tick();end endtask
task send(input [71:0] expect_tx);
integer n;begin
n=0;while(!cmd_valid && n<100)begin tick();n=n+1;end
if(!cmd_valid || tx!==expect_tx)$fatal(1,"state %d tx=%h expected=%h",state,tx,expect_tx);
if(tx[15:8]==8'h42 && tx[39:24]!=0)nonzero=nonzero+1;
frames=frames+1;cmd_ready=1;tick();cmd_ready=0;
if(cmd_valid)$fatal(1,"overlap");
end endtask
task answer(input [71:0] value);
begin rx=value;reply_done=1;tick();reply_done=0;end endtask
task exchange(input [71:0] command,input [71:0] reply);
begin send(command);answer(reply);end endtask
task negotiate;
begin
exchange(72'h000000000001004301,ANALOG);
exchange(72'h000000000000004501,TYPE);
exchange(72'h000000000000004601,ACT0);
exchange(72'h000000000001004601,ACT1);
exchange(MAP,CONFIG);
exchange(MAP,MAPPED);
exchange(72'h000000000000004301,CONFIG);
exchange(ZERO,ANALOG);
end endtask
integer old_nonzero,i;
initial begin
clear();opt_in=0;start();if(cmd_valid || state!=0)$fatal(1,"opt-in");
opt_in=1;native_id=8'h41;start();if(cmd_valid || !failed)$fatal(1,"digital");
clear();start();negotiate();if(!stop_verified || motor_possible)$fatal(1,"prezero");
exchange(ON,ANALOG);if(!motor_possible || handoff_ok)$fatal(1,"motor state");
stop=1;tick();exchange(ZERO,ANALOG);if(!handoff_ok || !stop_verified || motor_possible)$fatal(1,"stop");
clear();start();negotiate();exchange(ON,ANALOG);
for(i=0;i<30 && state!=0;i=i+1)begin
 if(cmd_valid)begin
   if(state==9)exchange(ON,ANALOG);else if(state==10)exchange(ZERO,ANALOG);else $fatal(1,"unexpected state");
 end else tick();
end
if(!handoff_ok || !stop_verified)$fatal(1,"duration");
clear();start();exchange(72'h000000000001004301,ANALOG);
exchange(72'h000000000000004501,TYPE);
exchange(72'h000000000000004601,ACT0);
exchange(72'h000000000001004601,ACT1);
exchange(MAP,CONFIG);old_nonzero=nonzero;
exchange(MAP,CONFIG); // wrong returned old map
exchange(72'h000000000000004301,CONFIG);exchange(ZERO,ANALOG);
if(!failed || !handoff_ok || nonzero!=old_nonzero)$fatal(1,"unverified map");
clear();start();exchange(72'h000000000001004301,ANALOG);
quiesce=1;tick();exchange(72'h000000000000004301,CONFIG);
exchange(ZERO,ANALOG);if(!handoff_ok)$fatal(1,"cancel config");
clear();start();negotiate();send(ON);reply_ok=0;answer(ANALOG);reply_ok=1;
send(ZERO);reply_ok=0;answer(ANALOG);
if(!failed || handoff_ok || stop_verified || !motor_possible || cmd_valid)$fatal(1,"unconfirmed stop");
clear();start();negotiate();exchange(ON,ANALOG);session_ok=0;tick();session_ok=1;tick();
if(handoff_ok || cmd_valid || !failed || !motor_possible)$fatal(1,"session lost");
clear();start();send(72'h000000000001004301);repeat(10)tick();
if(!failed || cmd_valid || handoff_ok)$fatal(1,"missing completion");
// A short or corrupt configuration response cannot activate motors.
clear();start();exchange(ENTER,ANALOG);
send(72'h000000000000004501);reply_length=8;answer(TYPE);reply_length=9;
old_nonzero=nonzero;exchange(72'h000000000000004301,CONFIG);exchange(ZERO,ANALOG);
if(!failed || !handoff_ok || nonzero!=old_nonzero)$fatal(1,"truncated type");
clear();start();exchange(ENTER,ANALOG);exchange(72'h000000000000004501,TYPE);
exchange(72'h000000000000004601,CONFIG);
old_nonzero=nonzero;exchange(72'h000000000000004301,CONFIG);exchange(ZERO,ANALOG);
if(!failed || !handoff_ok || nonzero!=old_nonzero)$fatal(1,"wrong actuator");
clear();start();negotiate();send(ON);
stop=1;tick();stop=0;answer(ANALOG); // stop while transaction is in flight
exchange(ZERO,ANALOG);if(!handoff_ok || !stop_verified)$fatal(1,"inflight stop");
clear();start();negotiate();exchange(ON,ANALOG);
opt_in=0;tick();opt_in=1;
exchange(ZERO,ANALOG);if(!handoff_ok || !stop_verified)$fatal(1,"revoked opt-in");
clear();start(); // no transport accept
repeat(10)tick();if(!failed || handoff_ok || cmd_valid || motor_possible)$fatal(1,"ready timeout");
clear();start();negotiate();exchange(ON,ANALOG);stop=1;tick();
// The transport cannot accept the stop. This is not a verified stop.
repeat(10)tick();if(!failed || handoff_ok || !motor_possible || stop_verified)$fatal(1,"stop ready timeout");
clear();request=1;tick();tick();negotiate();exchange(ON,ANALOG);stop=1;tick();
exchange(ZERO,ANALOG);stop=0;repeat(10)tick();
if(cmd_valid || state!=0)$fatal(1,"held request rearmed");
request=0;tick();start();if(state!=1)$fatal(1,"new explicit request did not arm");
$display("PASS PSX rumble transaction probe: %d frames, %d nonzero polls; explicit opt-in, type/actuators/map, bounded stop, invalidation",frames,nonzero);
$finish;
end
endmodule
