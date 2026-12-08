// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module auto_rumble_tb;
    reg clk = 0;
    always #10 clk = ~clk;
    reg reset = 1;
    reg [1:0] enable = 2'b11, source_usb = 0, observe_enable = 2'b11;
    reg [1:0] snapshot_valid = 0, reporting = 0, legacy_ids = 0;
    reg [1:0] manual_test = 0, stop = 0, busy = 0, intentional_pause = 0;
    reg [1:0][7:0] controller_type = 0;
    wire [1:0] test_request, notice_active;
    wire [1:0][1:0] notice_kind;
    wire [1:0][31:0] request_count;
    integer clocks = 0;
    always @(negedge clk) clocks <= clocks + 1;
    // At CLK_HZ=1000 each clock represents one millisecond. Fresh controller
    // reports arrive every 20 ms; valid cached state is distinct from updates.
    wire [1:0] snapshot_update = reporting & {2{clocks % 20 == 0}};
    integer pulses [0:1];
    reg [1:0] previous_request = 0;
    integer n;
    genvar p;
    generate for (p=0; p<2; p=p+1) begin: ports
        llapi_auto_rumble #(.CLK_HZ(1000)) dut (
            .clk(clk), .reset(reset), .enable(enable[p]), .source_usb(source_usb[p]),
            .observe_enable(observe_enable[p]), .snapshot_valid(snapshot_valid[p]),
            .snapshot_update(snapshot_update[p]), .controller_type(controller_type[p]),
            .legacy_ids(legacy_ids[p]), .manual_test(manual_test[p]), .stop(stop[p]),
            .busy(busy[p]), .intentional_pause(intentional_pause[p]),
            .test_request(test_request[p]), .notice_kind(notice_kind[p]),
            .notice_active(notice_active[p]), .request_count(request_count[p])
        );
    end endgenerate

    always @(posedge clk) begin
        previous_request <= test_request;
        for (n=0; n<2; n=n+1) begin
            if (reset) pulses[n] <= 0;
            else if (test_request[n]) begin
                pulses[n] <= pulses[n] + 1;
                if (previous_request[n]) $fatal(1,"automatic request exceeded one clock");
                if (source_usb[n] || !enable[n] || !observe_enable[n] ||
                    intentional_pause[n] || !snapshot_valid[n] || manual_test[n] || stop[n])
                    $fatal(1,"automatic request escaped a suppression control");
            end
        end
    end

    task automatic ticks(input integer count);
        begin repeat (count) @(negedge clk); #1; end
    endtask

    task automatic fresh;
        begin
            reset = 1;
            enable = 2'b11; source_usb = 0; observe_enable = 2'b11;
            snapshot_valid = 0; reporting = 0; legacy_ids = 0;
            manual_test = 0; stop = 0; busy = 0; intentional_pause = 0;
            controller_type = 0;
            ticks(3); reset = 0; ticks(2);
        end
    endtask

    task automatic attach(input integer port, input [7:0] id);
        begin
            controller_type[port] = id;
            snapshot_valid[port] = 1;
            reporting[port] = 1;
        end
    endtask

    task automatic count_is(input integer port, input integer expected);
        begin
            if (pulses[port] != expected || request_count[port] != expected)
                $fatal(1,"port %0d expected %0d request(s), observed pulses=%0d counter=%0d",
                    port, expected, pulses[port], request_count[port]);
        end
    endtask

    task automatic disconnect(input integer port);
        begin snapshot_valid[port] = 0; reporting[port] = 0; ticks(600); end
    endtask

    task automatic explicit_control(input integer port, input bit manual);
        begin
            if (manual) manual_test[port] = 1;
            else stop[port] = 1;
            ticks(1);
            manual_test[port] = 0;
            stop[port] = 0;
        end
    endtask

    reg [7:0] psx_ids [0:4];
    reg [7:0] rumble_ids [0:1];
    integer i, j;
    initial begin
        psx_ids[0]=115; psx_ids[1]=119; psx_ids[2]=121;
        psx_ids[3]=11; psx_ids[4]=12;
        rumble_ids[0]=115; rumble_ids[1]=19;

        fresh();
        ticks(900);
        count_is(0,0); count_is(1,0);
        // A connected-looking cached state with no fresh report is insufficient.
        attach(0,19); reporting[0] = 0; ticks(900); count_is(0,0);
        reporting[0] = 1; ticks(240); count_is(0,0);
        ticks(80); count_is(0,1);
        if (!notice_active[0] || notice_kind[0] != 2)
            $fatal(1,"N64 request notice missing");
        ticks(3200); count_is(0,1);
        if (notice_active[0]) $fatal(1,"request notice did not expire");

        // Stop/manual on a never-observed empty port cannot consume a future
        // first attachment. The same holds after an observed >=500 ms loss.
        for (i=0;i<2;i=i+1) begin
            for (j=0;j<2;j=j+1) begin
                fresh(); explicit_control(0,i != 0); ticks(700);
                attach(0,rumble_ids[j]); ticks(240); count_is(0,0);
                ticks(80); count_is(0,1);
                disconnect(0); explicit_control(0,i != 0); ticks(700);
                attach(0,rumble_ids[j]); ticks(240); count_is(0,1);
                ticks(80); count_is(0,2);

                // Loss also expires an identity observed before qualification.
                fresh(); attach(0,rumble_ids[j]); ticks(100);
                disconnect(0); explicit_control(0,i != 0);
                attach(0,rumble_ids[j]); ticks(320); count_is(0,1);

                // A control held through reset while empty has no pad to own.
                fresh(); reset = 1;
                if (i != 0) manual_test[0] = 1;
                else stop[0] = 1;
                ticks(3); reset = 0; ticks(40);
                manual_test[0] = 0; stop[0] = 0;
                attach(0,rumble_ids[j]); ticks(240); count_is(0,0);
                ticks(80); count_is(0,1);
            end
        end

        // All supported PSX IDs work, while old IDs require the explicit alias.
        for (i=0;i<5;i=i+1) begin
            fresh(); legacy_ids[0] = i >= 3;
            attach(0,psx_ids[i]); ticks(240); count_is(0,0);
            ticks(80); count_is(0,1);
            if (!notice_active[0] || notice_kind[0] != 1)
                $fatal(1,"PSX request notice missing for ID %0d",psx_ids[i]);
        end
        fresh(); attach(0,11); attach(1,12); ticks(800);
        count_is(0,0); count_is(1,0);
        fresh(); attach(0,65); ticks(600); count_is(0,0);
        // Digital to analog needs its own stable capability interval.
        attach(0,115); ticks(240); count_is(0,0); ticks(80); count_is(0,1);
        // Analog/pressure modes of one PSX family cannot manufacture attaches.
        attach(0,121); ticks(350); count_is(0,1);
        attach(0,65); ticks(350); count_is(0,1);
        attach(0,119); ticks(350); count_is(0,1);

        // A different family is a new session only after qualification.
        attach(0,19); ticks(240); count_is(0,1); ticks(80); count_is(0,2);
        // One transient type and one short report loss cannot rearm the pad.
        attach(0,3); ticks(80); attach(0,19); ticks(350); count_is(0,2);
        snapshot_valid[0] = 0; ticks(40);
        snapshot_valid[0] = 1; ticks(350); count_is(0,2);
        // Observed disconnection for >=500 ms permits the same ID again.
        disconnect(0); attach(0,19); ticks(320); count_is(0,3);

        // Intentional pauses and USB selection are not physical loss evidence.
        intentional_pause[0] = 1; snapshot_valid[0] = 0; ticks(1500);
        intentional_pause[0] = 0; ticks(1000);  // Reacquisition still has no report.
        attach(0,19); ticks(350); count_is(0,3);
        observe_enable[0] = 0; snapshot_valid[0] = 0; ticks(1000);
        observe_enable[0] = 1; attach(0,19); ticks(350); count_is(0,3);
        source_usb[0] = 1; attach(0,115); ticks(1000); count_is(0,3);
        if (notice_active[0]) $fatal(1,"LLAPI notice shown on USB input");
        source_usb[0] = 0; attach(0,19); ticks(350); count_is(0,3);
        enable[0] = 0; ticks(600); enable[0] = 1; ticks(350); count_is(0,3);

        // Stop Both owns the observed P1 session, while an empty P2 can still
        // qualify its first controller after the action has been released.
        fresh(); attach(0,19); ticks(100);
        stop = 2'b11; ticks(1); stop = 0;
        attach(1,115); ticks(320); count_is(0,0); count_is(1,1);

        // Explicit Stop suppresses pending auto qualification for that session.
        fresh(); attach(0,115); ticks(100);
        stop[0] = 1; ticks(1); stop[0] = 0;
        ticks(600); count_is(0,0);
        attach(0,19); ticks(320); count_is(0,1);
        // This N64 stays observable while Stop is held after reset, so that
        // observed session remains consumed when Stop is released.
        reset = 1; stop[0] = 1; ticks(3); reset = 0; ticks(3);
        stop[0] = 0; attach(0,19); ticks(600); count_is(0,0);
        disconnect(0); attach(0,19); ticks(320); count_is(0,1);

        // Manual control held across reset also owns a still-observed N64.
        fresh(); attach(0,19); ticks(100);
        reset = 1; manual_test[0] = 1; ticks(3); reset = 0; ticks(3);
        manual_test[0] = 0; ticks(600); count_is(0,0);
        disconnect(0); attach(0,19); ticks(320); count_is(0,1);

        // Remember the identity observed before qualification, even when a
        // pause clears live reports and the candidate timer. Stop/manual then
        // owns that identity, not whichever controller first appears later.
        for (i=0;i<2;i=i+1) begin
            for (j=0;j<3;j=j+1) begin
                fresh(); attach(0,115); ticks(100);
                case (j)
                    0: intentional_pause[0] = 1;
                    1: observe_enable[0] = 0;
                    2: source_usb[0] = 1;
                endcase
                snapshot_valid[0] = 0; reporting[0] = 0; ticks(700);
                explicit_control(0,i != 0);
                intentional_pause[0] = 0; observe_enable[0] = 1; source_usb[0] = 0;
                ticks(700); attach(0,115); ticks(350); count_is(0,0);
                disconnect(0); attach(0,115); ticks(320); count_is(0,1);

                // A new family directly after that pause must qualify normally.
                fresh(); attach(0,115); ticks(100);
                case (j)
                    0: intentional_pause[0] = 1;
                    1: observe_enable[0] = 0;
                    2: source_usb[0] = 1;
                endcase
                snapshot_valid[0] = 0; reporting[0] = 0; ticks(700);
                explicit_control(0,i != 0);
                intentional_pause[0] = 0; observe_enable[0] = 1; source_usb[0] = 0;
                attach(0,19); ticks(240); count_is(0,0);
                ticks(80); count_is(0,1);
            end
        end

        // A transient ID followed by pause + Stop/manual cannot replace an
        // already established, consumed identity and replay its rumble test.
        for (i=0;i<2;i=i+1) begin
            for (j=0;j<3;j=j+1) begin
                fresh(); attach(0,115); ticks(320); count_is(0,1);
                attach(0,3); ticks(80);
                case (j)
                    0: intentional_pause[0] = 1;
                    1: observe_enable[0] = 0;
                    2: source_usb[0] = 1;
                endcase
                snapshot_valid[0] = 0; reporting[0] = 0; ticks(30);
                explicit_control(0,i != 0);
                intentional_pause[0] = 0; observe_enable[0] = 1; source_usb[0] = 0;
                attach(0,115); ticks(350); count_is(0,1);
                disconnect(0); attach(0,115); ticks(320); count_is(0,2);
            end
        end

        // A transient invalid report during initial qualification must not
        // erase the identity consumed by an explicit control either.
        for (i=0;i<2;i=i+1) begin
            fresh(); attach(0,115); ticks(100);
            snapshot_valid[0] = 0; reporting[0] = 0; ticks(40);
            explicit_control(0,i != 0);
            attach(0,115); ticks(350); count_is(0,0);
            attach(0,19); ticks(320); count_is(0,1);
        end

        // A manual test owns the session even when auto was disabled initially.
        fresh(); enable[0] = 0; attach(0,115); ticks(100);
        manual_test[0] = 1; ticks(1); manual_test[0] = 0;
        enable[0] = 1; ticks(600); count_is(0,0);
        disconnect(0); attach(0,115); ticks(320); count_is(0,1);

        // Busy waiting is bounded; port 2 can independently request its test.
        fresh(); busy[0] = 1; attach(0,19); attach(1,115); ticks(350);
        count_is(0,0); count_is(1,1);
        busy[0] = 0; ticks(60); count_is(0,1); count_is(1,1);
        fresh(); busy[0] = 1; attach(0,19); ticks(900);
        busy[0] = 0; ticks(500); count_is(0,0);
        disconnect(0); attach(0,19); ticks(320); count_is(0,1);

        // A pending request lost to an error, manual test, Stop or pause is
        // consumed rather than replayed when the link / busy state recovers.
        for (i=0;i<4;i=i+1) begin
            fresh(); busy[0] = 1; attach(0,115); ticks(350);
            case(i)
                0: snapshot_valid[0] = 0;
                1: manual_test[0] = 1;
                2: stop[0] = 1;
                3: intentional_pause[0] = 1;
            endcase
            ticks(5);
            snapshot_valid[0] = 1; manual_test[0] = 0; stop[0] = 0;
            intentional_pause[0] = 0; busy[0] = 0;
            ticks(600); count_is(0,0);
            disconnect(0); attach(0,115); ticks(320); count_is(0,1);
        end

        // Starting with auto Off or USB selected cannot send a request.
        fresh(); enable[0] = 0; source_usb[1] = 1;
        attach(0,19); attach(1,115); ticks(1000);
        count_is(0,0); count_is(1,0);
        enable[0] = 1; ticks(60); count_is(0,1); count_is(1,0);

        $display("PASS: automatic LLAPI rumble requests, identity qualification, bounded suppression and per-port notices (no physical ACK claim)");
        $finish;
    end

    initial begin #2000000; $fatal(1,"automatic rumble regression timeout"); end
endmodule
