// SPDX-License-Identifier: GPL-3.0-or-later
`timescale 1ns/1ps
module protocol_atomic_tb;
 reg clk=0; always #5 clk=~clk;
 reg reset=1,frame=0,download=0,wr=0,osd=0;
 reg [26:0] addr=0; reg [7:0] data=0; reg [9:0] rd=0;
 reg [3:0] direction=0;
 wire [7:0] q; wire valid,failed,busy,legacy;
 wire [2:0] scope,scopes; wire [1:0] view;
 space_report dut(.clk(clk),.reset(reset),.frame_start(frame),.download(download),.wr(wr),.addr(addr),.data(data),.rd_addr(rd),.direction(direction),.osd(osd),.rd_data(q),.valid(valid),.failed(failed),.busy(busy),.scope(scope),.view(view),.scopes(scopes),.legacy(legacy));
 integer checked=0;
 task tick; begin @(posedge clk); #1; end endtask
 task boundary; begin frame=1;tick;frame=0;tick; end endtask
 task key(input [3:0] k); begin direction=k;tick;direction=0;tick;boundary; end endtask
 function [7:0] cell_value(input integer page,input integer idx,input integer salt);
 begin cell_value=32+((page*11+idx*7+salt)%95);end
 endfunction
 task page(input integer p,input integer salt);
 integer i;
 begin
  for(i=0;i<960;i=i+1)begin
   rd=i;tick;
   if(q!==cell_value(p,i,salt))$fatal(1,"page=%0d cell=%0d actual=%h expected=%h",p,i,q,cell_value(p,i,salt));
   checked=checked+1;
  end
  rd=0;tick;
 end endtask
 // fault: 0 good, 1 magic, 2 checksum, 3 truncated, 4 trailing,
 // 5 duplicate address, 6 skipped address, 7 illegal cell, 8 zero scopes,
 // 9 eight scopes, 10 high address alias. All writes happen after download rises.
 task send(input integer n,input integer salt,input integer fault,input integer guard_old,input integer gpage,input integer gsalt);
 integer j,last,s,stop_at; reg [7:0] b;
 begin
  last=n==0?964:5+n*2880; s=n; stop_at=last+2+(fault==4)-(fault==3);
  download=1;tick;
  for(j=0;j<stop_at;j=j+1)begin
   if(j==0)b="S";else if(j==1)b="P";else if(j==2)b="M";else if(j==3)b=n==0?"1":"2";
   else if(n!=0 && j==4)b=fault==8?0:fault==9?8:n;
   else if(j<last)begin b=cell_value((j-(n==0?4:5))/960,(j-(n==0?4:5))%960,salt);if(fault==7&&j==20)b=8'h1f;s=(s+b)%65536;end
   else if(j==last)b=s%256;else if(j==last+1)b=s/256;else b=0;
   if((fault==1&&j==0)||(fault==2&&j==last))b=b^1;
   addr=j;if(j==20&&fault==5)addr=j-1;if(j==20&&fault==6)addr=j+1;if(j==20&&fault==10)addr=j+32768;
   data=b;wr=1;tick;
   if(guard_old && q!==cell_value(gpage,0,gsalt))$fatal(1,"display changed during download fault %0d",fault);
   if(j%113==0)begin wr=0;tick;boundary;end
  end
  wr=0;download=0;tick;tick;
 end endtask
 integer f,i,j;
 initial begin
  tick;reset=0;tick;
  send(0,3,0,0,0,0);if(valid||!busy)$fatal(1,"legacy committed early");
  boundary;if(!valid||!legacy||scopes!=1||failed)$fatal(1,"legacy load");page(0,3);
  for(f=1;f<=10;f=f+1)begin
   send(1,17,f,1,0,3);boundary;
   if(!failed||!valid||!legacy||scopes!=1||busy)$fatal(1,"invalid stream accepted fault=%0d",f);
   page(0,3);
  end
  send(7,19,0,1,0,3);
  if(!legacy||!busy||failed)$fatal(1,"new report visible early");
  // A second download before frame commit must not overwrite the pending bank.
  // No frame during the gap; a frame during the rejected download also cannot swap.
  send(1,41,0,1,0,3);if(!failed||!busy||!legacy)$fatal(1,"pending collision");
  boundary;if(!valid||legacy||scopes!=7||busy)$fatal(1,"pending report lost");
  for(i=0;i<7;i=i+1)begin
   for(j=0;j<3;j=j+1)begin
    if(scope!=i||view!=j)$fatal(1,"navigation metadata");
    page(i*3+j,19);key(1);
   end
   key(4);
  end
  send(0,51,0,1,0,19);boundary;if(!legacy||failed||scopes!=1)$fatal(1,"legacy recovery");page(0,51);
  send(7,77,0,1,0,51);if(!busy)$fatal(1,"missing pending");
  reset=1;tick;reset=0;boundary;if(valid||failed||busy)$fatal(1,"reset leaked pending");
  send(1,81,0,0,0,0);boundary;if(!valid||legacy||failed||scopes!=1)$fatal(1,"post-reset recovery");page(0,81);
  $display("PASS protocol atomic: 10 malformed streams, pending collision, reset pending, 21 full pages, %0d readback cells",checked);$finish;
 end
endmodule
