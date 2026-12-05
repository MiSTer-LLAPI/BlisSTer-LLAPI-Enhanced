`timescale 1ns/1ps
// Test the integration boundary using acknowledged helper states. The actual
// UART/session transport is exercised separately by firmware_link_tb.
module firmware_gate_tb;
    reg clk=0; always #10 clk=~clk;
    reg reset=1, mode=0, quiet=0, linked=0, pending=0, ready=0;
    reg [3:0] actions=0, state=0;
    reg [1:0] target=0, active_port=0;
    reg [7:0] flags=0;
    wire hold_tests, action;
    wire [3:0] disabled;
    wire [2:0] command;
    wire [1:0] command_port;
    integer sent=0;
    llapi_firmware_gate dut (
        .clk(clk),.reset(reset),.request_mode(mode),.actions(actions),
        .target(target),.ports_quiet(quiet),.linked(linked),.pending(pending),
        .command_ready(ready),.state(state),.active_port(active_port),.flags(flags),
        .hold_tests(hold_tests),.menu_disable(disabled),.action(action),
        .command(command),.command_port(command_port)
    );
    always @(posedge clk) if(action) sent=sent+1;
    task ticks(input integer n); repeat(n) @(negedge clk); endtask
    task expect_command(input [3:0] request, input [2:0] code, input [1:0] port);
        begin
            actions=request; #1;
            if(!action || command!==code || command_port!==port)
                $fatal(1,"incorrect command %d / %d",command,command_port);
            ticks(1); actions=0; ticks(1);
        end
    endtask
    task acknowledge(input [3:0] next_state, input [1:0] port);
        begin
            pending=1; ready=0; ticks(3);
            state=next_state; active_port=port; pending=0; ready=1; ticks(3);
        end
    endtask
    initial begin
        ticks(3); reset=0; ticks(2);
        if(hold_tests || action || disabled!==4'hf) $fatal(1,"startup must not operate");
        mode=1; actions=2; ticks(3);
        if(!hold_tests || sent) $fatal(1,"must drain before any command");
        quiet=1; linked=1; ready=1; flags=2; ticks(3);
        if(sent) $fatal(1,"held PREPARE replayed after connection");
        actions=0; ticks(2);
        expect_command(1,1,0); // CHECK is never PREPARE.
        acknowledge(2,0);
        flags=0; actions=2; ticks(2); actions=0; ticks(2);
        if(sent!=1 || !disabled[0]) $fatal(1,"check-only helper must reject PREPARE");
        flags=2; target=3; actions=2; ticks(2); actions=0; ticks(2);
        if(sent!=1) $fatal(1,"invalid target accepted");
        target=2; actions=3; ticks(2); actions=0; ticks(2);
        if(sent!=1) $fatal(1,"multiple action edges accepted");
        expect_command(2,2,3); // Both requested, no automatic flashing.
        mode=0; ticks(5);
        if(!hold_tests) $fatal(1,"old READY state unlocked an unacknowledged prepare");
        acknowledge(1,0); ticks(3);
        if(!hold_tests) $fatal(1,"CHECKING cannot release ports");
        state=3; active_port=1; ticks(2);
        expect_command(4,3,1);
        acknowledge(4,1);
        actions=8; ticks(3); actions=0; ticks(2);
        if(sent!=3 || !disabled[2] || !hold_tests) $fatal(1,"active flash cancelled/released");
        linked=0; ready=0; pending=0; state=0; ticks(20);
        if(!hold_tests) $fatal(1,"link loss released possible active flash");
        linked=1; ready=1; state=5; active_port=1; ticks(3);
        if(!hold_tests) $fatal(1,"release-reset step must stay quiescent");
        expect_command(4,3,1);
        acknowledge(3,2); // P2 requires another explicit confirmation.
        ticks(20);
        if(sent!=4 || !hold_tests) $fatal(1,"second port started automatically");
        expect_command(8,4,0);
        acknowledge(7,0); // Helper reports cancellation as terminal ERROR.
        ticks(3);
        if(hold_tests) $fatal(1,"known cancelled operation did not release mode");
        mode=1; state=0; ticks(3);
        target=0; expect_command(2,2,1); acknowledge(3,1);
        actions=4; #1;
        if(!action) $fatal(1,"fresh confirm unavailable");
        ticks(1); pending=1; ready=0; ticks(3);
        state=5; pending=0; ready=1; ticks(6);
        if(sent!=7) $fatal(1,"held confirm replayed in the next step");
        actions=0; ticks(2); expect_command(4,3,1);
        acknowledge(6,0); mode=0; ticks(4);
        if(hold_tests) $fatal(1,"completed operation remains held");
        $display("PASS: firmware interlock drains ports, gates flash, requires fresh confirmations and retains lock through link loss");
        $finish;
    end
    initial begin #200000; $fatal(1,"firmware gate test timed out"); end
endmodule
