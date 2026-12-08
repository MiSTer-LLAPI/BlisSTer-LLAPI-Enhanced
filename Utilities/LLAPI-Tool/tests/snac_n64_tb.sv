`timescale 1ns/1ps
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Ricardo Saraiva
// An independent open-drain Joybus peripheral on one physical wire.
module snac_n64_pad_bfm(
    input wire host_release,active,connected,
    input wire [7:0] kind,
    input wire [31:0] report,
    input wire [2:0] bad_mode,
    output reg release_line=1,
    output reg responding=0,
    output integer commands=0,
    output integer reads=0,
    output integer identifies=0,
    output integer checked_edges=0,
    output reg [7:0] last_command=0
);
    task exchange;
        reg [7:0] command;
        reg [31:0] reply;
        integer bit_number,bits,total,mode;
        time falling,rising,previous_rising;
        begin
            fork : transaction
                begin : protocol
                    command=0;previous_rising=0;
                    for(bit_number=7;bit_number>=0;bit_number=bit_number-1) begin
                        falling=$time;
                        if(bit_number!=7 && falling-previous_rising !=
                             (command[bit_number+1] ? 3000 : 1000))
                            $fatal(1,"N64 host high duration %0t",falling-previous_rising);
                        @(posedge host_release);rising=$time;
                        if(rising-falling!=1000 && rising-falling!=3000)
                            $fatal(1,"N64 host low duration %0t",rising-falling);
                        command[bit_number]=(rising-falling)==1000;
                        checked_edges=checked_edges+1;
                        previous_rising=rising;
                        @(negedge host_release);
                    end
                    falling=$time;
                    if(falling-previous_rising != (command[0] ? 3000 : 1000))
                        $fatal(1,"N64 last data high duration");
                    @(posedge host_release);
                    if($time-falling!=1000) $fatal(1,"N64 host stop duration");
                    if(command!=8'h00 && command!=8'h01)
                        $fatal(1,"N64 unexpected accessory/reset command %02x",command);
                    commands=commands+1;last_command=command;
                    if(command==0) identifies=identifies+1;else reads=reads+1;
                    if(!connected) disable protocol;
                    reply=command==0 ? {kind,8'h00,8'h01,8'h00} : report;
                    bits=command==0 ? 24 : 32;
                    total=bits;mode=bad_mode;
                    if(command==1 && mode==1) total=12;
                    if(command==0 && mode==4) total=8;
                    #2000;responding=1;
                    for(bit_number=0;bit_number<total;bit_number=bit_number+1) begin
                        release_line=0;
                        if(command==1 && mode==2 && bit_number==0) begin
                            #2000;release_line=1;#2000;
                        end else if(reply[31-bit_number]) begin
                            #1000;release_line=1;#3000;
                        end else begin
                            #3000;release_line=1;#1000;
                        end
                    end
                    if(total==bits) begin
                        release_line=0;
                        if(command==1 && mode==3) #1000;else #2000;
                        release_line=1;#2000;
                    end
                end
                begin wait(!active);end
            join_any
            disable transaction;
            release_line=1;responding=0;
        end
    endtask
    always @(negedge host_release) if(active) exchange();
endmodule

module snac_n64_tb;
    localparam [71:0] NEUTRAL = 72'hFF_80_80_00_00_80_80_80_80;
    reg clk=0,reset=1,enable=0,quiesce=0,bank=0;
    always #10 clk=~clk;
    reg [1:0] port_enable=2'b11;
    reg [1:0][15:0] rumble_request=0;
    wire [6:0] user_out,user_in;
    wire [3:0] release_line,responding;
    assign user_in=user_out & {1'b1,release_line[2],release_line[3],2'b11,release_line[0],release_line[1]};
    wire busy,quiet;
    wire [1:0] update,valid,fault,presence_known,supported_ports,rumble_supported;
    wire [1:0][1:0] fault_code;
    wire [1:0][31:0] buttons;
    wire [1:0][71:0] analog;
    wire [1:0][7:0] device_id;
    wire [1:0][63:0] native_report;
    llapi_snac_n64 dut(.*);

    reg [3:0] connected=4'b1111;
    reg [7:0] kind [0:3];
    reg [31:0] report [0:3];
    reg [2:0] bad_mode [0:3];
    wire [31:0] commands [0:3],reads [0:3],identifies [0:3],checked_edges [0:3];
    wire [7:0] last_command [0:3];
    genvar g;
    generate for(g=0;g<4;g=g+1) begin : pad
        localparam integer PIN=g==0?1:g==1?0:g==2?5:4;
        wire active=enable && !reset && (bank==(g>=2)) && port_enable[g%2];
        snac_n64_pad_bfm model(
            .host_release(user_out[PIN]),.active(active),.connected(connected[g]),
            .kind(kind[g]),.report(report[g]),.bad_mode(bad_mode[g]),
            .release_line(release_line[g]),.responding(responding[g]),
            .commands(commands[g]),.reads(reads[g]),.identifies(identifies[g]),
            .checked_edges(checked_edges[g]),.last_command(last_command[g])
        );
    end endgenerate

    integer update_count[0:1],fault_count[0:1],zeros,k;
    reg [1:0] previous_update=0,previous_fault=0;
    always @(negedge clk) begin
        zeros=0;
        for(k=0;k<7;k=k+1) if(!user_out[k]) zeros=zeros+1;
        if(zeros>1) $fatal(1,"N64 host drove two ports at once");
        if(user_out[2]!==1 || user_out[3]!==1 || user_out[6]!==1)
            $fatal(1,"N64 host drove reserved pins");
        if(bank==0 && (user_out[5]!==1 || user_out[4]!==1))
            $fatal(1,"N64 host drove wrong bank34");
        if(bank==1 && (user_out[1]!==1 || user_out[0]!==1))
            $fatal(1,"N64 host drove wrong bank12");
        if((!enable || reset) && user_out!==7'h7f)
            $fatal(1,"N64 disabled/reset pins not released");
        if(update & previous_update) $fatal(1,"N64 update exceeded one cycle");
        if(fault & previous_fault) $fatal(1,"N64 fault exceeded one cycle");
        if(update & fault) $fatal(1,"N64 success/fault together");
        previous_update=update;previous_fault=fault;
        if(update[0]) update_count[0]=update_count[0]+1;
        if(update[1]) update_count[1]=update_count[1]+1;
        if(fault[0]) fault_count[0]=fault_count[0]+1;
        if(fault[1]) fault_count[1]=fault_count[1]+1;
    end

    task automatic expect_snapshot(input integer p,input [31:0] b,input [71:0] a);
        time deadline;
        begin : wait_for_snapshot
            deadline=$time+5000000;
            while($time<deadline) begin
                @(negedge clk);
                if(update[p] && valid[p] && presence_known[p] &&
                    buttons[p]===b && analog[p]===a && device_id[p]===8'h05) begin
                    if(fault_code[p]!==0) $fatal(1,"N64 fault code not cleared");
                    disable wait_for_snapshot;
                end
            end
            $fatal(1,"N64 snapshot timeout p%0d got buttons=%08x analog=%018x id=%02x valid=%b code=%b",p,buttons[p],analog[p],device_id[p],valid[p],fault_code[p]);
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
                        $fatal(1,"N64 faulty response was not cleared p%0d reason=%b",p,fault_code[p]);
                    disable wait_for_fault;
                end
            end
            $fatal(1,"N64 missing fault p%0d expected %b",p,reason);
        end
    endtask
    function automatic integer canonical(input integer native_bit);
        case(native_bit)
            31:canonical=5;30:canonical=4;29:canonical=14;28:canonical=11;
            27:canonical=3;26:canonical=2;25:canonical=1;24:canonical=0;
            21:canonical=8;20:canonical=9;19:canonical=16;18:canonical=7;
            17:canonical=6;16:canonical=17;default:canonical=31;
        endcase
    endfunction
    task automatic stop_bounded;
        time deadline;
        begin
            deadline=$time+500000;
            while(!quiet && $time<deadline) @(negedge clk);
            if(!quiet || user_out!==7'h7f) $fatal(1,"N64 did not quiesce within one bounded frame");
        end
    endtask

    integer p,i,bit_number,saved0,saved1,saved2,saved3;
    reg [71:0] expected_analog;
    initial begin
        for(p=0;p<4;p=p+1) begin kind[p]=8'h05;report[p]=0;bad_mode[p]=0;end
        for(p=0;p<2;p=p+1) begin update_count[p]=0;fault_count[p]=0;end
        report[1]=32'h80200000; // A+L on second physical pad throughout first tests.
        repeat(5) @(negedge clk);
        if(!quiet || busy || supported_ports!==2'b11 || rumble_supported!==0)
            $fatal(1,"N64 capability/idle contract");
        reset=0;enable=1;
        expect_snapshot(0,0,NEUTRAL);
        expect_snapshot(1,32'h120,NEUTRAL);
        for(i=0;i<14;i=i+1) begin
            bit_number=i<8 ? 31-i : 29-i;
            report[0]=32'h1<<bit_number;
            expect_snapshot(0,32'h1<<canonical(bit_number),NEUTRAL);
            if(buttons[1]!==32'h120 || !valid[1]) $fatal(1,"N64 cross-port contamination");
            report[0]=0;expect_snapshot(0,0,NEUTRAL);
        end

        // Signed native axes, inverted Y and -128 saturation.
        report[0]=32'h4010807f;
        expected_analog=NEUTRAL;expected_analog[15:0]=16'h0100;
        expect_snapshot(0,32'h210,expected_analog);
        if(native_report[0]!==64'h000000007f801040) $fatal(1,"N64 native payload order");
        report[0]=32'h00007f80;expected_analog[15:0]=16'hffff;
        expect_snapshot(0,0,expected_analog);
        report[0]=32'h0000ff01;expected_analog[15:0]=16'h7f7f;
        expect_snapshot(0,0,expected_analog);
        report[0]=0;

        for(i=1;i<=4;i=i+1) begin
            bad_mode[0]=i;
            expect_fault(0,(i==1 || i==4) ? 2'b01 : 2'b10);
            if(!valid[1] || buttons[1]!==32'h120) $fatal(1,"N64 fault cleared other slot");
            bad_mode[0]=0;expect_snapshot(0,0,NEUTRAL);
        end
        kind[0]=8'h09;expect_fault(0,2'b11);
        kind[0]=8'h05;expect_snapshot(0,0,NEUTRAL);
        connected[0]=0;expect_fault(0,2'b01);
        connected[0]=1;expect_snapshot(0,0,NEUTRAL);

        // Abort on bank change, clear old data and observe physical P3/P4.
        report[2]=32'h10010000;report[3]=32'h20020000;
        @(negedge user_out[1]);#500;bank=1;#1;
        if(user_out!==7'h7f) $fatal(1,"N64 bank change did not release immediately");
        repeat(3) @(negedge clk);
        if(valid!==0 || buttons!==0) $fatal(1,"N64 bank change kept stale snapshots");
        expect_snapshot(0,32'h20800,NEUTRAL);
        expect_snapshot(1,32'h4040,NEUTRAL);
        saved0=commands[0];saved1=commands[1];
        expect_snapshot(0,32'h20800,NEUTRAL);
        if(commands[0]!=saved0 || commands[1]!=saved1) $fatal(1,"N64 wrong-bank polling");
        if(commands[2]==0 || commands[3]==0) $fatal(1,"N64 bank34 not exercised");

        // Mini adapter only enables panel1; other physical data wire stays idle.
        bank=0;port_enable=2'b01;report[0]=0;
        repeat(3) @(negedge clk);
        saved1=commands[1];saved2=commands[2];saved3=commands[3];
        expect_snapshot(0,0,NEUTRAL);
        expect_snapshot(0,0,NEUTRAL);
        if(valid[1] || commands[1]!=saved1 || commands[2]!=saved2 || commands[3]!=saved3)
            $fatal(1,"N64 mini adapter polled unsupported slot");

        // Quiesce during identify must finish that reply without starting read.
        wait(responding[0] && last_command[0]==0);
        saved0=reads[0];quiesce=1;rumble_request='1;
        stop_bounded();
        if(reads[0]!=saved0) $fatal(1,"N64 started read after identify quiesce");
        saved0=commands[0];#5000000;
        if(commands[0]!=saved0) $fatal(1,"N64 started poll while quiesced");
        quiesce=0;expect_snapshot(0,0,NEUTRAL);

        // Quiesce during a read completes one valid snapshot, then stops.
        wait(responding[0] && last_command[0]==1);
        quiesce=1;saved0=update_count[0];
        stop_bounded();
        if(update_count[0]!=saved0+1) $fatal(1,"N64 active read did not finish before quiet");
        saved0=commands[0];#3000000;
        if(commands[0]!=saved0) $fatal(1,"N64 quiesced reader resumed itself");
        quiesce=0;
        @(negedge user_out[1]);#500;enable=0;#1;
        if(user_out!==7'h7f || !quiet) $fatal(1,"N64 disable did not release immediately");
        repeat(3) @(negedge clk);
        if(valid!==0 || presence_known!==0 || buttons!==0 || analog!=={2{NEUTRAL}})
            $fatal(1,"N64 disable did not clear data");
        if(checked_edges[0]<400 || checked_edges[1]<400)
            $fatal(1,"N64 wire BFM coverage unexpectedly short");
        $display("snac_n64_tb PASS wire timing, four pins/two banks, all14 buttons press/release, signed axes, native payload, ID/framing/truncated/unplug faults, mini port, quiesce and no Pak commands");
        $finish;
    end
    initial begin #200000000;$fatal(1,"N64 test watchdog");end
endmodule
