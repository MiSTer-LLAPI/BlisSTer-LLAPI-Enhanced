`timescale 1ns/1ps
module autofire_tb;
    reg clk = 0;
    always #500 clk = ~clk; // 1 MHz, one cycle per us.
    reg reset = 1, clear_stats = 0, transport_enable = 0;
    reg snapshot_valid = 0, snapshot_update = 0, type_changed = 0;
    reg [31:0] buttons = 0;
    reg [4:0] button_index = 0;
    reg hold_mode = 1;
    reg [2:0] rate_select = 0;
    wire raw_known, raw_pressed, armed, running, generated_pressed;
    wire [7:0] rate_hz;
    wire [4:0] press_count, release_count, generated_count;
    wire press_interval_valid;
    wire [7:0] last_press_interval_us;

    llapi_autofire_test #(.CLK_HZ(1000000), .TIME_WIDTH(8), .COUNT_WIDTH(5)) dut (.*);

    task automatic step;
        begin @(posedge clk); #1; end
    endtask
    task automatic check(input condition, input [511:0] message);
        begin
            if (condition !== 1'b1) begin
                $display("FAIL: %0s", message);
                $display("known=%b raw=%b armed=%b running=%b generated=%b rate=%0d presses=%0d releases=%0d generated_count=%0d",
                         raw_known, raw_pressed, armed, running, generated_pressed,
                         rate_hz, press_count, release_count, generated_count);
                $fatal(1);
            end
        end
    endtask
    task automatic report(input [31:0] keys, input changed);
        begin
            @(negedge clk);
            snapshot_valid = 1; snapshot_update = 1;
            buttons = keys; type_changed = changed;
            step;
            snapshot_update = 0; type_changed = 0;
        end
    endtask
    task automatic clear_history;
        begin
            @(negedge clk); clear_stats = 1;
            step; clear_stats = 0;
        end
    endtask

    integer rate;
    integer expected;
    integer n;
    reg [4:0] old_presses;
    initial begin
        step;
        check(!raw_known && !running && !generated_pressed && !armed,
              "reset leaves output off and unarmed");
        reset = 0; transport_enable = 1;
        report(32'h1, 0);
        check(raw_known && raw_pressed && !armed && !running && press_count == 0,
              "held first report is baseline, not a synthetic edge");
        report(32'h1, 0);
        check(!running && generated_count == 0, "continued stale hold cannot start output");
        report(0, 0);
        check(armed && !raw_pressed && release_count == 1, "observed release arms test");
        report(1, 0);
        check(running && generated_pressed && press_count == 1 && generated_count == 1,
              "fresh press starts output immediately");
        report(1, 0);
        check(press_count == 1, "repeated held reports do not count duplicate edges");
        clear_history;
        check(running && generated_pressed && press_count == 0 && generated_count == 0,
              "clearing history does not stop or create output");
        snapshot_valid = 0;
        step;
        check(!running && !generated_pressed && !armed && !raw_known,
              "invalid snapshot immediately cancels and disarms");
        report(1, 0);
        check(!running && !armed && press_count == 0, "held reconnect requires release/repress");
        report(0, 0); report(1, 0);
        check(running, "reconnected release/repress restarts");
        old_presses = press_count;
        report(1, 1);
        check(!running && !armed && press_count == old_presses,
              "type change cannot reuse old held state or invent a raw edge");
        report(0, 0); report(1, 0);
        transport_enable = 0;
        step;
        check(!running && !generated_pressed && !armed, "transport disable stops output");
        transport_enable = 1;
        report(1, 0);
        check(!running && !armed, "re-enable does not resume a stale hold");
        button_index = 4;
        report(32'h10, 0);
        check(raw_pressed && !running && !armed, "button selection change re-baselines held input");
        report(0, 0); report(32'h10, 0);
        check(running, "selected button drives test");
        hold_mode = 0;
        step;
        check(!running && !generated_pressed && !armed, "Off mode stops output");
        report(0, 0); report(32'h10, 0);
        check(!running && !generated_pressed, "Off keeps raw observation without generation");
        hold_mode = 1;
        report(32'h10, 0);
        check(!running && !armed, "enabling Hold requires release/repress");
        report(0, 0); report(32'h10, 0);
        rate_select = 3'd7;
        step;
        check(rate_hz == 0 && !running && !generated_pressed, "invalid rate is safely off");

        // Check all preset average frequencies against a complete second,
        // including 15/30 Hz whose half-period is not an integer clock count.
        for (rate = 0; rate < 5; rate = rate + 1) begin
            case (rate)
                0: expected = 5;
                1: expected = 10;
                2: expected = 15;
                3: expected = 20;
                4: expected = 30;
            endcase
            rate_select = rate;
            report(32'h10, 0);
            check(!running && !armed, "changing rate cannot restart held input");
            report(0, 0);
            clear_history;
            report(32'h10, 0);
            check(running && generated_pressed && generated_count == 1,
                  "preset begins with one generated rising edge");
            repeat (1000000) step;
            check(rate_hz == expected && generated_count == expected + 1 && generated_pressed,
                  "one second has exact preset frequency including initial edge");
        end
        repeat (100000) step;
        check(generated_count == 31, "generated counter saturates instead of wrapping");
        report(0, 0);
        check(!running && !generated_pressed, "release cancels waveform without a trailing pulse");

        // Raw press intervals are measured between newly observed complete
        // reports. Identical reports and invalid gaps cannot fabricate edges.
        hold_mode = 0; button_index = 0;
        report(0, 0); clear_history;
        report(1, 0);
        check(!press_interval_valid && press_count == 1, "first press has no interval");
        report(0, 0);
        repeat (8) step;
        report(1, 0);
        check(press_interval_valid && last_press_interval_us == 10 && press_count == 2,
              "raw rising report interval is ten us");
        report(0, 0);
        repeat (300) step;
        report(1, 0);
        check(last_press_interval_us == 255, "raw interval saturates");
        for (n = 0; n < 40; n = n + 1) begin report(0, 0); report(1, 0); end
        check(press_count == 31 && release_count == 31, "raw edge counters saturate");
        @(negedge clk);
        clear_stats = 1; snapshot_update = 1; buttons = 0;
        step;
        clear_stats = 0; snapshot_update = 0;
        check(press_count == 0 && release_count == 0 && !press_interval_valid &&
              raw_known && !raw_pressed, "clear wins over edge history, still captures live input");
        reset = 1; snapshot_update = 1; buttons = 1;
        step;
        check(!raw_known && !running && !generated_pressed && !armed &&
              press_count == 0 && release_count == 0 && generated_count == 0,
              "explicit reset dominates all events");
        $display("PASS autofire: safe arming, all five rates, raw edges, recovery and saturation");
        $finish;
    end
    initial begin #6000000000; $fatal(1, "autofire test timeout"); end
endmodule
