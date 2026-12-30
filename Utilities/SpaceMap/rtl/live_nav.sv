// SPDX-License-Identifier: GPL-3.0-or-later
module live_nav(
 input wire clk,reset,frame_start,osd,valid,download,
 input wire [7:0] joy,
 output reg req=0,output reg [7:0] command=0,
 output reg [2:0] selected=0,output reg waiting=0,timeout=0
);
 reg [7:0] previous=0;
 reg started=0,seen_download=0;
 reg [8:0] frames=0;
 wire [7:0] pressed=joy&~previous;
 reg issue;
 reg [7:0] requested;
 always @* begin
  issue=0;requested=0;
  if(!started&&frame_start)begin issue=1;requested=8'h80;end
  else if(!waiting&&!osd)begin
   if(pressed[4]&&!pressed[5]&&valid)begin issue=1;requested=8'h90+{5'd0,selected};end
   else if(pressed[5]&&!pressed[4])begin issue=1;requested=valid?8'h81:8'h80;end
   else if(pressed[6]&&!pressed[7]&&valid)begin issue=1;requested=8'h83;end
   else if(pressed[7]&&!pressed[6]&&valid)begin issue=1;requested=8'h84;end
  end
 end
 always @(posedge clk)begin
  previous<=joy;req<=0;
  if(reset)begin started<=0;seen_download<=0;frames<=0;waiting<=0;timeout<=0;selected<=0;command<=0;end
  else begin
   if(issue)begin started<=1;req<=1;command<=requested;waiting<=1;timeout<=0;seen_download<=0;frames<=0;end
   else if(waiting)begin
    if(download)seen_download<=1;
    if(seen_download&&!download&&frame_start)begin waiting<=0;selected<=0;seen_download<=0;end
    else if(frame_start&&!download)begin
     if(frames>=299)begin waiting<=0;timeout<=1;end else frames<=frames+1'b1;
    end
   end else if(!osd&&valid)begin
    if(pressed[2]&&!pressed[3])selected<=selected==5?0:selected+1'b1;
    else if(pressed[3]&&!pressed[2])selected<=selected==0?5:selected-1'b1;
   end
  end
 end
endmodule
