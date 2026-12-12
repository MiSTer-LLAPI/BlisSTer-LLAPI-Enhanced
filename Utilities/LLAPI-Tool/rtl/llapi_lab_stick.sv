// SPDX-License-Identifier: MIT
// Observe the raw normalized stick, not its calibrated display position.
// After explicit Start, collect a neutral window then eight outer sectors.
// Radial values are squared raw units, not a circularity error percentage:
// different original controllers have different gates and usable ranges.
module llapi_lab_stick #(
    parameter integer CLK_HZ=50000000,
    parameter integer CENTER_SAMPLES=512,
    parameter integer OUTER_RADIUS_SQ=4096
)(
    input wire clk,reset,enable,valid,pause,type_changed,start,
    input wire [8:0] config_tag,
    input wire [7:0] raw_x,raw_y,
    output reg [1:0] state=0, // 0 idle, 1 awaiting valid, 2 center, 3 sweep
    output reg [7:0] center_dx=0,center_dy=0,
    output reg [7:0] sectors=0,
    output reg [15:0] min_radius_sq=0,max_radius_sq=0
);
    localparam integer SAMPLE_TICKS=CLK_HZ/1000;
    localparam integer TW=SAMPLE_TICKS<2?1:$clog2(SAMPLE_TICKS);
    localparam integer CW=CENTER_SAMPLES<2?1:$clog2(CENTER_SAMPLES);
    reg [TW-1:0] timer=0;
    reg [CW-1:0] count=0;
    reg old_start=0;
    reg [8:0] active_config=0;
    reg [15:0] sector_peak[0:7];
    wire [7:0] dx=raw_x>=128?raw_x-8'd128:8'd128-raw_x;
    wire [7:0] dy=raw_y>=128?raw_y-8'd128:8'd128-raw_y;
    // 128^2+128^2=32768, fits 16 bits.
    wire [15:0] xx=dx*dx, yy=dy*dy;
    wire [15:0] radius_sq=xx+yy;
    reg [2:0] sector;
    always @* begin
        if(dy <= (dx>>1)) sector=raw_x>=128?3'd0:3'd4;
        else if(dx <= (dy>>1)) sector=raw_y>=128?3'd2:3'd6;
        else case({raw_x>=128,raw_y>=128})
            2'b11:sector=1;2'b01:sector=3;2'b00:sector=5;default:sector=7;
        endcase
    end
    wire sample_tick=timer==SAMPLE_TICKS-1;
    integer i;
    reg [15:0] candidate,low,high;
    reg [7:0] next_sectors;
    // Only the maximum radius seen in each reached sector is compared.
    // Intermediate travel across the center cannot reduce a sector peak.
    always @* begin
        next_sectors=sectors | (8'b1<<sector);
        low=16'hffff;high=0;candidate=0;
        for(integer k=0;k<8;k=k+1) begin
            candidate=sector_peak[k];
            if(k==sector && radius_sq>candidate)candidate=radius_sq;
            if(next_sectors[k]) begin
                if(candidate<low)low=candidate;
                if(candidate>high)high=candidate;
            end
        end
    end
    task automatic clear_measurement;
        begin
            timer<=0;count<=0;center_dx<=0;center_dy<=0;
            sectors<=0;min_radius_sq<=0;max_radius_sq<=0;
            for(i=0;i<8;i=i+1)sector_peak[i]<=0;
        end
    endtask
    initial begin for(i=0;i<8;i=i+1)sector_peak[i]=0; end
    always @(posedge clk) begin
        old_start<=start;
        if(reset || !enable || type_changed ||
           (state!=0 && config_tag!=active_config)) begin
            state<=0;clear_measurement();
        end else if(start && !old_start) begin
            active_config<=config_tag;state<=1;clear_measurement();
        end else if(pause) begin
            timer<=0; // Main suppresses USB states in OSD; do not sample them.
        end else if(!valid) begin
            timer<=0;
            if(state>=2)begin state<=0;clear_measurement();end
        end else if(state!=0)begin
            timer<=sample_tick?0:timer+1'b1;
            if(sample_tick)begin
                if(state==1 || state==2)begin
                    if(dx>center_dx)center_dx<=dx;
                    if(dy>center_dy)center_dy<=dy;
                    if(count==CENTER_SAMPLES-1)begin state<=3;count<=0;end
                    else begin state<=2;count<=count+1'b1;end
                end else if(radius_sq>=OUTER_RADIUS_SQ)begin
                    sectors<=next_sectors;
                    if(radius_sq>sector_peak[sector])sector_peak[sector]<=radius_sq;
                    min_radius_sq<=low;max_radius_sq<=high;
                end
            end
        end
    end
endmodule
