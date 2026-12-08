// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// SPDX-License-Identifier: MIT
// Public-pin BFMs: parallel switches, serial shift registers, TH banks,
// alternating PCE CLR banks and Saturn request/acknowledge peripherals.
// Tests run at the real 50 MHz clock; no DUT internals are read or forced.
`timescale 1ns/1ps
module snac_classic_tb;
    localparam [71:0] NEUTRAL=72'hFF_80_80_00_00_80_80_80_80;
    reg clk=0; always #10 clk=~clk;
    reg reset=1,enable=0,quiesce=0;
    reg [1:0] port_enable=0;
    reg [3:0] protocol=0;
    wire [6:0] user_out,user_in;
    wire busy,quiet;
    wire [1:0] update,valid,fault,presence_known,supported_ports;
    wire [1:0][1:0] fault_code;
    wire [1:0][31:0] buttons;
    wire [1:0][71:0] analog;
    wire [1:0][7:0] device_id;
    wire [1:0][63:0] native_report;
    llapi_snac_classic #(.CLK_HZ(50000000),.POLL_US(60)) dut(.*);

    // Independent physical devices. A different pad_kind can be connected to
    // the selected host to test wrong-protocol and absent-device failures.
    reg [3:0] pad_kind=0,last_pad_kind=15;
    reg [15:0] press0=0,press1=0;
    reg [7:0] axis_x=128,axis_y=128,left_trigger=0,right_trigger=0;
    reg sat_digital=0,sat_stall=0,sat_bad_id=0,sat_bad_reserved=0;
    reg [6:0] peripheral=7'h7f,previous_out=7'h7f;
    assign user_in=user_out & peripheral;
    reg [15:0] serial0=16'hffff,serial1=16'hffff;
    reg [1:0] md_bank=0;
    integer md_idle=0;
    reg pce_bank=0;
    reg [63:0] sat_packet=0;
    reg [3:0] sat_index=0,sat_data=1,pending_data=1;
    reg sat_ack=1,pending_ack=1;
    integer sat_delay=0;
    wire [15:0] sat_button_word={~press0[3],~press0[2],~press0[1],~press0[0],
        ~press0[7],~press0[4],~press0[6],~press0[5],
        ~press0[12],~press0[8],~press0[9],~press0[10],~press0[11],3'b111};
    wire [7:0] sat_header=sat_bad_id?8'h19:(sat_digital?8'h02:8'h16);
    integer sat_requests=0;
    always @(posedge clk) begin
        previous_out<=user_out;
        last_pad_kind<=pad_kind;
        if(user_out[0]) begin serial0<=~press0;serial1<=~press1;end
        else begin
            if(!previous_out[1] && user_out[1]) serial0<={1'b1,serial0[15:1]};
            if(!previous_out[3] && user_out[3]) serial1<={1'b1,serial1[15:1]};
        end
        if(md_idle<100000) md_idle<=md_idle+1;
        if(previous_out[4] && !user_out[4]) md_idle<=0;
        if(md_idle>=75000) md_bank<=0; // 1.5 ms peripheral timeout.
        else if(!previous_out[4] && user_out[4]) md_bank<=md_bank+1'b1;
        if(!previous_out[4] && user_out[4]) pce_bank<=~pce_bank;
        if(pad_kind!=last_pad_kind) begin md_bank<=0;md_idle<=0;pce_bank<=0;end

        if(user_out[4]) begin
            sat_ack<=1;sat_data<=1;sat_index<=0;sat_delay<=0;
        end else begin
            if(previous_out[4]) begin
                sat_packet<={8'd0,left_trigger,right_trigger,axis_y,axis_x,
                    sat_button_word[7:0] & (sat_bad_reserved?8'hfe:8'hff),
                    sat_button_word[15:8],sat_header};
            end
            if(previous_out[6]!=user_out[6] && pad_kind==8) begin
                if(sat_delay!=0) $fatal(1,"host changed Saturn TR before ACK");
                pending_ack<=user_out[6];
                pending_data<=sat_packet[{sat_index[3:1],3'b000}+(sat_index[0]?0:4) +:4];
                sat_index<=sat_index+1'b1;
                sat_requests<=sat_requests+1;
                sat_delay<=150; // Real ACK arrives 3 us later, not immediately.
            end else if(sat_delay>0 && !sat_stall) begin
                if(sat_delay==1) begin sat_ack<=pending_ack;sat_data<=pending_data;end
                sat_delay<=sat_delay-1;
            end
        end
    end

    reg [6:0] console_data;
    always @* begin
        peripheral=7'h7f;console_data=7'h7f;
        case(pad_kind)
            0,1: begin peripheral[5]=serial0[0];peripheral[6]=serial1[0];end
            2,3: begin
                if(user_out[4]) begin
                    console_data[5:4]={~press0[6],~press0[5]};
                    console_data[3:0]=pad_kind==3 && md_bank==3 ?
                        {~press0[11],~press0[8],~press0[9],~press0[10]} : ~press0[3:0];
                end else begin
                    console_data[5:4]={~press0[7],~press0[4]};
                    if(pad_kind==3 && md_bank==2) console_data[3:0]=0;
                    else if(pad_kind==3 && md_bank==3) console_data[3:0]=15;
                    else console_data[3:0]={2'b00,~press0[1:0]};
                end
                {peripheral[4],peripheral[6],peripheral[2],peripheral[3],peripheral[5],peripheral[0],peripheral[1]}=console_data;
            end
            4,9,10: begin
                console_data[3:0]=~press0[3:0];
                if(pad_kind==10) begin console_data[5]=press0[4];console_data[6]=press0[5];end
                else begin console_data[4]=~press0[4];if(pad_kind==4)console_data[5]=~press0[5];end
                {peripheral[4],peripheral[6],peripheral[2],peripheral[3],peripheral[5],peripheral[0],peripheral[1]}=console_data;
            end
            5,6: begin
                if(user_out[4]) console_data[3:0]=0;
                else if(user_out[2]) console_data[3:0]=pad_kind==6 && pce_bank ? 4'd0 : ~press0[3:0];
                else console_data[3:0]=pad_kind==6 && pce_bank ? ~press0[11:8] : ~press0[7:4];
                {peripheral[3],peripheral[5],peripheral[0],peripheral[1]}=console_data[3:0];
            end
            7: begin
                case({user_out[4],user_out[6]})
                    3:console_data[3:0]={~press0[11],3'b100};
                    2:console_data[3:0]=sat_button_word[11:8];
                    1:console_data[3:0]=sat_button_word[15:12];
                    0:console_data[3:0]=sat_button_word[7:4];
                endcase
                {peripheral[3],peripheral[5],peripheral[0],peripheral[1]}=console_data[3:0];
            end
            8: begin
                peripheral[2]=sat_ack;
                {peripheral[3],peripheral[5],peripheral[0],peripheral[1]}=sat_data;
            end
            default: ;
        endcase
    end

    integer checks=0,reports=0,faults=0,timing_checks=0;
    reg [1:0] previous_update=0,previous_fault=0;
    reg [1:0][31:0] previous_buttons=0;
    reg [1:0][71:0] previous_analog={NEUTRAL,NEUTRAL};
    reg [1:0][63:0] previous_native=0;
    reg [1:0][7:0] previous_id=0;
    reg previous_enable=0;
    reg [3:0] previous_protocol=0;
    reg [1:0] previous_ports=3;
    time edge_clock0=0,edge_clock1=0,edge_th=0,begin_poll=0;
    reg previous_busy=0;
    reg [6:0] monitor_out=7'h7f;
    // Every ordinary connector transition must come from the clocked output
    // register. The enable/reset release path is intentionally asynchronous.
    always @(user_out) begin
        if (enable && !reset && clk!==1'b1)
            $fatal(1,"connector changed outside the host clock edge");
    end
    always @(posedge clk) begin
        #1;
        if((^{user_out,busy,quiet,update,valid,fault,presence_known,fault_code,buttons,analog,device_id,native_report})===1'bx)
            $fatal(1,"unknown public host output");
        if(quiet && user_out!=7'h7f)$fatal(1,"quiet while driving the connector");
        if(|(update & previous_update) || |(fault & previous_fault))$fatal(1,"status pulse exceeds one clock");
        if(|update)reports=reports+1;
        if(|fault)faults=faults+1;
        if(enable && previous_enable && !reset && protocol==previous_protocol && port_enable==previous_ports && !update && !fault) begin
            if(buttons!==previous_buttons || analog!==previous_analog || native_report!==previous_native || device_id!==previous_id)
                $fatal(1,"partial report leaked before atomic update");
        end
        if(busy && !previous_busy)begin_poll=$time;
        if(enable && previous_enable && !reset && protocol==previous_protocol) begin
            if(protocol<=1) begin
                if(monitor_out[0] && !user_out[0]) begin
                    if($time-begin_poll<12000)$fatal(1,"NES/SNES latch shorter than 12 us");
                    timing_checks=timing_checks+1;
                end
                if(monitor_out[1]!=user_out[1]) begin
                    if(edge_clock0!=0 && $time-edge_clock0<6000)$fatal(1,"P1 serial clock phase shorter than 6 us");
                    edge_clock0=$time;timing_checks=timing_checks+1;
                end
                if(monitor_out[3]!=user_out[3]) begin
                    if(edge_clock1!=0 && $time-edge_clock1<6000)$fatal(1,"P2 serial clock phase shorter than 6 us");
                    edge_clock1=$time;timing_checks=timing_checks+1;
                end
            end else if(protocol==2 || protocol==3) begin
                if(monitor_out[4]!=user_out[4]) begin
                    if(edge_th!=0 && $time-edge_th<10000)$fatal(1,"Mega Drive TH phase shorter than 10 us");
                    edge_th=$time;timing_checks=timing_checks+1;
                end
            end
        end else begin edge_clock0=0;edge_clock1=0;edge_th=0;end
        previous_update=update;previous_fault=fault;
        previous_buttons=buttons;previous_analog=analog;previous_native=native_report;previous_id=device_id;
        previous_enable=enable;previous_protocol=protocol;previous_ports=port_enable;
        previous_busy=busy;monitor_out=user_out;
    end

    function automatic integer button_count(input integer kind);
        case(kind)
            0:button_count=8;1:button_count=12;2:button_count=8;3:button_count=12;
            4:button_count=6;5:button_count=8;6:button_count=12;
            7,8:button_count=13;9:button_count=5;10:button_count=6;
            default:button_count=0;
        endcase
    endfunction
    // Physical switch order is defined above in each device BFM. This table is
    // the external dashboard contract; it does not inspect DUT decode logic.
    function automatic integer canonical(input integer kind,input integer button_number);
        begin
            canonical=31;
            case(kind)
                0:case(button_number) 0:canonical=5;1:canonical=4;2:canonical=10;3:canonical=11;
                    4:canonical=3;5:canonical=2;6:canonical=1;7:canonical=0;endcase
                1:case(button_number) 0:canonical=4;1:canonical=6;2:canonical=10;3:canonical=11;
                    4:canonical=3;5:canonical=2;6:canonical=1;7:canonical=0;8:canonical=5;
                    9:canonical=7;10:canonical=8;11:canonical=9;endcase
                2,3,7,8:case(button_number) 0:canonical=3;1:canonical=2;2:canonical=1;3:canonical=0;
                    4:canonical=4;5:canonical=5;6:canonical=16;7:canonical=11;8:canonical=6;
                    9:canonical=7;10:canonical=17;11:canonical=kind==3?18:8;12:canonical=9;endcase
                4,9,10:case(button_number) 0:canonical=3;1:canonical=2;2:canonical=1;3:canonical=0;
                    4:canonical=4;5:canonical=5;endcase
                5,6:case(button_number) 0:canonical=3;1:canonical=0;2:canonical=2;3:canonical=1;
                    4:canonical=kind==5?5:4;5:canonical=kind==5?4:5;6:canonical=10;7:canonical=11;
                    8:canonical=16;9:canonical=6;10:canonical=7;11:canonical=17;endcase
            endcase
        end
    endfunction
    function automatic [31:0] expected_buttons(input integer kind,input [15:0] physical);
        integer bit_number;
        begin
            expected_buttons=0;
            for(bit_number=0;bit_number<button_count(kind);bit_number=bit_number+1)
                if(physical[bit_number])expected_buttons[canonical(kind,bit_number)]=1;
        end
    endfunction
    task automatic require(input bit condition,input string message);
        begin checks=checks+1;if(!condition)$fatal(1,"%s kind=%0d",message,protocol);end
    endtask
    task automatic select_pad(input integer kind,input [1:0] ports);
        begin
            @(negedge clk);enable=0;quiesce=0;protocol=kind;pad_kind=kind;port_enable=ports;
            press0=0;press1=0;axis_x=128;axis_y=128;left_trigger=0;right_trigger=0;
            sat_digital=0;sat_stall=0;sat_bad_id=0;sat_bad_reserved=0;
            repeat(5)@(negedge clk);enable=1;
        end
    endtask
    task automatic wait_result(input bit expect_fault);
        integer limit;
        begin
            limit=0;
            @(posedge clk);#2;
            while(!(update || fault) && limit<300000)begin @(posedge clk);#2;limit=limit+1;end
            require(limit<300000,"bounded transaction result");
            if(expect_fault)require(fault!=0 && update==0,"failure must not publish a sample");
            else require(update==(port_enable & supported_ports) && fault==0,"expected complete sample");
        end
    endtask
    task automatic expect_sample;
        begin
            wait_result(0);
            require(valid==(port_enable & supported_ports),"valid port mask");
            require(buttons[0]==(port_enable[0]?expected_buttons(protocol,press0):32'd0),"P1 physical buttons");
            require(buttons[1]==(protocol<=1 && port_enable[1]?expected_buttons(protocol,press1):32'd0),"P2 physical buttons/isolation");
            require(presence_known==(protocol==8?2'b01:2'b00),"no invented passive-pad presence");
            if(protocol<7 || protocol>8)require(device_id==0,"passive pad has no invented native ID");
        end
    endtask

    integer kind,b,n,before_reports;
    reg [3:0] previous_pce_first;
    initial begin
        repeat(5)@(negedge clk);reset=0;
        // A first grant with no enabled ports must have a defined idle drive
        // even though protocol/state/selected_ports have never changed from 0.
        enable=1;
        repeat(5)@(negedge clk);
        require(user_out===7'h7f && quiet && !busy,"first empty grant is known and released");
        require(valid==0 && update==0 && buttons==0,"first empty grant has no report");
        for(kind=0;kind<=10;kind=kind+1)begin
            select_pad(kind,3);
            require(supported_ports==(kind<=1?3:1),"physical supported-port mask");
            n=button_count(kind);
            for(b=0;b<n;b=b+1)begin
                @(negedge clk);press0=16'd1<<b;press1=16'd1<<((b+1)%n);
                expect_sample();
            end
            @(negedge clk);press0=16'hfff0;press1=16'h0025;
            expect_sample();
            @(negedge clk);press0=0;press1=0;
            expect_sample();
            require(buttons==0,"release clears every button");
            require(analog=={NEUTRAL,NEUTRAL},"digital/default neutral axes");
            if(kind==0)require(native_report[0][7:0]==8'hff && native_report[1][7:0]==8'hff,"NES raw wire bits");
            if(kind==1)require(native_report[0][15:0]==16'hffff && native_report[1][15:0]==16'hffff,"SNES raw wire bits");
        end

        // PCE six-button bank order changes with CLR history, not host choice.
        select_pad(6,1);press0=16'h0d51;expect_sample();previous_pce_first=native_report[0][3:0];
        expect_sample();
        require((previous_pce_first==0)!=(native_report[0][3:0]==0),"PCE both bank orders exercised");

        // 3D axes retain native unsigned ranges and independent analog triggers.
        select_pad(8,1);press0=16'h1811;axis_x=8'h17;axis_y=8'he3;left_trigger=8'h34;right_trigger=8'hd2;
        expect_sample();
        require(device_id[0]==8'h16,"Saturn analog native ID");
        require(analog[0]==72'hFF_80_80_D2_34_80_80_E3_17,"Saturn XY/LT/RT order and polarity");
        require(native_report[0][7:0]==8'h16 && native_report[0][31:24]==8'h17,"Saturn native byte order");
        @(negedge clk);sat_digital=1;expect_sample();
        require(device_id[0]==8'h02 && analog[0]==NEUTRAL,"3D pad digital switch uses ACK and neutral axes");

        // The second serial port has its own clock/data, never a cloned P1.
        select_pad(1,2);press0=16'h0fff;press1=16'h0601;expect_sample();
        require(buttons[0]==0 && valid==2 && update==2,"P1 disabled while P2 is live");
        select_pad(4,2);repeat(10000)@(negedge clk);
        require(quiet && user_out==7'h7f && valid==0 && update==0,"unsupported P2 remains idle");

        // An unplugged serial pad still supplies all-high electrical samples,
        // but the host explicitly has no positive presence information.
        select_pad(0,3);pad_kind=15;expect_sample();
        require(valid==3 && buttons==0 && presence_known==0,"empty NES port is not falsely detected");
        select_pad(1,3);pad_kind=15;expect_sample();
        require(valid==3 && buttons==0 && presence_known==0,"empty SNES port is not falsely detected");

        select_pad(3,1);pad_kind=2;wait_result(1);
        require(fault_code[0]==2 && valid==0 && buttons==0,"MD6 rejects a 3-button handshake");
        select_pad(6,1);pad_kind=5;wait_result(1);
        require(fault_code[0]==2 && valid==0,"PCE6 rejects a 2-button bank sequence");
        select_pad(7,1);pad_kind=15;wait_result(1);
        require(fault_code[0]==2 && device_id==0,"Saturn digital requires its signature");
        select_pad(8,1);sat_bad_id=1;wait_result(1);
        require(fault_code[0]==2 && valid==0,"3D rejects unsupported native header");
        select_pad(8,1);sat_bad_reserved=1;wait_result(1);
        require(fault_code[0]==2 && buttons==0,"3D rejects malformed reserved bits");
        select_pad(8,1);sat_stall=1;
        wait(user_out[4]==0 && user_out[6]==0);@(negedge clk);quiesce=1;
        wait_result(1);
        require(fault_code[0]==1 && quiet && native_report==0,"bounded ACK timeout releases the bus");
        repeat(1000)@(negedge clk);
        require(quiet && user_out==7'h7f && update==0,"quiesce does not retry timed-out transfer");

        // Quiesce is a drain, not an abrupt cancellation of an existing read.
        select_pad(1,3);press0=16'h0601;press1=16'h0880;
        wait(busy);wait(user_out[0]==0);@(negedge clk);quiesce=1;before_reports=reports;
        expect_sample();
        require(quiet && reports==before_reports+1,"quiesce completes one atomic report");
        repeat(10000)@(negedge clk);
        require(quiet && user_out==7'h7f && reports==before_reports+1,"no new poll while quiesced");

        select_pad(1,3);press0=16'h0fff;wait(busy);wait(user_out[1]==0);
        @(negedge clk);enable=0;#1;
        require(user_out==7'h7f && quiet && buttons==0 && valid==0 && analog=={NEUTRAL,NEUTRAL},"disable immediately releases and neutralizes");
        repeat(5)@(negedge clk);enable=1;expect_sample();
        wait(busy);wait(user_out[1]==0);@(negedge clk);reset=1;#1;
        require(user_out==7'h7f && quiet && buttons==0 && valid==0,"reset immediately releases and neutralizes");
        repeat(5)@(negedge clk);reset=0;expect_sample();

        select_pad(0,3);press0=8'h81;wait(busy);wait(user_out[1]==0);
        @(negedge clk);protocol=4;pad_kind=4;press0=16'h0028;port_enable=1;
        repeat(2)@(negedge clk);
        require(quiet && valid==0 && buttons==0,"protocol change cancels old serial snapshot");
        expect_sample();

        select_pad(15,3);wait_result(1);
        require(supported_ports==0 && quiet && user_out==7'h7f && fault_code==4'b1111,"unsupported protocol is inert and explicit");
        require(timing_checks>100,"physical timing assertions ran");
        require(sat_requests>100,"Saturn request/ACK sequence was exercised");
        $display("PASS snac classic: %0d checks, %0d reports, %0d faults, %0d timing edges; 11 families,2P serial,ACK,cancel,quiesce",checks,reports,faults,timing_checks);
        $finish;
    end
    initial begin #2000000000;$fatal(1,"SNAC test watchdog");end
endmodule
