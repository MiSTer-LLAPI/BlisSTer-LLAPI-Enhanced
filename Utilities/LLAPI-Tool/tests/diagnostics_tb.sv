`timescale 1ns/1ps
// Passive-monitor contract tests; deliberately narrow counters exercise overflow.
module diagnostics_tb;
    reg clk = 0;
    always #250 clk = ~clk; // 2 MHz: two clocks per microsecond.
    reg reset = 1, clear_stats = 0, transport_enable = 0;
    reg snapshot_valid = 0, snapshot_update = 0, link_fault = 0;
    reg [1:0] fault_reason = 0;
    reg type_changed = 0;
    reg [7:0] controller_type = 0, modes = 0;
    reg [31:0] buttons = 0;
    reg [71:0] analog = 0;
    reg modes_valid = 0;
    wire enabled, valid, report_seen, interval_valid, fault_seen;
    wire [4:0] age_us, last_interval_us, max_interval_us;
    wire [3:0] report_count, fault_count, timeout_count, rejected_count;
    wire [3:0] receive_timeout_count, type_change_count;
    wire [1:0] last_fault_reason;
    wire [7:0] captured_type, captured_modes;
    wire [31:0] captured_buttons;
    wire [71:0] captured_analog;
    wire captured_modes_valid;

    llapi_port_diagnostics #(.CLK_HZ(2000000), .TIME_WIDTH(5), .COUNT_WIDTH(4)) dut (.*);

    task automatic step;
        begin @(posedge clk); #1; end
    endtask

    task automatic check(input condition, input [511:0] message);
        begin
            if (condition !== 1'b1) begin
                $display("FAIL: %0s", message);
                $fatal(1);
            end
        end
    endtask

    task automatic report(input [7:0] kind, input [31:0] keys,
                          input [71:0] axes, input changed);
        begin
            @(negedge clk);
            snapshot_valid = 1; snapshot_update = 1;
            controller_type = kind; buttons = keys; analog = axes;
            type_changed = changed;
            step;
            snapshot_update = 0; type_changed = 0;
        end
    endtask

    task automatic fault(input [1:0] reason);
        begin
            @(negedge clk); link_fault = 1; fault_reason = reason;
            step; link_fault = 0;
        end
    endtask

    integer n;
    reg [4:0] previous_age;
    initial begin
        step;
        check(!enabled && !valid && !report_seen && !interval_valid, "reset flags");
        check(age_us == 0 && report_count == 0 && fault_count == 0, "reset counters");
        check(captured_buttons == 0 && captured_analog == 0 && !fault_seen, "reset snapshot/history");
        reset = 0; transport_enable = 1;
        repeat (6) step;
        check(enabled && !valid && age_us == 0 && !report_seen, "no invented report or age");
        snapshot_valid = 1;
        step;
        check(!valid, "valid input alone cannot validate an uncaptured snapshot");

        report(8'h1b, 32'h13579bdf, 72'h0123456789abcdef80, 0);
        check(valid && report_seen && report_count == 1 && age_us == 0, "first report captured");
        check(!interval_valid && max_interval_us == 0, "first report has no fabricated interval");
        check(captured_type == 8'h1b && captured_buttons == 32'h13579bdf &&
              captured_analog == 72'h0123456789abcdef80, "snapshot fields captured together");
        controller_type = 8'hff; buttons = 32'hffffffff; analog = 0;
        step;
        check(captured_type == 8'h1b && captured_buttons == 32'h13579bdf &&
              captured_analog == 72'h0123456789abcdef80, "unpublished input changes ignored");
        step;
        check(age_us == 1, "age counts complete microseconds");
        modes = 8'ha5; modes_valid = 1;
        step;
        check(captured_modes_valid && captured_modes == 8'ha5, "late modes do not require new report");
        repeat (4) step;
        report(8'h1b, 32'h2468ace0, 72'h112233445566778899, 0);
        check(interval_valid && last_interval_us == 4 && max_interval_us == 4,
              "eight-clock interreport interval is four us");
        step;
        report(8'h1b, 32'h01020304, 72'h998877665544332211, 0);
        check(last_interval_us == 1 && max_interval_us == 4, "last interval updates and maximum persists");

        snapshot_valid = 0;
        fault(1);
        check(!valid && report_seen && !interval_valid, "loss invalidates live state, not history");
        check(fault_count == 1 && timeout_count == 1 && last_fault_reason == 1 && fault_seen,
              "timeout classified and retained");
        check(captured_buttons == 32'h01020304 && !captured_modes_valid, "loss retains last raw snapshot");
        repeat (6) step;
        previous_age = age_us;
        transport_enable = 0;
        snapshot_valid = 1; snapshot_update = 1; type_changed = 1; link_fault = 1;
        controller_type = 8'h41; buttons = 0;
        step;
        snapshot_update = 0; type_changed = 0; link_fault = 0;
        check(!enabled && !valid && report_count == 3 && fault_count == 1 &&
              type_change_count == 0, "disabled transport ignores spurious telemetry");
        check(age_us >= previous_age && captured_type == 8'h1b, "disable preserves age and data");
        snapshot_valid = 0; transport_enable = 1;
        step;
        snapshot_valid = 1;
        step;
        check(!valid, "reconnect needs a new complete captured report");
        report(8'h1b, 32'h1234, 72'h1234567890abcdef12, 0);
        check(valid && !interval_valid && age_us == 0 && report_count == 4,
              "same-type reconnect establishes new baseline");
        repeat (5) step;
        report(8'h1b, 32'h5678, 72'hfedcba098765432123, 0);
        check(last_interval_us == 3 && max_interval_us == 4, "reconnected reports resume timing");
        fault(2);
        check(valid && interval_valid && rejected_count == 1 && fault_count == 2,
              "auxiliary fault does not invalidate good report");
        fault(3);
        check(receive_timeout_count == 1 && fault_count == 3, "receive timeout classification");
        fault(0);
        check(fault_count == 4 && timeout_count == 1 && rejected_count == 1 &&
              receive_timeout_count == 1 && last_fault_reason == 0,
              "unknown reason counted without invented classification");
        modes_valid = 0;
        report(8'h41, 32'h80000001, 72'h808080808080808080, 1);
        check(type_change_count == 1 && !interval_valid && max_interval_us == 4,
              "direct type change starts a fresh timing segment");

        @(negedge clk);
        clear_stats = 1; snapshot_update = 1; type_changed = 1; link_fault = 1;
        controller_type = 8'h0b; buttons = 32'habcdef01; analog = 72'h102030405060708090;
        step;
        clear_stats = 0; snapshot_update = 0; type_changed = 0; link_fault = 0;
        check(valid && report_seen && age_us == 0 && captured_type == 8'h0b &&
              captured_buttons == 32'habcdef01, "stats clear preserves same-cycle live snapshot");
        check(report_count == 0 && fault_count == 0 && type_change_count == 0 &&
              timeout_count == 0 && rejected_count == 0 && receive_timeout_count == 0 &&
              !fault_seen && !interval_valid && last_interval_us == 0 && max_interval_us == 0,
              "stats clear dominates simultaneous history events");
        repeat (3) step;
        previous_age = age_us;
        clear_stats = 1; step; clear_stats = 0;
        check(age_us >= previous_age && valid && report_seen, "clearing stats does not restart live age");
        report(8'h0b, 32'h1, 0, 0);
        check(!interval_valid && report_count == 1, "first report after clear starts baseline");

        for (n = 0; n < 20; n = n + 1) begin
            @(negedge clk);
            snapshot_update = 1; type_changed = 1; link_fault = 1; fault_reason = 1;
            step;
        end
        snapshot_update = 0; type_changed = 0; link_fault = 0;
        check(report_count == 15 && fault_count == 15 && timeout_count == 15 &&
              type_change_count == 15, "event counters saturate");
        for (n = 0; n < 20; n = n + 1) fault(2);
        for (n = 0; n < 20; n = n + 1) fault(3);
        check(fault_count == 15 && rejected_count == 15 && receive_timeout_count == 15,
              "all fault counters saturate independently");
        repeat (80) step;
        check(age_us == 31, "age saturates without wrapping");
        report(8'h0b, 32'h2, 0, 0);
        check(age_us == 0 && interval_valid && last_interval_us == 31 && max_interval_us == 31,
              "saturated elapsed interval is reported, then age restarts");
        reset = 1; clear_stats = 1; snapshot_update = 1; link_fault = 1;
        step;
        check(!valid && !report_seen && report_count == 0 && fault_count == 0 &&
              age_us == 0 && captured_type == 0 && captured_buttons == 0 && !fault_seen,
              "explicit reset dominates all concurrent events");
        $display("PASS diagnostics: snapshot integrity, timing, recovery, clear/reset priority, saturation");
        $finish;
    end

    initial begin #2000000; $fatal(1, "diagnostics test timeout"); end
endmodule
