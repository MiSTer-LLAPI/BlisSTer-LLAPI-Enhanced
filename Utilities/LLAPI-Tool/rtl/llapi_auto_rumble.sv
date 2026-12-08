// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
//
// One bounded automatic rumble request for a newly observed LLAPI session.
// This only requests the existing bounded rumble exercise. It does not
// acknowledge a motor, detect a Rumble Pak, or claim physical actuation.
// USB logical input never provides an identity suitable for this feature.
//
// Qualification needs a fresh report at both ends of a stable interval.
// A transient lost report does not rearm the same session. OSD, firmware,
// source and driver pauses preserve consumption and wait for a fresh report
// on resume before interpreting any loss as a physical disconnection.
// Once queued, an invalid report, Stop, manual request or bounded busy wait
// consumes that intent: it is never replayed on an ordinary recovery.
module llapi_auto_rumble #(
    parameter integer CLK_HZ = 50000000,
    parameter integer QUALIFY_MS = 250,
    parameter integer REARM_MS = 500,
    parameter integer BUSY_TIMEOUT_MS = 500,
    parameter integer NOTICE_MS = 3000
) (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire source_usb,
    input wire observe_enable,
    input wire snapshot_valid,
    input wire snapshot_update,
    input wire [7:0] controller_type,
    input wire legacy_ids,
    input wire manual_test,
    input wire stop,
    input wire busy,
    input wire intentional_pause,
    output wire test_request,
    // 0 none, 1 PSX request, 2 N64 request (Rumble Pak required).
    output reg [1:0] notice_kind = 0,
    output wire notice_active,
    output reg [31:0] request_count = 0
);
    localparam integer QUALIFY_CYCLES_RAW = (CLK_HZ / 1000) * QUALIFY_MS;
    localparam integer REARM_CYCLES_RAW = (CLK_HZ / 1000) * REARM_MS;
    localparam integer BUSY_CYCLES_RAW = (CLK_HZ / 1000) * BUSY_TIMEOUT_MS;
    localparam integer NOTICE_CYCLES_RAW = (CLK_HZ / 1000) * NOTICE_MS;
    localparam integer QUALIFY_CYCLES = QUALIFY_CYCLES_RAW > 0 ? QUALIFY_CYCLES_RAW : 1;
    localparam integer REARM_CYCLES = REARM_CYCLES_RAW > 0 ? REARM_CYCLES_RAW : 1;
    localparam integer BUSY_CYCLES = BUSY_CYCLES_RAW > 0 ? BUSY_CYCLES_RAW : 1;
    localparam integer NOTICE_CYCLES = NOTICE_CYCLES_RAW > 0 ? NOTICE_CYCLES_RAW : 1;
    localparam integer QUALIFY_BITS = $clog2(QUALIFY_CYCLES + 1);
    localparam integer REARM_BITS = $clog2(REARM_CYCLES + 1);
    localparam integer BUSY_BITS = $clog2(BUSY_CYCLES + 1);
    localparam integer NOTICE_BITS = $clog2(NOTICE_CYCLES + 1);

    wire psx_analog = controller_type == 8'd115 || controller_type == 8'd119 ||
        controller_type == 8'd121 || (legacy_ids &&
        (controller_type == 8'd11 || controller_type == 8'd12));
    wire psx_family = psx_analog || controller_type == 8'd65;
    wire [1:0] current_kind = controller_type == 8'd19 ? 2'd2 :
        psx_analog ? 2'd1 : 2'd0;
    // PSX mode/pressure changes are not evidence of a new physical pad.
    // Digital PSX shares the session identity but is never rumble eligible.
    wire [7:0] current_key = psx_family ? 8'd115 : controller_type;
    wire paused = source_usb || !observe_enable || intentional_pause;
    wire present = snapshot_valid && controller_type != 8'd0 && controller_type != 8'd255;
    wire report = present && snapshot_update;

    reg session_seen = 0, candidate_seen = 0, consumed = 0;
    // Keep an accepted identity across qualification and intentional pauses.
    // Stop/manual can own that observed session without consuming a future
    // first attachment on a port which has never supplied an identity.
    reg observed_seen = 0;
    reg [7:0] session_key = 0, candidate_key = 0, observed_key = 0;
    reg [1:0] candidate_kind = 0;
    reg await_resume = 1, pending = 0, request_pulse = 0;
    reg [QUALIFY_BITS-1:0] qualify_timer = 0;
    reg [REARM_BITS-1:0] loss_timer = 0;
    reg [BUSY_BITS-1:0] busy_timer = 0;
    reg [NOTICE_BITS-1:0] notice_timer = 0;
    wire candidate_matches = candidate_seen && candidate_key == current_key &&
        candidate_kind == current_kind;
    wire qualified_report = report && candidate_matches &&
        qualify_timer >= QUALIFY_CYCLES - 1;
    wire changed_session = session_seen && session_key != current_key;

    // A control/pause that arrives after queuing can still suppress the pulse
    // before the downstream rumble engine samples it on the next clock.
    assign test_request = request_pulse && !reset && enable && !paused &&
        present && !manual_test && !stop;
    assign notice_active = notice_timer != 0 && !source_usb;

    always @(posedge clk) begin
        request_pulse <= 0;
        if (notice_timer != 0) notice_timer <= notice_timer - 1'b1;
        if (!paused && report) begin
            observed_seen <= 1;
            observed_key <= current_key;
        end

        if (reset) begin
            session_seen <= 0;
            candidate_seen <= 0;
            observed_seen <= 0;
            session_key <= 0;
            candidate_key <= 0;
            observed_key <= 0;
            candidate_kind <= 0;
            consumed <= 0;
            await_resume <= 1;
            pending <= 0;
            qualify_timer <= 0;
            loss_timer <= 0;
            busy_timer <= 0;
            notice_kind <= 0;
            notice_timer <= 0;
            request_count <= 0;
        end else if (manual_test || stop) begin
            // Explicit controls own this observed session, including while
            // qualification or a busy wait is still in progress. An empty
            // port with no remembered identity has no session to consume.
            pending <= 0;
            candidate_seen <= 0;
            qualify_timer <= 0;
            busy_timer <= 0;
            notice_timer <= 0;
            if (!paused && present) begin
                consumed <= 1;
                session_seen <= 1;
                session_key <= current_key;
                observed_seen <= 1;
                observed_key <= current_key;
                await_resume <= 0;
            end else if (session_seen) begin
                // A paused or invalid report cannot promote a transient ID
                // over an established session. Keep its consumed identity.
                consumed <= 1;
            end else if (observed_seen) begin
                consumed <= 1;
                session_seen <= 1;
                session_key <= observed_key;
            end else begin
                consumed <= 0;
            end
        end else if (paused) begin
            await_resume <= 1;
            candidate_seen <= 0;
            qualify_timer <= 0;
            loss_timer <= 0;
            busy_timer <= 0;
            pending <= 0;
            // consumed was set when pending was created and is preserved.
        end else if (await_resume) begin
            loss_timer <= 0;
            qualify_timer <= 0;
            pending <= 0;
            busy_timer <= 0;
            candidate_seen <= 0;
            if (report) begin
                await_resume <= 0;
                candidate_seen <= 1;
                candidate_key <= current_key;
                candidate_kind <= current_kind;
            end
        end else if (!present) begin
            candidate_seen <= 0;
            qualify_timer <= 0;
            busy_timer <= 0;
            pending <= 0;
            if (loss_timer < REARM_CYCLES - 1)
                loss_timer <= loss_timer + 1'b1;
            else begin
                session_seen <= 0;
                observed_seen <= 0;
                observed_key <= 0;
                consumed <= 0;
                notice_timer <= 0;
            end
        end else begin
            loss_timer <= 0;
            if (!candidate_matches) begin
                qualify_timer <= 0;
                candidate_seen <= 0;
                if (report) begin
                    candidate_seen <= 1;
                    candidate_key <= current_key;
                    candidate_kind <= current_kind;
                end
            end else if (qualify_timer < QUALIFY_CYCLES - 1)
                qualify_timer <= qualify_timer + 1'b1;

            if (pending) begin
                if (!enable || current_kind == 0 || current_key != session_key ||
                    !candidate_matches || busy_timer >= BUSY_CYCLES - 1) begin
                    pending <= 0;
                    busy_timer <= 0;
                end else if (report && !busy) begin
                    pending <= 0;
                    busy_timer <= 0;
                    request_pulse <= 1;
                    notice_kind <= current_kind;
                    notice_timer <= NOTICE_CYCLES;
                    if (request_count != 32'hffffffff) request_count <= request_count + 1'b1;
                end else busy_timer <= busy_timer + 1'b1;
            end else if (qualified_report) begin
                if (!session_seen || changed_session) begin
                    session_seen <= 1;
                    session_key <= current_key;
                    if (changed_session) begin
                        consumed <= 0;
                        notice_timer <= 0;
                    end
                end
                if (enable && current_kind != 0 && (!consumed || changed_session)) begin
                    consumed <= 1;
                    busy_timer <= 0;
                    if (busy) pending <= 1;
                    else begin
                        request_pulse <= 1;
                        notice_kind <= current_kind;
                        notice_timer <= NOTICE_CYCLES;
                        if (request_count != 32'hffffffff) request_count <= request_count + 1'b1;
                    end
                end
            end
        end
    end
endmodule
