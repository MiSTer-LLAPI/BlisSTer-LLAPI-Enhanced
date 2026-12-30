// SPDX-License-Identifier: GPL-3.0-or-later
// Native 320x240 visual compositor; 480p uses pixel doubling in emu.
module spacemap_visual(
 input wire [5:0] col,
 input wire [4:0] row,
 input wire [2:0] fx,fy,
 input wire in_panel,valid,modern,legacy,
 input wire [1:0] view,
 input wire [2:0] selected,
 input wire failed,waiting,
 input wire [7:0] character,
 input wire [7:0] glyph,
 output reg [23:0] rgb
);
 localparam BG=24'h080f1c, CARD=24'h101f31, CARD_ALT=24'h132438,
            EDGE=24'h28425b, ACTIVE=24'h203f53, INK=24'hedf3fc,
            MUTED=24'h9eb3c9, ACCENT=24'h58e5d5;
 wire chart=row>=6&&row<=13&&col>=2&&col<=37;
 wire item=row>=15&&row<=20;
 wire selected_row=valid&&!legacy&&row==5'd15+{2'b0,selected};
 wire active_tab=(view==0&&col>=2&&col<=12)||(view==1&&col>=14&&col<=24)||(view==2&&col>=26&&col<=37);
 wire in_tab=(col>=2&&col<=12)||(col>=14&&col<=24)||(col>=26&&col<=37);
 wire letter=character>="a"&&character<="f";
 wire old_color=letter||character=="@"||character=="~"||character=="^";
 wire code_upper=character>="A"&&character<="Z";
 wire code_digit=character>="0"&&character<="9";
 wire tile=valid&&modern&&view==0&&chart&&(code_upper||code_digit);
 wire [5:0] code=code_upper?character-8'd65:character-8'd48+6'd26;
 wire [3:0] legacy_palette=letter?character-8'd97:character=="@"?4'd6:character=="~"?4'd7:4'd8;
 wire [3:0] palette=tile?code[5:2]:legacy_palette;
 function [23:0] fill(input [3:0] c);
  case(c)
   0:fill=24'h568afa; 1:fill=24'h31c7be; 2:fill=24'hab82f2;
   3:fill=24'hf0b660; 4:fill=24'hef789c; 5:fill=24'h79d49b;
   6:fill=24'h647c98; 7:fill=24'h263e55; 8:fill=24'hdec274;
   default:fill=24'h182d42;
  endcase
 endfunction
 wire [23:0] color=fill(palette);
 wire ring_area=modern&&view==1&&chart&&col>=16&&col<=23;
 wire [4:0] line=row-5'd6;
 wire [5:0] xx={col[2:0],fx},yy={line[2:0],fy};
 wire [4:0] ax=xx[5]?xx[4:0]:5'd31-xx[4:0];
 wire [4:0] ay=yy[5]?yy[4:0]:5'd31-yy[4:0];
 reg [4:0] outer,inner;
 always @* begin
  case(ay)
   5'd0:begin outer=5'd31; inner=5'd15; end
   5'd1:begin outer=5'd30; inner=5'd14; end
   5'd2:begin outer=5'd30; inner=5'd14; end
   5'd3:begin outer=5'd30; inner=5'd14; end
   5'd4:begin outer=5'd30; inner=5'd14; end
   5'd5:begin outer=5'd30; inner=5'd14; end
   5'd6:begin outer=5'd30; inner=5'd13; end
   5'd7:begin outer=5'd30; inner=5'd13; end
   5'd8:begin outer=5'd29; inner=5'd12; end
   5'd9:begin outer=5'd29; inner=5'd12; end
   5'd10:begin outer=5'd29; inner=5'd11; end
   5'd11:begin outer=5'd28; inner=5'd10; end
   5'd12:begin outer=5'd28; inner=5'd9; end
   5'd13:begin outer=5'd28; inner=5'd7; end
   5'd14:begin outer=5'd27; inner=5'd5; end
   5'd15:begin outer=5'd27; inner=5'd0; end
   5'd16:begin outer=5'd26; inner=5'd0; end
   5'd17:begin outer=5'd25; inner=5'd0; end
   5'd18:begin outer=5'd25; inner=5'd0; end
   5'd19:begin outer=5'd24; inner=5'd0; end
   5'd20:begin outer=5'd23; inner=5'd0; end
   5'd21:begin outer=5'd22; inner=5'd0; end
   5'd22:begin outer=5'd21; inner=5'd0; end
   5'd23:begin outer=5'd20; inner=5'd0; end
   5'd24:begin outer=5'd19; inner=5'd0; end
   5'd25:begin outer=5'd18; inner=5'd0; end
   5'd26:begin outer=5'd16; inner=5'd0; end
   5'd27:begin outer=5'd15; inner=5'd0; end
   5'd28:begin outer=5'd13; inner=5'd0; end
   5'd29:begin outer=5'd10; inner=5'd0; end
   5'd30:begin outer=5'd7; inner=5'd0; end
   5'd31:begin outer=5'd0; inner=5'd0; end
   default:begin outer=0;inner=0;end
  endcase
 end
 wire ring_mask=(ax<=outer)&&((ay>15)||(ax>inner));
 always @* begin
  rgb=BG;
  if(in_panel&&col>=1&&col<=38)begin
   // Safe margins, three tabs, context card, chart, folder list and controls.
   if(row==0)rgb=(fy==7)?ACCENT:CARD;
   else if(row==1&&in_tab)rgb=active_tab?(fy==7?ACCENT:ACTIVE):CARD;
   else if(row>=2&&row<=5)rgb=CARD;
   else if(row>=6&&row<=13)rgb=CARD_ALT;
   else if(row==14)rgb=CARD;
   else if(item)rgb=selected_row?ACTIVE:(row[0]?CARD_ALT:CARD);
   else if(row==21)rgb=CARD;
   else if(row==22)rgb=waiting?24'h25464e:24'h172c43;
   if((row==2||row==6||row==14||row==21||row==22)&&fy==0)rgb=EDGE;
   if(selected_row&&(col==1||col==38))rgb=ACCENT;
   if(tile)begin
    rgb=color;
    if((code[0]&&fx==0)||(code[1]&&fy==0))rgb=BG;
   end else if(ring_area)begin
    if(ring_mask&&old_color)rgb=color;
   end else if(valid&&modern&&row==5&&col>=20&&col<=37&&old_color)begin
    if(fy>=2&&fy<=5)rgb=color;
   end else if(valid&&old_color&&((chart&&view!=1)||item||row==14||(chart&&!modern)))begin
    // Legend swatch or a proportional bar, not a text glyph.
    if(chart&&view==0)rgb=color;
    else if(chart&&view==2)begin if(fy>=2&&fy<=5)rgb=color;end
    else if(fx>=1&&fx<=6&&fy>=1&&fy<=6)rgb=color;
   end else if(glyph[7-fx])begin
    rgb=INK;
    if(row==0||selected_row||(row==1&&active_tab))rgb=ACCENT;
    else if(row==1||row==14||row==21)rgb=MUTED;
    if(failed&&row==22)rgb=24'hff9b88;
   end
  end
 end
endmodule

module spacemap_chrome_text(
 input wire [5:0] col,input wire [4:0] row,input wire valid,legacy,
 input wire [2:0] selected,input wire [7:0] raw,
 input wire [319:0] footer,fallback,output wire [7:0] character
);
 localparam [319:0] brand="  SPACE MAP 0.4   /   ENHANCED          ";
 localparam [319:0] tabs ="    BLOCKS        RADIAL        LIST    ";
 assign character=col>=40?8'h20:valid?((row==0)?brand[319-col*8 -: 8]:
  (row==1&&!legacy)?tabs[319-col*8 -: 8]:
  (!legacy&&row==22)?footer[319-col*8 -: 8]:
  (row==15+selected&&col==1&&!legacy)?8'h3e:raw):fallback[319-col*8 -: 8];
endmodule
