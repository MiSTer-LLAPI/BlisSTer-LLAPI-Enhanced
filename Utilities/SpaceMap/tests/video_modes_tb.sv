// SPDX-License-Identifier: GPL-3.0-or-later
module video_modes_tb;
 reg clk=0;always #10 clk=~clk;
 reg [1:0] requested=0;wire [1:0] mode;wire [9:0] x,y,w,h;
 wire ce,active,hs,vs,frame_start;
 lab_raster raster(.clk(clk),.requested(requested),.mode(mode),.x(x),.y(y),.width(w),.height(h),
 .ce(ce),.active(active),.hs(hs),.vs(vs),.frame_start(frame_start));
 integer frames=0,n=0,vis=0,nh=0,nv=0;reg [1:0] prevmode=0;
 always @(posedge clk) if(ce) begin
  if(frame_start)begin
   if(frames>0)begin
    case(prevmode)
     0:if(n!=400*262||vis!=320*240||nh!=30*262||nv!=3*400)$fatal(1,"240p timing");
     1:if(n!=400*312||vis!=320*288||nh!=30*312||nv!=3*400)$fatal(1,"288p timing");
     2:if(n!=800*525||vis!=640*480||nh!=96*525||nv!=2*800)$fatal(1,"480p timing");
     default:$fatal;
    endcase
    $display("PASS mode %d: %0d total pixels, %0d active pixels",prevmode,n,vis);
   end
   if(frames==0)requested<=1;
   else if(frames==1)begin if(mode!=1)$fatal(1,"288p transition");requested<=2;end
   else if(frames==2)begin if(mode!=2)$fatal(1,"480p transition");requested<=0;end
   else if(frames==3)begin if(mode!=0)$fatal(1,"240p transition");$display("PASS frame-boundary video mode changes");$finish;end
   frames=frames+1;prevmode=mode;n=0;vis=0;nh=0;nv=0;
  end else if(mode!=prevmode)$fatal(1,"mode changed inside frame");
  n=n+1;if(active)vis=vis+1;if(!hs)nh=nh+1;if(!vs)nv=nv+1;
 end
 initial begin #100000000;$fatal(1,"timeout");end
endmodule
