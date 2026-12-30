// SPDX-License-Identifier: GPL-3.0-or-later
// SPM1 compatibility; SPM2 = magic, scope count 1..7, three 960-cell pages
// per scope (blocks/radial/list), and additive 16-bit checksum incl. count.
module space_report(
 input wire clk,reset,frame_start,download,wr,
 input wire [26:0] addr,input wire [7:0] data,
 input wire [9:0] rd_addr,
 input wire [3:0] direction,input wire osd,
 output reg [7:0] rd_data=32,
 output reg valid=0,failed=0,output wire busy,
 output reg [2:0] scope=0,output reg [1:0] view=0,
 output reg [2:0] scopes=0,output reg legacy=0
);
 (* ramstyle="M10K" *) reg [7:0] cells [0:65535];
 reg bank=0,prev=0,pending=0,accepting=0,bad=0,format2=0;
 reg [14:0] count=0,payload_end=0;
 reg [2:0] incoming_scopes=0,req_scope=0;
 reg [1:0] req_view=0;
 reg [3:0] last_dir=0;
 reg [14:0] page_base=0;
 reg [15:0] sum=0,expected=0;
 assign busy=download||pending;
 wire [14:0] header_size=format2?15'd5:15'd4;
 wire payload=count>=header_size && count<payload_end;
 wire good_cell=data>=32 && data<=126;
 wire write_cell=download && wr && accepting && !bad && addr=={12'd0,count} && payload && good_cell;
 wire [14:0] wr_addr=count-header_size;
 wire [14:0] read_cell=page_base+{5'd0,rd_addr};
 wire [3:0] edge_dir=direction & ~last_dir;
 function [14:0] base(input [2:0] s,input [1:0] v);
  reg [4:0] page;
  begin page={2'd0,s}*5'd3+{3'd0,v};base=page*15'd960;end
 endfunction
 always @(posedge clk) begin
  if(write_cell && !reset) cells[{~bank,wr_addr}]<=data;
  rd_data<=cells[{bank,read_cell}];
  last_dir<=direction;
  if(reset) begin
   bank<=0; prev<=0; pending<=0; accepting<=0; bad<=0; count<=0;
   sum<=0; expected<=0; valid<=0; failed<=0; format2<=0;payload_end<=0;
   incoming_scopes<=0;scopes<=0;legacy<=0;scope<=0;view<=0;
   req_scope<=0;req_view<=0;page_base<=0;
  end else begin
   prev<=download;
   if(valid && !legacy && !osd) begin
    if(edge_dir[0] && !edge_dir[1]) req_view<=req_view==2?0:req_view+1'b1;
    else if(edge_dir[1] && !edge_dir[0]) req_view<=req_view==0?2:req_view-1'b1;
    if(edge_dir[2] && !edge_dir[3]) req_scope<=req_scope+1'b1>=scopes?0:req_scope+1'b1;
    else if(edge_dir[3] && !edge_dir[2]) req_scope<=req_scope==0?scopes-1'b1:req_scope-1'b1;
   end
   if(frame_start) begin
    if(pending && !download) begin
     bank<=~bank; valid<=1; pending<=0; legacy<=!format2;scopes<=incoming_scopes;
     scope<=0;view<=0;req_scope<=0;req_view<=0;page_base<=0;
    end else begin scope<=req_scope;view<=req_view;page_base<=base(req_scope,req_view);end
   end
   if(download && !prev) begin
    accepting<=!pending; bad<=pending; count<=0; sum<=0; expected<=0; failed<=0;
    // Do not change metadata of a committed-but-not-yet-displayed report.
    if(!pending)begin format2<=0;payload_end<=0;incoming_scopes<=0;end
   end
   if(download && wr && accepting) begin
    if(addr!={12'd0,count} || count>=15'd20167) bad<=1;
    else begin
     count<=count+1'b1;
     case(count)
      0:if(data!="S") bad<=1;
      1:if(data!="P") bad<=1;
      2:if(data!="M") bad<=1;
      3:if(data=="1")begin format2<=0;payload_end<=964;incoming_scopes<=1;end
        else if(data=="2")format2<=1;else bad<=1;
      default:begin
       if(format2 && count==4)begin
        if(data<1||data>7)bad<=1;
        else begin incoming_scopes<=data[2:0];payload_end<=15'd5+data[2:0]*15'd2880;sum<={8'd0,data};end
       end else if(payload)begin
        if(!good_cell)bad<=1;sum<=sum+{8'd0,data};
       end else if(count==payload_end)expected[7:0]<=data;
       else if(count==payload_end+1'b1)expected[15:8]<=data;
       else bad<=1;
      end
     endcase
    end
   end
   if(!download && prev) begin
    accepting<=0;
    if(accepting && !bad && incoming_scopes!=0 && count==payload_end+15'd2 && sum==expected) pending<=1;
    else failed<=1;
   end
  end
 end
endmodule
