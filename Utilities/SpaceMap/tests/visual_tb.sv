// SPDX-License-Identifier: GPL-3.0-or-later
module visual_tb;
 reg [7:0] cells[0:2886];
 reg [5:0] col=0;reg [4:0] row=0;reg [2:0] fx=0,fy=0;
 reg in_panel=0;reg [1:0] view=0;reg [7:0] raw=32;
 wire [7:0] ch,glyph;wire [23:0] rgb;
 reg [2:0] selected=1; reg modern=1;
 spacemap_chrome_text text(.col(col),.row(row),.valid(1'b1),.legacy(1'b0),.selected(selected),
 .raw(raw),.footer("  A OPEN  B BACK  SEL/NEXT START/PREV   "),.fallback(320'd0),.character(ch));
 llapi_test_font font(.character(ch),.row(fy),.pixels(glyph));
 spacemap_visual dut(.col(col),.row(row),.fx(fx),.fy(fy),.in_panel(in_panel),.valid(1'b1),
 .modern(modern),.legacy(1'b0),.view(view),.selected(selected),.failed(1'b0),.waiting(1'b0),
 .character(ch),.glyph(glyph),.rgb(rgb));
 integer v,x,y,fd,n,colors;
 string dest,hexfile;
 initial begin
  if(!$value$plusargs("HEX=%s",hexfile)||!$value$plusargs("DEST=%s",dest))$fatal(1,"HEX/DEST required");
  $readmemh(hexfile,cells);
  if(cells[5]!="!"||cells[965]!="!"||cells[1925]!="!")$fatal(1,"modern marker missing");
  for(v=0;v<3;v=v+1)begin
   fd=$fopen($sformatf("%s/view-%0d.ppm",dest,v),"wb");if(!fd)$fatal;
   $fwrite(fd,"P6\n320 240\n255\n");view=v;colors=0;
   for(y=0;y<240;y=y+1)for(x=0;x<320;x=x+1)begin
    in_panel=y>=24&&y<216;col=x/8;fx=x%8;row=in_panel?(y-24)/8:0;fy=in_panel?(y-24)%8:0;
    n=5+v*960+row*40+col;raw=in_panel?cells[n]:8'd32;
    #1;
    if(^rgb===1'bx)$fatal(1,"undefined pixel %d %d %d",v,x,y);
    if(rgb==24'h568afa||rgb==24'h31c7be||rgb==24'hab82f2||rgb==24'hf0b660||rgb==24'hef789c||rgb==24'h79d49b)colors++;
    if(v==1&&x==160&&y==104&&rgb!=24'h132438)$fatal(1,"ring center not hollow");
    if(v==0&&x==16&&y==72&&rgb!=24'h080f1c)$fatal(1,"treemap edge missing");
    if(x==8&&y==153&&rgb!=24'h58e5d5)$fatal(1,"selected row highlight missing");
    $fwrite(fd,"%c%c%c",rgb[23:16],rgb[15:8],rgb[7:0]);
   end
   $fclose(fd);if(colors<100)$fatal(1,"chart colour not drawn");
  end
  $display("PASS native 320x240 render: three views, defined pixels, selection, treemap edge, donut hole");
  $finish;
 end
endmodule
