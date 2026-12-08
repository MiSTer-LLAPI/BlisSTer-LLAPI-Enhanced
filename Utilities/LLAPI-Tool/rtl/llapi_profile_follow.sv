// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// A manual guide belongs to the currently observed controller session.
// On a new LLAPI type, a real lost-report segment, or a source change, return
// to Auto locally at once and request the same change through Main's status
// handshake. An ordinary pause/driver switch is not a physical disconnect.
// Official Main does not expose USB identity/presence here: never infer a USB
// attachment from a neutral state, an input change, or opening the OSD.
module llapi_profile_follow (
    input wire clk, reset,
    input wire [127:0] status,
    input wire [1:0] source_usb, observe_enable, report_valid, report_update,
    input wire [1:0][7:0] controller_type,
    output wire [1:0][5:0] manual_profile,
    output wire [1:0] session_changed,
    output reg [127:0] status_in = 0,
    output reg status_set = 0
);
    wire [1:0][5:0] requested_profile = {status[50:45],status[44:39]};
    reg [1:0] previous_source = 0;
    reg [1:0] identity_seen = 0, segment_lost = 0, await_resume = 2'b11;
    reg [1:0][7:0] previous_type = 0;
    reg [1:0] clear_pending = 0, request_queue = 0;
    reg [1:0][5:0] cleared_profile = 0;
    wire [1:0] source_changed = source_usb ^ previous_source;
    wire [1:0] accepted = observe_enable & report_valid & report_update & ~source_usb;
    wire [1:0] expire_manual, pending_current, clear_now, unsupported_selection;

    genvar p;
    generate for (p=0; p<2; p=p+1) begin: ports
        assign session_changed[p] = !reset && (source_changed[p] ||
            (accepted[p] && identity_seen[p] &&
             (controller_type[p] != previous_type[p] || segment_lost[p])));
        // The live selector now contains Auto and LLAPI guides 1..56. Old USB
        // family presets 57..63 are migration values, never physical identity.
        // USB always uses Main's one generic logical pad layout.
        assign unsupported_selection[p] = source_usb[p] || requested_profile[p] > 56;
        assign expire_manual[p] = !reset && requested_profile[p] != 0 &&
            (session_changed[p] || (unsupported_selection[p] && !pending_current[p]));
        // A later explicit OSD selection wins over an unacknowledged old
        // override. Keeping the old guide masked does not depend on Main's
        // polling latency and does not manufacture another request each clk.
        assign pending_current[p] = clear_pending[p] &&
            requested_profile[p] == cleared_profile[p] && requested_profile[p] != 0;
        assign manual_profile[p] = (source_usb[p] || unsupported_selection[p] ||
                                    session_changed[p] || pending_current[p]) ?
                                    6'd0 : requested_profile[p];
    end endgenerate
    assign clear_now = request_queue | expire_manual;

    integer n;
    always @(posedge clk) begin
        status_set <= 0;
        previous_source <= source_usb;
        if (reset) begin
            identity_seen <= 0;
            segment_lost <= 0;
            await_resume <= 2'b11;
            previous_type <= 0;
            clear_pending <= 0;
            cleared_profile <= 0;
            request_queue <= 0;
            status_in <= 0;
        end else begin
            for (n=0; n<2; n=n+1) begin
                if (!pending_current[n]) clear_pending[n] <= 0;
                if (expire_manual[n]) begin
                    clear_pending[n] <= 1;
                    cleared_profile[n] <= requested_profile[n];
                end
                if (source_changed[n] || source_usb[n]) begin
                    identity_seen[n] <= 0;
                    segment_lost[n] <= 0;
                    await_resume[n] <= 1;
                end else if (!observe_enable[n]) begin
                    // Reacquiring the same type after an intentional pause
                    // preserves the guide; a different type still expires it.
                    segment_lost[n] <= 0;
                    await_resume[n] <= 1;
                end else begin
                    if (identity_seen[n] && !await_resume[n] && !report_valid[n])
                        segment_lost[n] <= 1;
                    if (accepted[n]) begin
                        identity_seen[n] <= 1;
                        previous_type[n] <= controller_type[n];
                        segment_lost[n] <= 0;
                        await_resume[n] <= 0;
                    end
                end
            end

            // Main samples a rising status_set edge. Leave a low cycle between
            // requests; coalesce simultaneous/adjacent events from both ports.
            request_queue <= clear_now;
            if (!status_set && |clear_now) begin
                status_set <= 1;
                request_queue <= 0;
                status_in <= status;
                if (clear_now[0] || pending_current[0]) status_in[44:39] <= 0;
                if (clear_now[1] || pending_current[1]) status_in[50:45] <= 0;
                // T/R controls are momentary events, not persistent options.
                // An asynchronous status round trip must never replay one.
                status_in[0] <= 0;
                status_in[2] <= 0;
                status_in[32:30] <= 0;
                status_in[59:58] <= 0;
                status_in[88:85] <= 0;
            end
        end
    end
endmodule
