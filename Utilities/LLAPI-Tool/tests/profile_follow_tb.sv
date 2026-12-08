// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module profile_follow_tb;
    reg clk=0;
    always #5 clk=~clk;
    reg reset=1;
    reg [127:0] status=0;
    reg [1:0] source_usb=0,observe_enable=3,report_valid=0,report_update=0;
    reg [1:0][7:0] controller_type=0;
    wire [1:0][5:0] manual_profile;
    wire [1:0] session_changed;
    wire [127:0] status_in;
    wire status_set;
    wire [1:0][5:0] effective_profile;
    integer requests=0;
    reg old_request=0;
    reg [127:0] main_request=0;
    llapi_profile_follow dut(.*);
    genvar p;
    generate for(p=0;p<2;p=p+1)begin: profiles
        llapi_controller_profile guide(
            .controller_type(report_valid[p]?controller_type[p]:8'hff),
            .manual_profile(manual_profile[p]),.legacy_ids(1'b0),
            .detected_name(),.profile_name(),.display_type(),.manual_selected(),
            .known_id(),.layout_kind(),.effective_profile(effective_profile[p])
        );
    end endgenerate
    always @(posedge clk)begin
        old_request<=status_set;
        if(status_set && !old_request)begin
            main_request<=status_in;
            requests<=requests+1;
        end
    end
    task automatic ticks(input integer n);
        repeat(n)@(negedge clk);
    endtask
    task automatic check(input condition,input [767:0] message);
        if(condition!==1'b1)$fatal(1,"%0s manual=%h type=%h effective=%h request=%d",
            message,manual_profile,controller_type,effective_profile,requests);
    endtask
    task automatic packet(input integer port_number,input [7:0] new_type);
        begin
            controller_type[port_number]=new_type;
            report_valid[port_number]=1;
            report_update[port_number]=1;
            ticks(1);
            report_update[port_number]=0;
            ticks(1);
        end
    endtask
    task automatic acknowledge;
        begin
            ticks(3);
            status=main_request;
            ticks(2);
        end
    endtask
    integer before_requests;
    reg [127:0] expected_options;
    initial begin
        ticks(2);reset=0;
        packet(0,17);packet(1,19);
        check(effective_profile[0]==2 && effective_profile[1]==12,
              "Auto must follow independent NES and N64 identities");
        status[44:39]=3;status[50:45]=10;ticks(1);
        packet(0,17);
        check(manual_profile[0]==3 && manual_profile[1]==10 && requests==0,
              "manual guide applies to the current session without transport writes");

        // A disabled port, OSD suspension, firmware hold, or driver handoff
        // invalidates reports intentionally. Reacquire before considering loss.
        observe_enable[0]=0;report_valid[0]=0;ticks(4);
        observe_enable[0]=1;ticks(4);packet(0,17);
        check(manual_profile[0]==3 && requests==0,
              "intentional suspension and same-controller resume must keep manual guide");

        // Preserve persistent settings and suppress momentary command replay.
        status[54:53]=1;status[80]=1;status[75:74]=2;
        status[0]=1;status[2]=1;status[32:30]=7;status[59:58]=3;status[88:85]=15;
        expected_options=status;
        expected_options[44:39]=0;
        expected_options[0]=0;expected_options[2]=0;
        expected_options[32:30]=0;expected_options[59:58]=0;expected_options[88:85]=0;
        controller_type[0]=115;report_update[0]=1;#1;
        check(session_changed[0] && manual_profile[0]==0 && effective_profile[0]==10,
              "hot swap must show new Auto profile immediately before Main acknowledges");
        ticks(1);report_update[0]=0;ticks(4);
        check(status[44:39]==3 && manual_profile[0]==0 && requests==1,
              "stale saved manual selection must remain masked without request flooding");
        check(main_request==expected_options,
              "status request must change only guide and clear momentary T/R actions");
        acknowledge;
        check(status[44:39]==0 && status[50:45]==10 && manual_profile[1]==10,
              "OSD must return P1 to Auto without changing P2 guide");

        status[44:39]=12;ticks(2);
        report_valid[0]=0;ticks(3);
        controller_type[0]=27;report_update[0]=1;ticks(1);report_update[0]=0;
        check(manual_profile[0]==12 && requests==1,
              "invalid or incomplete report must not manufacture a new identity");
        packet(0,115);
        check(manual_profile[0]==0 && effective_profile[0]==10,
              "same-type reconnect after real report loss must expire old manual guide");
        acknowledge;

        // A fresh user override works again after the automatic OSD return.
        status[44:39]=5;ticks(2);
        check(manual_profile[0]==5 && effective_profile[0]==5,
              "fresh explicit manual choice must work after hot swap");
        // Adjacent events must produce distinct rising handshake edges, with
        // the most recent request carrying both unacknowledged resets.
        before_requests=requests;
        controller_type[0]=27;report_update[0]=1;ticks(1);report_update[0]=0;
        controller_type[1]=21;report_update[1]=1;ticks(1);report_update[1]=0;
        ticks(5);
        check(requests==before_requests+2 && main_request[50:39]==0 &&
              effective_profile[0]==3 && effective_profile[1]==6,
              "adjacent dual-port swaps must coalesce reset state without losing handshake");
        acknowledge;

        packet(0,200);
        check(effective_profile[0]==1 && manual_profile[0]==0,
              "unknown ID must select raw fallback rather than previous controller");

        status[44:39]=8;ticks(1);source_usb[0]=1;ticks(4);
        check(manual_profile[0]==0,"changing LLAPI to USB must discard old cable guide");
        acknowledge;
        status[44:39]=58;ticks(4);
        check(manual_profile[0]==0,
              "old saved USB family preset must be ignored for generic input");
        acknowledge;before_requests=requests;
        report_valid[0]=0;ticks(2);packet(0,19);
        observe_enable[0]=0;ticks(2);observe_enable[0]=1;packet(0,27);
        check(manual_profile[0]==0 && requests==before_requests,
              "USB state or OSD changes must keep generic input without invented identity");
        source_usb[0]=0;ticks(4);acknowledge;
        packet(0,17);
        check(effective_profile[0]==2 && status[44:39]==0,
              "returning from USB must follow the newly observed LLAPI controller");
        status[44:39]=63;ticks(4);
        check(manual_profile[0]==0 && effective_profile[0]==2,
              "removed USB family presets must resolve Auto when loaded for LLAPI");
        acknowledge;
        check(status[44:39]==0,"removed preset must be corrected in the OSD as well");
        $display("PASS profile follow: live swap, loss/reconnect, manual expiry, Main delay, pause isolation, dual ports and USB identity limits");
        $finish;
    end
    initial begin #20000;$fatal(1,"profile follow timed out");end
endmodule
