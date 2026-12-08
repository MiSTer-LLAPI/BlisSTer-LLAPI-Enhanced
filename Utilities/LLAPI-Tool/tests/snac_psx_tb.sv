`timescale 1ns/1ps
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Ricardo Saraiva
// Independent pin-level PSX peripheral model: no DUT internals are forced.
module snac_psx_tb;
    localparam [71:0] NEUTRAL = 72'hFF_80_80_00_00_80_80_80_80;
    reg clk=0, reset=1, enable=0, quiesce=0;
    always #10 clk=~clk;
    reg [1:0] port_enable=2'b11;
    reg [1:0][15:0] rumble_request=0;
    wire [6:0] user_out;
    reg [6:0] peripheral_release=7'h7f;
    wire [6:0] user_in=user_out & peripheral_release;
    wire busy, quiet;
    wire [1:0] update, valid, fault, presence_known, supported_ports, rumble_supported;
    wire [1:0][1:0] fault_code;
    wire [1:0][31:0] buttons;
    wire [1:0][71:0] analog;
    wire [1:0][7:0] device_id;
    wire [1:0][63:0] native_report;
    llapi_snac_psx dut(.*);

    reg connected [0:1];
    reg [7:0] pad_id [0:1];
    reg [15:0] switches [0:1]; // active low, native PSX order
    reg [7:0] lx [0:1],ly [0:1],rx [0:1],ry [0:1],lt [0:1],rt [0:1];
    integer bad_mode [0:1]; // 1 bad5A,2 truncated ACK,3 badFF,4 stuckACK,5 shortACK
    integer frame_count [0:1], update_count [0:1], fault_count [0:1];
    integer bytes_checked=0, clock_edges_checked=0;
    reg [1:0] previous_update=0,previous_fault=0;

    always @(negedge clk) begin
        if (user_out[3] !== 1 || user_out[4] !== 1 || user_out[6] !== 1)
            $fatal(1,"PSX host drove an input or reserved pin %b",user_out);
        if (!user_out[0] && !user_out[1]) $fatal(1,"PSX selects collided");
        if ((!enable || reset) && user_out !== 7'h7f)
            $fatal(1,"PSX disabled/reset pins not released");
        if (update & previous_update) $fatal(1,"PSX update exceeded one cycle");
        if (fault & previous_fault) $fatal(1,"PSX fault exceeded one cycle");
        if (update & fault) $fatal(1,"PSX success and fault together");
        previous_update=update;previous_fault=fault;
        if (update[0]) update_count[0]=update_count[0]+1;
        if (update[1]) update_count[1]=update_count[1]+1;
        if (fault[0]) fault_count[0]=fault_count[0]+1;
        if (fault[1]) fault_count[1]=fault_count[1]+1;
    end

    // The host serializes selects, so the shared-bus peripheral task is static.
    task psx_frame(input integer p);
        reg [7:0] reply [0:20];
        reg [7:0] command;
        integer select_pin,bytes,b,i,mode;
        time falling,rising,previous_rising;
        begin
            select_pin=p==0 ? 1 : 0;
            frame_count[p]=frame_count[p]+1;
            mode=bad_mode[p];
            for(i=0;i<21;i=i+1) reply[i]=0;
            reply[0]=mode==3 ? 8'hfe : 8'hff;
            reply[1]=pad_id[p];reply[2]=mode==1 ? 8'h00 : 8'h5a;
            reply[3]=switches[p][7:0];reply[4]=switches[p][15:8];
            reply[5]=rx[p];reply[6]=ry[p];reply[7]=lx[p];reply[8]=ly[p];
            // Distinct DS2 pressure bytes verify first eight original payload bytes.
            reply[9]=8'h21;reply[10]=8'h43;
            reply[19]=lt[p];reply[20]=rt[p];
            case(pad_id[p])
                8'h41: bytes=5;
                8'h73: bytes=9;
                8'h79: bytes=21;
                default: bytes=3;
            endcase
            fork : exchange
                begin : transfer
                    if (!connected[p]) begin
                        wait(user_out[select_pin]);
                        disable transfer;
                    end
                    if(mode==4) begin
                        peripheral_release[3]=0;
                        wait(user_out[select_pin]);
                        disable transfer;
                    end
                    for(b=0;b<bytes;b=b+1) begin
                        command=0;previous_rising=0;
                        for(i=0;i<8;i=i+1) begin
                            @(negedge user_out[5]);falling=$time;
                            if(i!=0 && falling-previous_rising!=2000)
                                $fatal(1,"PSX CLK high width %0t",falling-previous_rising);
                            peripheral_release[4]=reply[b][i];
                            @(posedge user_out[5]);rising=$time;
                            if(rising-falling!=2000)
                                $fatal(1,"PSX CLK low width %0t",rising-falling);
                            command[i]=user_out[2];previous_rising=rising;
                            clock_edges_checked=clock_edges_checked+1;
                        end
                        if(command !== (b==0 ? 8'h01 : b==1 ? 8'h42 : 8'h00))
                            $fatal(1,"PSX unexpected command p%0d byte%0d = %02x",p,b,command);
                        bytes_checked=bytes_checked+1;
                        if(b!=bytes-1) begin
                            if(mode==2 && b==2) begin
                                wait(user_out[select_pin]);
                                disable transfer;
                            end
                            #3000 peripheral_release[3]=0;
                            if(mode==5) #400; else #2500;
                            peripheral_release[3]=1;
                        end
                    end
                    wait(user_out[select_pin]);
                end
                begin
                    wait(user_out[select_pin]);
                end
            join_any
            disable exchange;
            peripheral_release[3]=1;peripheral_release[4]=1;
        end
    endtask
    always @(negedge user_out[1]) psx_frame(0);
    always @(negedge user_out[0]) psx_frame(1);

    task automatic expect_snapshot(input integer p,input [31:0] b,input [71:0] a,input [7:0] id);
        time deadline;
        begin : wait_for_snapshot
            deadline=$time+5000000;
            while($time<deadline) begin
                @(negedge clk);
                if(update[p] && valid[p] && presence_known[p] &&
                   buttons[p]===b && analog[p]===a && device_id[p]===id) begin
                    if(fault_code[p]!==0) $fatal(1,"PSX fault code not cleared");
                    disable wait_for_snapshot;
                end
            end
            $fatal(1,"PSX snapshot timeout p%0d got buttons=%08x analog=%018x id=%02x valid=%b code=%b",p,buttons[p],analog[p],device_id[p],valid[p],fault_code[p]);
        end
    endtask

    task automatic expect_fault(input integer p,input [1:0] reason);
        time deadline;
        begin : wait_for_fault
            deadline=$time+5000000;
            while($time<deadline) begin
                @(negedge clk);
                if(fault[p]) begin
                    if(fault_code[p]!==reason || valid[p] || presence_known[p] ||
                       buttons[p]!==0 || analog[p]!==NEUTRAL || device_id[p]!==0 || native_report[p]!==0)
                        $fatal(1,"PSX faulty response was not cleared p%0d reason=%b",p,fault_code[p]);
                    disable wait_for_fault;
                end
            end
            $fatal(1,"PSX missing fault p%0d expected %b",p,reason);
        end
    endtask

    function automatic integer canonical(input integer native_bit);
        case(native_bit)
            0:canonical=10;1:canonical=12;2:canonical=13;3:canonical=11;
            4:canonical=3;5:canonical=0;6:canonical=2;7:canonical=1;
            8:canonical=14;9:canonical=15;10:canonical=8;11:canonical=9;
            12:canonical=7;13:canonical=5;14:canonical=4;15:canonical=6;
        endcase
    endfunction

    integer p,i,saved0,saved1;
    reg [71:0] expected_analog;
    initial begin
        for(p=0;p<2;p=p+1) begin
            connected[p]=1;pad_id[p]=8'h41;switches[p]=16'hffff;
            lx[p]=128;ly[p]=128;rx[p]=128;ry[p]=128;lt[p]=0;rt[p]=0;
            bad_mode[p]=0;frame_count[p]=0;update_count[p]=0;fault_count[p]=0;
        end
        pad_id[1]=8'h73;
        repeat(5) @(negedge clk);
        if(!quiet || busy || supported_ports!==2'b11 || rumble_supported!==0)
            $fatal(1,"PSX capability/idle contract");
        reset=0;enable=1;
        expect_snapshot(0,0,NEUTRAL,8'h41);
        if(native_report[0]!==64'hffff) $fatal(1,"PSX digital native payload order");
        expect_snapshot(1,0,NEUTRAL,8'h73);

        for(i=0;i<16;i=i+1) begin
            switches[0]=~(16'h1<<i);
            expect_snapshot(0,32'h1<<canonical(i),NEUTRAL,8'h41);
            if(buttons[1]!==0 || !valid[1]) $fatal(1,"PSX cross-port contamination");
            switches[0]=16'hffff;
            expect_snapshot(0,0,NEUTRAL,8'h41);
        end
        lx[1]=0;ly[1]=255;rx[1]=37;ry[1]=219;switches[1]=16'hfff9;
        expected_analog=NEUTRAL;expected_analog[31:0]=32'hdb25ff00;
        expect_snapshot(1,32'h3000,expected_analog,8'h73);
        if(native_report[1]!==64'h0000ff00db25fff9)
            $fatal(1,"PSX analog native payload order %016x",native_report[1]);

        pad_id[1]=8'h79;lt[1]=113;rt[1]=239;
        expected_analog[47:32]=16'hef71;
        expect_snapshot(1,32'h3000,expected_analog,8'h79);
        if(native_report[1]!==64'h4321ff00db25fff9)
            $fatal(1,"PSX DS2 native payload truncation/order %016x",native_report[1]);

        for(i=1;i<=5;i=i+1) begin
            bad_mode[0]=i;
            expect_fault(0,(i==1 || i==3 || i==4) ? 2'b10 : 2'b01);
            if(!valid[1] || analog[1]!==expected_analog) $fatal(1,"PSX fault cleared other slot");
            bad_mode[0]=0;expect_snapshot(0,0,NEUTRAL,8'h41);
        end
        pad_id[0]=8'hf3;expect_fault(0,2'b11);
        pad_id[0]=8'h41;expect_snapshot(0,0,NEUTRAL,8'h41);
        connected[0]=0;expect_fault(0,2'b01);
        connected[0]=1;expect_snapshot(0,0,NEUTRAL,8'h41);

        // Quiesce in the middle of a pressure frame. Finish the current transfer,
        // never start another, and ignore even non-zero motor requests.
        @(negedge user_out[0]);#50000;
        quiesce=1;rumble_request='1;
        saved0=frame_count[0];saved1=frame_count[1];
        fork : stop_bound
            begin wait(quiet); end
            begin #2000000;$fatal(1,"PSX quiesce exceeded bounded transfer");end
        join_any
        disable stop_bound;
        if(user_out!==7'h7f) $fatal(1,"PSX quiet did not release pins");
        #5000000;
        if(frame_count[0]!=saved0 || frame_count[1]!=saved1)
            $fatal(1,"PSX started a poll while quiesced counts %0d/%0d -> %0d/%0d, quiet=%b quiesce=%b",saved0,saved1,frame_count[0],frame_count[1],quiet,quiesce);
        quiesce=0;
        expect_snapshot(1,32'h3000,expected_analog,8'h79);

        // Disabling a slot clears only that slot and must not select it again.
        port_enable=2'b10;
        repeat(3) @(negedge clk);
        saved0=frame_count[0];
        if(valid[0] || buttons[0]!==0 || analog[0]!==NEUTRAL)
            $fatal(1,"PSX disabled slot remained live");
        expect_snapshot(1,32'h3000,expected_analog,8'h79);
        if(frame_count[0]!=saved0) $fatal(1,"PSX polled a disabled slot");

        @(negedge user_out[0]);#20000;enable=0;#1;
        if(user_out!==7'h7f || !quiet) $fatal(1,"PSX immediate disable did not release pins");
        repeat(3) @(negedge clk);
        if(valid!==0 || presence_known!==0 || buttons!==0 || analog!=={2{NEUTRAL}})
            $fatal(1,"PSX disable did not clear data");
        if(bytes_checked<300 || clock_edges_checked<2400) $fatal(1,"PSX BFM coverage unexpectedly short");
        $display("snac_psx_tb PASS wire timing, two ports, all16 buttons press/release, analog/DS2, native payload, ACK/header/timeout faults, quiesce and no rumble commands");
        $finish;
    end
    initial begin #200000000;$fatal(1,"PSX test watchdog");end
endmodule
