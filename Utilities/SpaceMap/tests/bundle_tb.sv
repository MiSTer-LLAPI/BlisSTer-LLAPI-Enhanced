`timescale 1ns/1ps
module bundle_tb;
 reg clk=0;always #5 clk=~clk;
 reg reset=1,frame=0,download=0,wr=0,osd=0;
 reg [26:0] addr=0;reg [7:0] data=0;reg [9:0] rd=0;reg [3:0] direction=0;
 wire [7:0] q;wire valid,failed,busy,legacy;wire [2:0] scope,scopes;wire [1:0] view;
 space_report dut(.clk(clk),.reset(reset),.frame_start(frame),.download(download),.wr(wr),.addr(addr),.data(data),.rd_addr(rd),.direction(direction),.osd(osd),.rd_data(q),.valid(valid),.failed(failed),.busy(busy),.scope(scope),.view(view),.scopes(scopes),.legacy(legacy));
 task cycle;begin @(posedge clk);#1;end endtask
 task boundary;begin frame=1;cycle;frame=0;cycle;end endtask
 task send(input integer n,input integer corrupt);
 integer j,s,endpos;reg [7:0] b;
 begin
  endpos=5+n*2880;s=n;download=1;cycle;
  for(j=0;j<endpos+2;j=j+1)begin
   case(j)
    0:b="S";1:b="P";2:b="M";3:b="2";4:b=n;
    default:if(j<endpos)begin b=65+(j-5)/960;s=(s+b)%65536;end
    else if(j==endpos)b=s%256;else b=s/256;
   endcase
   addr=j;data=b^(j==corrupt?8'h01:0);wr=1;cycle;
  end
  wr=0;download=0;cycle;cycle;
 end endtask
 task check_page(input integer s,input integer v);
 begin
  boundary;rd=0;cycle;
  if(scope!=s||view!=v||q!==8'(65+s*3+v))$fatal(1,"page mismatch s=%d v=%d got %d,%d byte %d",s,v,scope,view,q);
  rd=959;cycle;if(q!==8'(65+s*3+v))$fatal(1,"page end mismatch");
 end endtask
 task key(input [3:0] k);begin direction=k;cycle;direction=0;cycle;end endtask
 integer i;
 initial begin
  cycle;reset=0;cycle;send(7,-1);if(valid||!busy)$fatal(1,"premature swap");boundary;
  if(!valid||failed||legacy||scopes!=7)$fatal(1,"bundle rejected");
  check_page(0,0);
  key(1);check_page(0,1);key(1);check_page(0,2);key(1);check_page(0,0);
  key(2);check_page(0,2);
  for(i=1;i<7;i=i+1)begin key(4);check_page(i,2);end
  key(4);check_page(0,2);key(8);check_page(6,2);
  direction=1;cycle;check_page(6,0);check_page(6,0);direction=0;cycle;
  osd=1;key(4);check_page(6,0);osd=0;
  key(3);check_page(6,0);
  send(7,20166);boundary;if(!failed||!valid||scopes!=7)$fatal(1,"bad checksum not rejected");check_page(6,0);
  send(1,-1);boundary;if(failed||scopes!=1)$fatal(1,"replacement failed");check_page(0,0);
  key(4);check_page(0,0);
  reset=1;cycle;if(valid||failed)$fatal(1,"reset failed");
  $display("PASS SPM2 7 scopes, 21 pages, navigation, wrap, held key, OSD suppression, checksum, replacement");$finish;
 end
endmodule
