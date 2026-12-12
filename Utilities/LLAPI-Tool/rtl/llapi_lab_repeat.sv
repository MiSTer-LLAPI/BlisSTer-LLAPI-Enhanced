// SPDX-License-Identifier: MIT
// Read-only measurement of actual reported rising edges, never generated pulses.
// Four intervals in the range 10..500 ms; stable means spread <= mean/8.
// A bounded sequential quotient estimates rounded integer Hz, not HID polling.
module llapi_lab_repeat (
    input wire clk,reset,clear_stats,enable,valid,update,type_changed,
    input wire [31:0] timestamp_us,buttons,
    input wire [4:0] button_index,
    output reg ready=0, regular=0,
    output reg [31:0] period_us=0,
    output reg [7:0] rate_hz=0
);
    reg [4:0] prev_index=0;
    reg baseline=0, prev_pressed=0, seen=0;
    reg [31:0] last_press=0;
    reg [1:0] count=0;
    reg [20:0] total=0;
    reg [18:0] low=19'h7ffff,high=0;
    reg dividing=0;
    reg [20:0] remainder=0;
    reg [7:0] quotient=0;
    wire pressed=buttons[button_index];
    wire [31:0] interval=timestamp_us-last_press;
    wire [18:0] gap=interval[18:0];
    wire [18:0] next_low=gap<low?gap:low;
    wire [18:0] next_high=gap>high?gap:high;
    wire [20:0] next_total=total+{2'b0,gap};
    wire [18:0] mean=next_total[20:2];
    always @(posedge clk) begin
        prev_index<=button_index;
        if(reset || clear_stats || !enable || !valid || type_changed || prev_index!=button_index) begin
            baseline<=0; prev_pressed<=0; seen<=0; count<=0;
            total<=0; low<=19'h7ffff; high<=0;
            ready<=0; regular<=0; period_us<=0; rate_hz<=0; dividing<=0;
        end else begin
            if(dividing) begin
                if(remainder>={2'b0,period_us[18:0]}) begin
                    remainder<=remainder-{2'b0,period_us[18:0]}; quotient<=quotient+1'b1;
                end else begin
                    rate_hz<=quotient; ready<=1; dividing<=0;
                end
            end
            if(seen && interval>500000) begin
                seen<=0; count<=0; total<=0; low<=19'h7ffff; high<=0;
                ready<=0; regular<=0; period_us<=0; rate_hz<=0; dividing<=0;
            end
            if(update) begin
                baseline<=1; prev_pressed<=pressed;
                if(baseline && !prev_pressed && pressed) begin
                    seen<=1; last_press<=timestamp_us;
                    if(!seen || interval<10000 || interval>500000) begin
                        count<=0; total<=0; low<=19'h7ffff; high<=0;
                        ready<=0; regular<=0; period_us<=0; rate_hz<=0; dividing<=0;
                    end else if(count==3) begin
                        period_us<={13'd0,mean};
                        regular<=(next_high-next_low)<=(mean>>3);
                        ready<=0; dividing<=1; quotient<=0;
                        remainder<=21'd1000000+{3'b0,mean[18:1]};
                        count<=0; total<=0; low<=19'h7ffff; high<=0;
                    end else begin
                        count<=count+1'b1; total<=next_total; low<=next_low; high<=next_high;
                    end
                end
            end
        end
    end
endmodule
