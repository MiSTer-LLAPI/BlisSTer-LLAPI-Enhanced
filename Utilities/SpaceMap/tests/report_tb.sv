`timescale 1ns/1ps
module report_tb;
 reg clk=0; always #5 clk=~clk;
 reg reset=1,frame=0,download=0,wr=0;
 reg [26:0] addr=0;
 reg [7:0] data=0;
 reg [9:0] rd=0;
 wire [7:0] q; wire valid,failed,busy;
 space_report dut(.clk(clk),.reset(reset),.frame_start(frame),.download(download),.wr(wr),.addr(addr),.data(data),.rd_addr(rd),.direction(4'b0),.osd(1'b0),.rd_data(q),.valid(valid),.failed(failed),.busy(busy));
 reg [7:0] bytes[0:965];
 integer fd,n,i;
 task cycle; begin @(posedge clk); #1; end endtask
 task send(input integer length,input integer corrupt,input integer skip);
 begin
  download=1; cycle;
  for(integer j=0;j<length;j=j+1)begin
   addr=j+(j==skip?1:0);data=bytes[j]^(j==corrupt?8'h01:8'h00);wr=1;cycle;
  end
  wr=0; download=0;cycle;cycle;
 end endtask
 task boundary; begin frame=1;cycle;frame=0;cycle; end endtask
 initial begin
  fd=$fopen("tests/sample.spm","rb");n=$fread(bytes,fd);$fclose(fd);
  if(n!=966)$fatal(1,"sample length");
  cycle;reset=0;cycle;
  send(966,-1,-1); if(valid||failed||!busy)$fatal(1,"premature frame swap");
  boundary; if(!valid||failed||busy)$fatal(1,"valid file rejected");
  for(i=0;i<960;i=i+1)begin rd=i;cycle;if(q!==bytes[i+4])$fatal(1,"readback mismatch %d",i);end
  send(966,965,-1);boundary;if(!valid||!failed)$fatal(1,"checksum not rejected");
  send(965,-1,-1);boundary;if(!valid||!failed)$fatal(1,"truncated file not rejected");
  send(966,-1,50);boundary;if(!valid||!failed)$fatal(1,"address error not rejected");
  send(966,0,-1);boundary;if(!valid||!failed)$fatal(1,"magic not rejected");
  for(i=0;i<960;i=i+1)begin rd=i;cycle;if(q!==bytes[i+4])$fatal(1,"last good overwritten");end
  send(966,-1,-1);boundary;if(!valid||failed)$fatal(1,"recovery failed");
  reset=1;cycle;if(valid||failed)$fatal(1,"reset failed");
  $display("PASS: valid, 960 cells, frame commit, checksum, truncated, address, magic, recovery, reset");$finish;
 end
endmodule
