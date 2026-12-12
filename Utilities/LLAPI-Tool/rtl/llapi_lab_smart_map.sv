// SPDX-License-Identifier: MIT
// Guided comparison of two documented map references, never firmware detection.
// User must intentionally press the requested physical control. Two identical
// accepted observations and a release are required before suggesting a map.
// No status writes or changes to transport/button data.
module llapi_lab_smart_map(
    input wire clk,reset,enable,valid,update,type_changed,start,
    input wire [5:0] profile,
    input wire [31:0] buttons,
    output reg [2:0] state=0
);
    reg old_start=0;
    reg [5:0] active_profile=0;
    reg [31:0] mask3,mask4,chosen=0;
    reg candidate4=0,stable_press=0;
    always @* begin
        mask3=0;mask4=0;
        case(profile)
            2: begin mask3=32'h02;mask4=32'h01;end // NES A
            3: begin mask3=32'h08;mask4=32'h04;end // SNES X
            5,6: begin mask3=32'h80;mask4=32'h40;end // MD C
            15: begin mask3=32'h08;mask4=32'h80;end // PCE VI
            32: begin mask3=32'h10;mask4=32'h20;end // VB Select
            default: begin end
        endcase
    end
    always @(posedge clk) begin
        old_start<=start;
        if(reset || !enable || !valid || type_changed ||
           (state!=0 && profile!=active_profile)) begin
            state<=0;chosen<=0;stable_press<=0;
        end else if(start && !old_start) begin
            active_profile<=profile;chosen<=0;stable_press<=0;
            state<=mask3!=0 && mask4!=0 ? 3'd1 : 3'd7;
        end else if(update) begin
            case(state)
                1: if(buttons==0) state<=2; // must see a released report
                2: if(buttons!=0) begin
                    if(buttons==mask3 || buttons==mask4) begin
                        chosen<=buttons;candidate4<=buttons==mask4;
                        stable_press<=0;state<=3;
                    end else state<=6;
                end
                3: begin
                    if(buttons==chosen) stable_press<=1;
                    else if(buttons==0 && stable_press) state<=candidate4 ? 3'd5:3'd4;
                    else state<=6;
                end
                default: begin end // explicit restart or source/identity loss
            endcase
        end
    end
endmodule
