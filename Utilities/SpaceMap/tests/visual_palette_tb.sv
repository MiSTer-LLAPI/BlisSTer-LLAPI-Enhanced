// SPDX-License-Identifier: GPL-3.0-or-later
// Pixel-level protocol contract for every SPM2 tile code and legacy palette.
module visual_palette_tb;
 reg [5:0] col=2; reg [4:0] row=6;
 reg [2:0] fx=0,fy=0;
 reg in_panel=1,valid=1,modern=1,legacy=0;
 reg [1:0] view=0; reg [2:0] selected=0;
 reg [7:0] character=32,glyph=0;
 wire [23:0] rgb;
 spacemap_visual dut(.col(col),.row(row),.fx(fx),.fy(fy),.in_panel(in_panel),
 .valid(valid),.modern(modern),.legacy(legacy),.view(view),.selected(selected),
 .failed(1'b0),.waiting(1'b0),.character(character),.glyph(glyph),.rgb(rgb));
 function [23:0] expected_color(input integer n);
  case(n)
   0:expected_color=24'h568afa; 1:expected_color=24'h31c7be;
   2:expected_color=24'hab82f2; 3:expected_color=24'hf0b660;
   4:expected_color=24'hef789c; 5:expected_color=24'h79d49b;
   6:expected_color=24'h647c98; 7:expected_color=24'h263e55;
   8:expected_color=24'hdec274; default:expected_color=0;
  endcase
 endfunction
 function [7:0] old_code(input integer n);
  old_code=n<6?97+n:n==6?8'h40:n==7?8'h7e:8'h5e;
 endfunction
 integer c,x,y,n,pixels=0,ring_pixels=0;
 reg [23:0] expected;
 reg ring[0:4095];
 initial begin
  // Check all four border combinations for each of the nine colours.
  for(c=0;c<36;c=c+1)begin
   character=c<26?65+c:48+c-26;
   for(y=0;y<8;y=y+1)for(x=0;x<8;x=x+1)begin
    fx=x;fy=y;#1;
    expected=((c&1)&&x==0)||((c&2)&&y==0)?24'h080f1c:expected_color(c/4);
    if(rgb!==expected)$fatal(1,"tile code=%0d x=%0d y=%0d",c,x,y);
    pixels=pixels+1;
   end
  end
  // Old reports must retain their nine colour meanings.
  modern=0;legacy=1;
  for(c=0;c<9;c=c+1)begin
   character=old_code(c);
   for(y=0;y<8;y=y+1)for(x=0;x<8;x=x+1)begin
    fx=x;fy=y;#1;
    if(rgb!==expected_color(c))$fatal(1,"legacy palette %0d",c);
    pixels=pixels+1;
   end
  end
  // Uppercase and digits in older charts are text, not SPM2 tiles.
  fx=4;fy=4;glyph=8'hff;
  for(c=0;c<36;c=c+1)begin
   character=c<26?65+c:48+c-26;#1;
   if(rgb!==24'hedf3fc)$fatal(1,"legacy glyph %0d",c);
   pixels=pixels+1;
  end
  modern=1;legacy=0;row=3;
  for(c=0;c<36;c=c+1)begin
   character=c<26?65+c:48+c-26;#1;
   if(rgb!==24'hedf3fc)$fatal(1,"modern glyph outside chart %0d",c);
   pixels=pixels+1;
  end
  // The donut must be symmetric, hollow and clipped to its 64x64 region.
  view=1;glyph=0;character="a";
  for(y=0;y<64;y=y+1)for(x=0;x<64;x=x+1)begin
   col=16+x/8;row=6+y/8;fx=x%8;fy=y%8;#1;
   ring[y*64+x]=rgb===expected_color(0);
   if(ring[y*64+x])ring_pixels=ring_pixels+1;
   pixels=pixels+1;
  end
  for(y=0;y<64;y=y+1)for(x=0;x<64;x=x+1)
   if(ring[y*64+x]!==ring[y*64+63-x]||
      ring[y*64+x]!==ring[(63-y)*64+x])$fatal(1,"ring symmetry");
  if(ring[0]||ring[32*64+32]||!ring[2*64+32]||
     ring_pixels<2100||ring_pixels>2800)$fatal(1,"ring geometry %0d",ring_pixels);
  // Allocation strip and list bars must only fill the middle four scanlines.
  modern=1;view=2;col=20;glyph=0;
  for(c=0;c<9;c=c+1)begin
   character=old_code(c);
   for(n=0;n<2;n=n+1)begin
    row=n==0?5:7;
    for(y=0;y<8;y=y+1)for(x=0;x<8;x=x+1)begin
     fx=x;fy=y;#1;
     if((rgb===expected_color(c))!==(y>=2&&y<=5))$fatal(1,"bar %0d %0d %0d",c,n,y);
     pixels=pixels+1;
    end
   end
  end
  $display("PASS %0d pixel checks; 36 tile codes, 9 legacy colours, text isolation, donut symmetry (%0d ring pixels), allocation/list bars",pixels,ring_pixels);
  $finish;
 end
endmodule
