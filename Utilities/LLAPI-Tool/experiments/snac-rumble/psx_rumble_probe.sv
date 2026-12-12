// SPDX-License-Identifier: MIT
// Experimental transaction planner. NOT connected to the USER I/O pins.
// One instance represents one physical PSX port; only an already analog
// (0x73), two-actuator controller with a matching config reply qualifies.
// The transport must serialize transactions, verify ACK and complete/abort
// frames, report the exact received length and preserve session ownership.
// No memory-card, mode-lock or automatic-on-insertion commands.
module psx_rumble_probe #(
    parameter integer CLK_HZ = 50000000,
    parameter integer TEST_MS = 250,
    parameter integer POLL_MS = 2,
    parameter integer FRAME_TIMEOUT_MS = 20
)(
    input wire clk,reset,owned,session_ok,opt_in,request,stop,quiesce,
    input wire [7:0] native_id,large_level,
    input wire small_on,
    output wire cmd_valid,
    input wire cmd_ready,
    output reg [71:0] tx,
    input wire reply_done,reply_ok,
    input wire [4:0] reply_length,
    input wire [71:0] rx,
    output reg [3:0] state=0,
    output reg failed=0, stop_verified=0, motor_possible=0,
    output wire handoff_ok
);
    localparam [3:0] IDLE=0,ENTER=1,TYPE=2,ACT_SMALL=3,ACT_LARGE=4,
        MAP=5,VERIFY_MAP=6,EXIT=7,PRE_ZERO=8,DRIVE=9,ZERO=10,
        RECOVER_EXIT=11,LOCKED=12;
    localparam integer TEST_TICKS=CLK_HZ/1000*TEST_MS;
    localparam integer POLL_TICKS=CLK_HZ/1000*POLL_MS;
    localparam integer TIMEOUT_TICKS=CLK_HZ/1000*FRAME_TIMEOUT_MS;
    reg old_request=0,waiting=0,config_possible=0,started=0;
    reg cancelled=0;
    reg [7:0] level=0;
    reg small_motor=0;
    reg [31:0] elapsed=0,delay_ticks=0,frame_age=0;
    wire permitted=owned && session_ok;
    wire cancel_now=cancelled || stop || quiesce || !opt_in;
    wire expired=started && elapsed>=TEST_TICKS;
    // Once handed to the transport, tx remains stable until a reply. The
    // external transport must snapshot tx on cmd_valid && cmd_ready.
    assign cmd_valid=permitted && !waiting && state>=ENTER && state<=RECOVER_EXIT &&
        (state==ZERO || state==RECOVER_EXIT ||
         (!cancel_now && !(state==DRIVE && expired) &&
          (state!=DRIVE || delay_ticks==0)));
    assign handoff_ok=state==IDLE && !waiting && !config_possible && !motor_possible;
    wire complete=reply_ok && reply_length==9 && rx[7:0]==8'hff && rx[23:16]==8'h5a;
    wire analog_reply=complete && rx[15:8]==8'h73;
    wire config_reply=complete && rx[15:8]==8'hf3;
    // Byte 0 is the least-significant octet.
    always @* begin
        tx=72'h000000000000004201; // normal input poll with zero motors
        case(state)
            ENTER: tx=72'h000000000001004301;
            TYPE: tx=72'h000000000000004501;
            ACT_SMALL,ACT_LARGE: tx=72'h000000000000004601;
            MAP,VERIFY_MAP: tx=72'hffffffff0100004d01;
            EXIT,RECOVER_EXIT: tx=72'h000000000000004301;
            default: begin end
        endcase
        if(state==ACT_LARGE)tx[31:24]=8'h01;
        if(state==DRIVE)begin
            tx[31:24]={7'd0,small_motor};tx[39:32]=level;
        end
    end
    // reset is cold initialization ONLY, not a way to confirm a physical
    // stop. A future integration must use stop/quiesce before any soft reset.
    always @(posedge clk) begin
        old_request<=request;
        if(reset)begin
            state<=IDLE;waiting<=0;config_possible<=0;started<=0;
            cancelled<=0;failed<=0;stop_verified<=0;motor_possible<=0;
            elapsed<=0;delay_ticks<=0;frame_age<=0;
        end else if(!permitted)begin
            // Loss of session cannot prove a stop. Never send another frame
            // to a newly attached device from the old transaction.
            if(state!=IDLE)begin
                state<=LOCKED;failed<=1;stop_verified<=0;
            end
            waiting<=0;cancelled<=1;
        end else if(state==IDLE)begin
            waiting<=0;started<=0;elapsed<=0;delay_ticks<=0;cancelled<=0;
            if(request && !old_request && opt_in && !stop && !quiesce)begin
                stop_verified<=0;
                if(native_id==8'h73 && (small_on || large_level!=0))begin
                    level<=large_level;small_motor<=small_on;failed<=0;
                    state<=ENTER;
                end else failed<=1;
            end
        end else if(state!=LOCKED)begin
            if(cancel_now)cancelled<=1;
            if(started && elapsed<TEST_TICKS)elapsed<=elapsed+1'b1;
            if(delay_ticks!=0)delay_ticks<=delay_ticks-1'b1;
            if(waiting)begin
                if(reply_done)begin
                    waiting<=0;frame_age<=0;
                    case(state)
                        ENTER: if(analog_reply)state<=TYPE;else begin failed<=1;state<=RECOVER_EXIT;end
                        TYPE: if(config_reply && rx[31:24]==8'h01 && rx[47:40]==8'h01)
                            state<=ACT_SMALL;else begin failed<=1;state<=RECOVER_EXIT;end
                        ACT_SMALL: if(config_reply && rx[71:40]==32'h0a000201)
                            state<=ACT_LARGE;else begin failed<=1;state<=RECOVER_EXIT;end
                        ACT_LARGE: if(config_reply && rx[71:40]==32'h14010101)
                            state<=MAP;else begin failed<=1;state<=RECOVER_EXIT;end
                        MAP: if(config_reply)state<=VERIFY_MAP;
                             else begin failed<=1;state<=RECOVER_EXIT;end
                        VERIFY_MAP: if(config_reply && rx[71:24]==48'hffffffff0100)
                            state<=EXIT;else begin failed<=1;state<=RECOVER_EXIT;end
                        EXIT,RECOVER_EXIT: if(config_reply || (state==RECOVER_EXIT && analog_reply))begin
                            config_possible<=0;
                            state<=(state==RECOVER_EXIT || cancel_now)?ZERO:PRE_ZERO;
                        end else begin failed<=1;state<=LOCKED;end
                        PRE_ZERO: if(analog_reply)begin
                            stop_verified<=1;state<=cancel_now?IDLE:DRIVE;
                        end else begin failed<=1;state<=ZERO;end
                        DRIVE: begin
                            if(!analog_reply)begin failed<=1;state<=ZERO;end
                            else if(cancel_now || expired)state<=ZERO;
                            else delay_ticks<=POLL_TICKS-1;
                        end
                        ZERO: if(analog_reply)begin
                            motor_possible<=0;stop_verified<=1;
                            state<=IDLE;
                        end else begin failed<=1;stop_verified<=0;state<=LOCKED;end
                        default: begin failed<=1;state<=LOCKED;end
                    endcase
                end else if(frame_age>=TIMEOUT_TICKS-1)begin
                    // A missing completion means the transport itself is not
                    // reliable; never issue a second overlapping transaction.
                    waiting<=0;failed<=1;stop_verified<=0;state<=LOCKED;
                end else frame_age<=frame_age+1'b1;
            end else if(cmd_valid && cmd_ready)begin
                waiting<=1;frame_age<=0;
                if(state==ENTER)config_possible<=1;
                if(state==DRIVE)begin
                    motor_possible<=1;stop_verified<=0;
                    if(!started)begin started<=1;elapsed<=0;end
                end
            end else if(cmd_valid && !cmd_ready)begin
                if(frame_age>=TIMEOUT_TICKS-1)begin
                    failed<=1;stop_verified<=0;state<=LOCKED;
                end else frame_age<=frame_age+1'b1;
            end else if(cancel_now || (state==DRIVE && expired))begin
                frame_age<=0;
                if(state==ENTER && !config_possible)state<=IDLE;
                else if(state!=ZERO && state!=RECOVER_EXIT)
                    state<=config_possible?RECOVER_EXIT:ZERO;
            end
        end
    end
endmodule
