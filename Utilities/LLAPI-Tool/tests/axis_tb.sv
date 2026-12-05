`timescale 1ns/1ps
module axis_tb;
    reg clk=0; always #10 clk=~clk;
    reg reset=1,clear_stats=0,snapshot_valid=0,snapshot_update=0,type_changed=0;
    reg [71:0] raw_analog=72'h080000808080808080;
    reg capture_center=0,calibrated_mode=0;
    reg [2:0] deadzone_select=0;
    reg invert_x=0,invert_y=0,swap_sticks=0;
    wire [71:0] adjusted_analog,minimum_analog,maximum_analog,center_analog;
    wire center_valid,range_valid;
    wire [7:0] deadzone;
    llapi_axis_test dut(.*);
    task tick; begin @(posedge clk); #1; end endtask
    task sample; begin @(negedge clk);snapshot_update=1;tick();
                       @(negedge clk);snapshot_update=0;end endtask
    initial begin
        tick();reset=0;snapshot_valid=1;sample();
        if(!range_valid || adjusted_analog!==raw_analog) $fatal(1,"Raw default or first range");
        raw_analog=72'h078F44669622D27864;sample();
        if(adjusted_analog!==raw_analog) $fatal(1,"Raw bytes changed");
        capture_center=1;tick();capture_center=0;tick();
        if(!center_valid || center_analog!==raw_analog) $fatal(1,"Center capture");
        calibrated_mode=1;#1;
        if(adjusted_analog[7:0]!==128 || adjusted_analog[15:8]!==128 ||
           adjusted_analog[31:24]!==128 || adjusted_analog[39:32]!==128) $fatal(1,"Center normalization");
        if(adjusted_analog[71:48]!==raw_analog[71:48] ||
           adjusted_analog[23:16]!==raw_analog[23:16] ||
           adjusted_analog[47:40]!==raw_analog[47:40]) $fatal(1,"Non-stick data changed");
        deadzone_select=2;
        raw_analog[7:0]=103;raw_analog[15:8]=117;#1;
        if(adjusted_analog[15:0]!==16'h8080) $fatal(1,"Deadzone signs");
        raw_analog[7:0]=255;raw_analog[15:8]=0;#1;
        if(adjusted_analog[7:0]!==255 || adjusted_analog[15:8]!==8) $fatal(1,"Offset/clamp");
        invert_x=1;invert_y=1;#1;
        if(adjusted_analog[7:0]!==0 || adjusted_analog[15:8]!==248) $fatal(1,"Axis inversion/clamp");
        swap_sticks=1;#1;
        if(adjusted_analog[15:0]!==16'h8080 || adjusted_analog[39:24]!==16'hF800) $fatal(1,"Stick swap");
        calibrated_mode=0;#1;
        if(adjusted_analog!==raw_analog) $fatal(1,"Raw ignores transforms");
        sample();
        if(minimum_analog[7:0]!==100 || maximum_analog[7:0]!==255) $fatal(1,"Observed range");
        snapshot_valid=0;tick();
        if(center_valid || range_valid) $fatal(1,"Connection loss must invalidate calibration");
        snapshot_valid=1;raw_analog[7:0]=42;sample();
        if(minimum_analog[7:0]!==42 || maximum_analog[7:0]!==42) $fatal(1,"Fresh range on reconnect");
        capture_center=1;tick();capture_center=0;type_changed=1;sample();type_changed=0;
        if(center_valid) $fatal(1,"Type swap preserves old center");
        clear_stats=1;tick();clear_stats=0;
        if(range_valid) $fatal(1,"Range clear");
        $display("PASS raw preservation, explicit calibration, signed deadzone, clipping, axis inversion/swap, raw ranges and connection isolation");
        $finish;
    end
    initial begin #20000; $fatal(1,"Axis test timeout"); end
endmodule
