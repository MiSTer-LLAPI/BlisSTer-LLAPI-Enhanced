`timescale 1ns/1ps
module firmware_link_tb;
    reg clk=0;
    always #5 clk=~clk;
    reg reset=1,rx=1,action=0;
    reg [2:0] command=0;
    reg [1:0] port=0;
    wire tx,ready,linked,pending;
    wire [3:0] state;
    wire [1:0] active_port;
    wire [7:0] progress,flags,error_code;
    bu_link #(.CLOCK_HZ(1000000),.BAUD(100000),.PERIOD_CYCLES(5000),
        .TIMEOUT_CYCLES(20000),.GAP_CYCLES(500)) dut (
        .clk(clk),.reset(reset),.rx(rx),.tx(tx),.action(action),
        .command(command),.port(port),.command_ready(ready),
        .linked(linked),.pending(pending),.state(state),
        .active_port(active_port),.progress(progress),.flags(flags),.error_code(error_code)
    );
    reg [7:0] vectors[0:159];
    integer output_file;
    reg [7:0] observed;
    integer b;
    // Independent wire-level receiver, deliberately not the DUT UART module.
    initial forever begin
        @(negedge tx);
        repeat(5) @(posedge clk);
        if(tx!==0) $fatal(1,"TX start bit");
        for(b=0;b<8;b=b+1) begin
            repeat(10) @(posedge clk);
            observed[b]=tx;
        end
        repeat(10) @(posedge clk);
        if(tx!==1) $fatal(1,"TX stop bit");
        $fwrite(output_file,"%02x\n",observed);
    end
    task send_byte(input [7:0] value);
        integer i;
        begin
            @(negedge clk); rx=0;
            repeat(10) @(negedge clk);
            for(i=0;i<8;i=i+1) begin rx=value[i]; repeat(10) @(negedge clk); end
            rx=1; repeat(10) @(negedge clk);
        end
    endtask
    task send_frame(input integer index);
        integer i;
        begin for(i=0;i<16;i=i+1) send_byte(vectors[index*16+i]); repeat(10) @(negedge clk); end
    endtask
    task request(input [2:0] op,input [1:0] p);
        begin
            wait(ready); @(negedge clk); command=op;port=p;action=1;
            @(negedge clk);action=0;
        end
    endtask
    reg lost=0;
    always @(posedge clk) if(!reset && error_code==8) lost<=1;
    integer n;
    initial begin
        $readmemh("rx_vectors.mem",vectors);
        output_file=$fopen("tx_bytes.hex","w");
        repeat(10) @(negedge clk); reset=0;
        repeat(2200) @(negedge clk); // HELLO fully transmitted
        send_frame(0);
        if(!linked || state!=0 || flags!=4) $fatal(1,"HELLO status handshake failed");
        send_frame(1); // CRC corruption
        if(state!=0 || progress!=0) $fatal(1,"CRC-corrupt status accepted");
        send_frame(2); // wrong session
        if(state!=0 || progress!=0) $fatal(1,"Foreign session accepted");
        request(1,0); // CHECK, then pretend the request was lost on its way.
        repeat(2200) @(negedge clk);
        if(!pending) $fatal(1,"CHECK must await explicit matching ack");
        // Old status continues arriving; it cannot extend the ACK deadline.
        for(n=0;n<6;n=n+1) begin send_frame(0); repeat(2200) @(negedge clk); end
        if(!lost || linked || pending) $fatal(1,"Old statuses prevented ACK timeout");
        send_frame(0); // old token also cannot re-establish a session
        if(linked) $fatal(1,"Retired token accepted after timeout");
        repeat(6000) @(negedge clk);
        send_frame(3); // fresh token, seq 0
        if(!linked || flags!=6) $fatal(1,"Fresh session did not recover");
        request(2,3); // PREPARE both, one explicit action only
        repeat(2200) @(negedge clk);
        send_frame(4); // seq 1 WAIT_RESET, P1
        if(pending || state!=3 || active_port!=1) $fatal(1,"Prepare ACK wrong");
        send_frame(5); // bad protocol version despite good CRC
        if(state!=3) $fatal(1,"Unsupported version accepted");
        // A long gap in the middle must discard the whole partial frame.
        for(n=0;n<8;n=n+1) send_byte(vectors[6*16+n]);
        repeat(600) @(negedge clk);
        for(n=8;n<16;n=n+1) send_byte(vectors[6*16+n]);
        repeat(20) @(negedge clk);
        if(state!=3) $fatal(1,"Partial frame survived gap timeout");
        send_frame(6); // whole valid flash status
        if(state!=4 || progress!=42) $fatal(1,"Flash status not parsed");
        send_frame(7); // reserved field must be zero
        if(state!=4 || progress!=42) $fatal(1,"Reserved-field frame accepted");
        send_frame(8); // impossible progress
        if(state!=4 || progress!=42) $fatal(1,"Out-of-range progress accepted");
        send_frame(9); // unknown flag bits
        if(state!=4 || progress!=42) $fatal(1,"Unknown flag accepted");
        repeat(26000) @(negedge clk);
        if(linked || pending) $fatal(1,"Link timeout did not disarm");
        repeat(2000) @(negedge clk);
        $fclose(output_file);
        $display("PASS link framing, CRC, session, ACK timeout, gap and recovery");
        $finish;
    end
    initial begin #20000000; $fatal(1,"Simulation timed out"); end
endmodule
