// SPDX-License-Identifier: GPL-3.0-or-later
// 50 MHz master. Modes: 320x240, 320x288, 640x480.
// 15.625 kHz 59.637/50.080 Hz; 31.25 kHz 59.524 Hz.
// Mode changes are applied only between frames.
module lab_raster(
 input wire clk, input wire [1:0] requested,
 output reg [1:0] mode=0, output reg [9:0] x=0,y=0,
 output wire [9:0] width,height, output wire ce,active,hs,vs,frame_start
);
 wire highres=mode==2;
 reg [2:0] div=0;
 assign ce=highres ? div[0] : &div;
 assign width=highres?10'd640:10'd320;
 assign height=highres?10'd480:mode==1?10'd288:10'd240;
 wire [9:0] htotal=highres?10'd800:10'd400;
 wire [9:0] vtotal=highres?10'd525:mode==1?10'd312:10'd262;
 assign active=x<width && y<height;
 assign hs=highres ? !(x>=656 && x<752) : !(x>=328 && x<358);
 assign vs=highres ? !(y>=490 && y<492) : mode==1 ? !(y>=291 && y<294) : !(y>=244 && y<247);
 assign frame_start=ce && x==0 && y==0;
 always @(posedge clk) begin
   div<=div+1'b1;
   if(ce) begin
     if(x==htotal-1) begin
       x<=0;
       if(y==vtotal-1) begin
         y<=0; mode<=requested==3?0:requested;
       end else y<=y+1'b1;
     end else x<=x+1'b1;
   end
 end
endmodule
