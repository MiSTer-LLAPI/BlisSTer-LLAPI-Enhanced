// SPDX-License-Identifier: GPL-3.0-or-later
module emu(
 `include "sys/emu_ports.vh"
);
 wire clk,locked;
 llapi_test_pll pll(.refclk(CLK_50M),.rst(1'b0),.outclk_0(clk),.locked(locked));
 reg [1:0] lock_sync=0;
 always @(posedge clk) lock_sync<={lock_sync[0],locked};
 assign ADC_BUS='Z;
 assign {UART_RTS,UART_DTR}=0;
 assign UART_TXD=1;
 assign {SD_SCK,SD_MOSI,SD_CS}='Z;
 assign {SDRAM_DQ,SDRAM_A,SDRAM_BA,SDRAM_CLK,SDRAM_CKE,SDRAM_DQML,SDRAM_DQMH,SDRAM_nWE,SDRAM_nCAS,SDRAM_nRAS,SDRAM_nCS}='Z;
 assign {DDRAM_CLK,DDRAM_BURSTCNT,DDRAM_ADDR,DDRAM_DIN,DDRAM_BE,DDRAM_RD,DDRAM_WE}='0;
 `ifdef MISTER_DUAL_SDRAM
 assign {SDRAM2_DQ,SDRAM2_A,SDRAM2_BA,SDRAM2_CLK,SDRAM2_nCS,SDRAM2_nCAS,SDRAM2_nRAS,SDRAM2_nWE}='Z;
 `endif
 `ifdef MISTER_FB
 assign FB_EN=0,FB_FORMAT=0,FB_WIDTH=0,FB_HEIGHT=0,FB_BASE=0,FB_STRIDE=0,FB_FORCE_BLANK=0;
 `ifdef MISTER_FB_PALETTE
 assign FB_PAL_CLK=clk,FB_PAL_ADDR=0,FB_PAL_DOUT=0,FB_PAL_WR=0;
 `endif
 `endif
 assign VGA_SL=0,VGA_F1=0,VGA_SCALER=0,VGA_DISABLE=0;
 assign HDMI_FREEZE=0,HDMI_BLACKOUT=0,HDMI_BOB_DEINT=0;
 assign VIDEO_ARX=13'd4,VIDEO_ARY=13'd3;
 assign LED_DISK=0,LED_POWER=0,BUTTONS=0;
 assign CLK_VIDEO=clk;
 assign USER_OUT=7'h7f;
 assign AUDIO_MIX=0;
 `include "build_id.v"


 localparam CONF_STR={"Space Map Live;;",
 "F1,SPM,Load storage report;",
 "O[2:1],Video,240p,288p,480p;",
 "R[0],Reset report;V,Space Map 0.3 ",`BUILD_DATE};
 wire [127:0] status;
 wire [1:0] hps_buttons;
 wire download,wr;
 wire [31:0] joy;
 wire live_req,live_wait,live_timeout;
 wire [7:0] live_cmd;
 wire [2:0] selected;
 wire [15:0] index;
 wire [26:0] addr;
 wire [7:0] data;
 hps_io #(.CONF_STR(CONF_STR)) hps_io(.clk_sys(clk),.HPS_BUS(HPS_BUS),
 .EXT_BUS(),.gamma_bus(),.buttons(hps_buttons),.status(status),
 .status_in(128'd0),.status_set(1'b0),.status_menumask(16'd0),
 .info_req(1'b0),.info(8'd0),.ioctl_wait(1'b0),.new_vmode(1'b0),
 .video_rotated(1'b0),.joystick_0_rumble(16'd0),.joystick_1_rumble(16'd0),
 .joystick_2_rumble(16'd0),.joystick_3_rumble(16'd0),.joystick_4_rumble(16'd0),
 .joystick_5_rumble(16'd0),.ioctl_download(download),.ioctl_wr(wr),
 .joystick_0(joy),.ioctl_upload_req(live_req),.ioctl_upload_index(live_cmd),.ioctl_din(8'd0),.ioctl_index(index),.ioctl_addr(addr),.ioctl_dout(data));
 wire reset=RESET || status[0] || hps_buttons[1] || !lock_sync[1];
 wire [1:0] mode;
 wire [9:0] x,y,w,h;
 wire active,hs,vs,frame_start;
 lab_raster raster(.clk(clk),.requested(status[2:1]),.mode(mode),.x(x),.y(y),.width(w),.height(h),
 .ce(CE_PIXEL),.active(active),.hs(hs),.vs(vs),.frame_start(frame_start));
 assign AUDIO_S=1,AUDIO_L=0,AUDIO_R=0;
 wire [9:0] lx=mode==2?x>>1:x;
 wire [9:0] ly=mode==2?y>>1:y;
 wire [9:0] top_margin=mode==1?10'd48:10'd24;
 wire [9:0] uy=ly-top_margin;
 wire in_panel=lx<320 && ly>=top_margin && uy<192;
 wire [5:0] col=lx[8:3];
 wire [4:0] row=uy[7:3];
 wire [9:0] cell_addr=in_panel?({5'd0,row}*10'd40+{4'd0,col}):10'd0;
 wire [7:0] ch;
 wire valid,failed,busy;
 wire [2:0] scope,scopes;
 wire [1:0] view;
 wire legacy;
 space_report report(.clk(clk),.reset(reset),.frame_start(frame_start),
 .download(download && index[7:0]==8'd1),.wr(wr),.addr(addr),.data(data),
 .rd_addr(cell_addr),.direction({2'b00,joy[1:0]}),.osd(OSD_STATUS),
 .rd_data(ch),.valid(valid),.failed(failed),.busy(busy),.scope(scope),.view(view),.scopes(scopes),.legacy(legacy));
 live_nav nav(.clk(clk),.reset(reset),.frame_start(frame_start),.osd(OSD_STATUS),.valid(valid),
 .download(download && index[7:0]==8'd1),.joy(joy[7:0]),.req(live_req),.command(live_cmd),
 .selected(selected),.waiting(live_wait),.timeout(live_timeout));
 assign LED_USER=busy||live_wait;
 // Delay geometry by one master clock to align with the synchronous RAM.
 reg [2:0] fx=0,fy=0;
 reg [5:0] colq=0;
 reg [4:0] rowq=0;
 reg inq=0;
 always @(posedge clk) begin
   fx<=lx[2:0]; fy<=uy[2:0]; colq<=col; rowq<=row; inq<=in_panel;
 end
 reg [319:0] fallback;
 always @* begin
   case(rowq)
    1:fallback="      SPACE MAP LIVE / 0.3          ";
    8:fallback="       LIVE MAIN REQUIRED OR LOAD SPM            ";
    10:fallback="     SCAN REQUEST SENT TO ARM         ";
    12:fallback="     F12 - LOAD STORAGE REPORT          ";
    14:fallback="        B TO RETRY / CHOOSE SPM              ";
    17:fallback=failed?"      INVALID FILE - TRY AGAIN          ":"        NO REPORT LOADED                ";
    21:fallback="       READ ONLY / NO DELETION          ";
    default:fallback={40{8'h20}};
   endcase
 end
 reg [319:0] footer;
 always @* begin
   footer="  A OPEN B BACK SELECT/NEXT START/PREV";
   if(live_wait)footer="  SCANNING... PREVIOUS MAP RETAINED     ";
   if(live_timeout)footer="  ARM NOT RESPONDING - B TO RETRY       ";
   if(failed)footer="  INVALID REPORT - PREVIOUS KEPT        ";
 end
 wire [7:0] character=valid?((!legacy && rowq==22 && colq<40)?footer[319-colq*8 -: 8]:(rowq==15+selected && colq==0 && !legacy)?8'h3e:ch):(colq<40?fallback[319-colq*8 -: 8]:8'h20);
 wire [7:0] glyph;
 llapi_test_font font(.character(character),.row(fy),.pixels(glyph));
 reg [23:0] rgb;
 always @* begin
   rgb=24'h0b1325;
   if(inq) begin
     if(rowq==1) rgb=24'h19334a;
     if(valid&&!legacy&&rowq==15+selected)rgb=24'h223753;
     if(character>="a" && character<="f") begin
       if((rowq>=6 && rowq<=13) || (fx!=0 && fy!=0)) begin
         case(character)
          "a":rgb=24'h597df5; "b":rgb=24'h27c8cf; "c":rgb=24'had78ec;
          "d":rgb=24'hf0a54b; "e":rgb=24'hdf6498; "f":rgb=24'h6ebf80;
          default:rgb=24'h344763;
         endcase
       end
     end
     else if(character=="@") rgb=(fx!=0 && fy!=0)?24'h69788b:24'h0b1325;
     else if(character=="~") rgb=(fx!=0 && fy!=0)?24'h344763:24'h0b1325;
     else if(character=="^") rgb=(fx!=0 && fy!=0)?24'hf0ad57:24'h0b1325;
     else if(glyph[7-fx]) rgb=rowq==1?24'h7df4e7:rowq==17&&!valid&&failed?24'hff7a66:24'he7edf5;
   end
 end
 reg [23:0] pixel=0;
 reg de_q=0,hs_q=1,vs_q=1;
 always @(posedge clk) if(CE_PIXEL) begin
  pixel<=active?rgb:24'd0; de_q<=active; hs_q<=hs; vs_q<=vs;
 end
 assign {VGA_R,VGA_G,VGA_B}=pixel;
 assign VGA_DE=de_q,VGA_HS=hs_q,VGA_VS=vs_q;
endmodule
