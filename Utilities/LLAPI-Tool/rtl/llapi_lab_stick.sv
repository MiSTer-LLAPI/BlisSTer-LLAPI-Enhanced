// SPDX-License-Identifier: MIT
// Sample at the original 1 ms cadence. For real clocks, pipeline the
// sample arithmetic and reduce the visited-sector peaks serially.
// All diagnostics are committed within 11 clocks of an accepted sample;
// state/arming/invalidation remain immediate. No timing exceptions.
module llapi_lab_stick #(
    parameter integer CLK_HZ=50000000,
    parameter integer CENTER_SAMPLES=512,
    parameter integer OUTER_RADIUS_SQ=4096
)(
    input wire clk,reset,enable,valid,pause,type_changed,start,
    input wire [8:0] config_tag,
    input wire [7:0] raw_x,raw_y,
    output wire [1:0] state,
    output wire [7:0] center_dx,center_dy,sectors,
    output wire [15:0] min_radius_sq,max_radius_sq
);
    generate if(CLK_HZ/1000 >= 16) begin: pipelined
        llapi_lab_stick_pipeline #(
            .CLK_HZ(CLK_HZ),.CENTER_SAMPLES(CENTER_SAMPLES),
            .OUTER_RADIUS_SQ(OUTER_RADIUS_SQ)) impl(.*);
    end else begin: short_interval
        llapi_lab_stick_short #(
            .CLK_HZ(CLK_HZ),.CENTER_SAMPLES(CENTER_SAMPLES),
            .OUTER_RADIUS_SQ(OUTER_RADIUS_SQ)) impl(.*);
    end endgenerate
endmodule

module llapi_lab_stick_pipeline #(
    parameter integer CLK_HZ=50000000,
    parameter integer CENTER_SAMPLES=512,
    parameter integer OUTER_RADIUS_SQ=4096
)(
    input wire clk,reset,enable,valid,pause,type_changed,start,
    input wire [8:0] config_tag,
    input wire [7:0] raw_x,raw_y,
    output reg [1:0] state=0,
    output reg [7:0] center_dx=0,center_dy=0,sectors=0,
    output reg [15:0] min_radius_sq=0,max_radius_sq=0
);
    localparam integer SAMPLE_TICKS=CLK_HZ/1000;
    localparam integer TW=$clog2(SAMPLE_TICKS);
    localparam integer CW=CENTER_SAMPLES<2?1:$clog2(CENTER_SAMPLES);
    reg [TW-1:0] timer=0;
    reg [CW-1:0] count=0;
    reg old_start=0;
    reg [8:0] active_config=0;
    reg [3:0] phase=0; // 0 idle, 1 abs, 2 radius, 3 update, 4..11 scan
    reg [7:0] x=128,y=128,dx=0,dy=0;
    reg is_center=0;
    reg [15:0] radius=0;
    reg [2:0] sector=0;
    reg [7:0] visited=0;
    reg [15:0] peaks[0:7];
    reg [15:0] scan_min=16'hffff,scan_max=0;
    wire [2:0] scan_index=phase[2:0]-3'd4;
    wire [2:0] read_index=phase==3?sector:scan_index;
    wire [15:0] peak=peaks[read_index];
    wire [15:0] next_min=visited[scan_index] && peak<scan_min?peak:scan_min;
    wire [15:0] next_max=visited[scan_index] && peak>scan_max?peak:scan_max;
    wire [15:0] xx=dx*dx,yy=dy*dy;
    integer i;
    initial begin for(i=0;i<8;i=i+1)peaks[i]=0;end
    task automatic clear_measurement;
        begin
            timer<=0;count<=0;phase<=0;center_dx<=0;center_dy<=0;
            sectors<=0;visited<=0;min_radius_sq<=0;max_radius_sq<=0;
            for(i=0;i<8;i=i+1)peaks[i]<=0;
        end
    endtask
    always @(posedge clk) begin
        old_start<=start;
        if(reset || !enable || type_changed ||
           (state!=0 && config_tag!=active_config)) begin
            state<=0;clear_measurement();
        end else if(start && !old_start) begin
            state<=1;active_config<=config_tag;clear_measurement();
        end else if(!pause && !valid && state>=2) begin
            state<=0;clear_measurement();
        end else begin
            // Pause prevents future samples, not completion of an accepted one.
            if(pause || !valid)timer<=0;
            else if(state!=0)begin
                if(timer==SAMPLE_TICKS-1)begin
                    timer<=0;x<=raw_x;y<=raw_y;phase<=1;
                    is_center<=state!=3;
                    if(state!=3)begin
                        if(count==CENTER_SAMPLES-1)begin state<=3;count<=0;end
                        else begin state<=2;count<=count+1'b1;end
                    end
                end else timer<=timer+1'b1;
            end
            case(phase)
                1:begin
                    dx<=x>=128?x-8'd128:8'd128-x;
                    dy<=y>=128?y-8'd128:8'd128-y;
                    phase<=2;
                end
                2:begin
                    if(is_center)begin
                        if(dx>center_dx)center_dx<=dx;
                        if(dy>center_dy)center_dy<=dy;
                        phase<=0;
                    end else begin
                        radius<=xx+yy;
                        if(dy<=(dx>>1))sector<=x>=128?3'd0:3'd4;
                        else if(dx<=(dy>>1))sector<=y>=128?3'd2:3'd6;
                        else case({x>=128,y>=128})
                            2'b11:sector<=1;2'b01:sector<=3;
                            2'b00:sector<=5;default:sector<=7;
                        endcase
                        phase<=3;
                    end
                end
                3:begin
                    if(radius>=OUTER_RADIUS_SQ)begin
                        visited[sector]<=1;
                        if(radius>peak)peaks[sector]<=radius;
                        scan_min<=16'hffff;scan_max<=0;phase<=4;
                    end else phase<=0;
                end
                4,5,6,7,8,9,10,11:begin
                    scan_min<=next_min;scan_max<=next_max;
                    if(phase==11)begin
                        sectors<=visited;min_radius_sq<=next_min;max_radius_sq<=next_max;
                        phase<=0;
                    end else phase<=phase+1'b1;
                end
                default:begin end
            endcase
        end
    end
endmodule

// SPDX-License-Identifier: MIT
// Observe the raw normalized stick, not its calibrated display position.
// After explicit Start, collect a neutral window then eight outer sectors.
// Radial values are squared raw units, not a circularity error percentage:
// different original controllers have different gates and usable ranges.
module llapi_lab_stick_short #(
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
    wire [7:0] next_sectors=sectors | (8'b1<<sector);
    wire [15:0] low, high, selected_peak;
    wire invalidate = reset || !enable || type_changed ||
                      (state!=0 && config_tag!=active_config) ||
                      (start && !old_start);
    wire accept_peak = !invalidate && !pause && valid && state==3 &&
                       sample_tick && radius_sq>=OUTER_RADIUS_SQ;
    genvar k;
    generate if(SAMPLE_TICKS >= 9) begin: serial_extrema
        // At most one sector changes at a sample. Its peak cannot decrease.
        // Scan the previous eight peaks between samples (8 of 50000 clocks
        // in hardware), maintaining the two smallest and the first's index.
        // This allows exact same-cycle output at the next accepted sample:
        // min(new peak, smallest other sector); max(old maximum, new peak).
        // Unvisited sectors are represented by 0xffff, outside the radius range.
        reg [15:0] first_min=16'hffff, second_min=16'hffff;
        reg [2:0] first_index=0, scan_index=0;
        reg scanning=0;
        wire [2:0] read_index=scanning?scan_index:sector;
        assign selected_peak=sector_peak[read_index];
        wire [15:0] candidate=radius_sq>selected_peak?radius_sq:selected_peak;
        wire [15:0] other_min=first_index==sector?second_min:first_min;
        assign low=candidate<other_min?candidate:other_min;
        assign high=radius_sq>max_radius_sq?radius_sq:max_radius_sq;
        always @(posedge clk) begin
            if(invalidate || (!valid && !pause) || sectors==0 && !accept_peak) begin
                first_min<=16'hffff;second_min<=16'hffff;
                first_index<=0;scan_index<=0;scanning<=0;
            end else if(accept_peak) begin
                first_min<=16'hffff;second_min<=16'hffff;
                first_index<=0;scan_index<=0;scanning<=1;
            end else if(scanning) begin
                if(sectors[scan_index]) begin
                    if(selected_peak<first_min) begin
                        second_min<=first_min;first_min<=selected_peak;
                        first_index<=scan_index;
                    end else if(selected_peak<second_min) second_min<=selected_peak;
                end
                if(scan_index==7) scanning<=0;
                else scan_index<=scan_index+1'b1;
            end
        end
    end else begin: parallel_extrema
        // The small-clock simulation configuration can sample every clock.
        // Keep the original exact parallel reduction for intervals <9 clocks.
        assign selected_peak=sector_peak[sector];
    // Compare the candidate peak of each visited sector. Mask unvisited
    // sectors to neutral extrema and use a balanced three-level tree instead
    // of a serial eight-element priority chain.
    wire [15:0] min_leaf[0:7],max_leaf[0:7];
    wire [15:0] min_pair[0:3],max_pair[0:3];
    wire [15:0] min_half[0:1],max_half[0:1];
    for(k=0;k<8;k=k+1)begin: peak_leaf
        wire [15:0] peak=(sector==k && radius_sq>sector_peak[k]) ?
            radius_sq : sector_peak[k];
        assign min_leaf[k]=next_sectors[k]?peak:16'hffff;
        assign max_leaf[k]=next_sectors[k]?peak:16'd0;
    end
    for(k=0;k<4;k=k+1)begin: peak_pair
        assign min_pair[k]=min_leaf[2*k]<min_leaf[2*k+1]?min_leaf[2*k]:min_leaf[2*k+1];
        assign max_pair[k]=max_leaf[2*k]>max_leaf[2*k+1]?max_leaf[2*k]:max_leaf[2*k+1];
    end
    for(k=0;k<2;k=k+1)begin: peak_half
        assign min_half[k]=min_pair[2*k]<min_pair[2*k+1]?min_pair[2*k]:min_pair[2*k+1];
        assign max_half[k]=max_pair[2*k]>max_pair[2*k+1]?max_pair[2*k]:max_pair[2*k+1];
    end
    assign low=min_half[0]<min_half[1]?min_half[0]:min_half[1];
    assign high=max_half[0]>max_half[1]?max_half[0]:max_half[1];
    end endgenerate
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
                    if(radius_sq>selected_peak)sector_peak[sector]<=radius_sq;
                    min_radius_sq<=low;max_radius_sq<=high;
                end
            end
        end
    end
endmodule
