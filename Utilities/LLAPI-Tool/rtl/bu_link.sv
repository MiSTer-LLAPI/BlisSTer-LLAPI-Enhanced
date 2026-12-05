// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright 2026 Ricardo Saraiva (UltimateMiSTer.com)
// Versioned UART protocol. Only explicit user events can enqueue an action.
module bu_link #(
    parameter integer CLOCK_HZ = 50000000,
    parameter integer BAUD = 115200,
    parameter integer PERIOD_CYCLES = CLOCK_HZ,
    parameter integer TIMEOUT_CYCLES = 3*CLOCK_HZ,
    parameter integer GAP_CYCLES = CLOCK_HZ/10
) (
    input wire clk, input wire reset,
    input wire rx, output wire tx,
    input wire action, input wire [2:0] command, input wire [1:0] port,
    output wire command_ready,
    output reg linked = 0, output wire pending,
    output reg [3:0] state = 0,
    output reg [1:0] active_port = 0,
    output reg [7:0] progress = 0,
    output reg [7:0] flags = 0,
    output reg [7:0] error_code = 0
);
    function automatic [15:0] crc_byte(input [15:0] crc, input [7:0] value);
        reg [15:0] work;
        integer i;
        begin
            work = crc ^ {value,8'h00};
            for (i=0;i<8;i=i+1)
                work = work[15] ? (work << 1) ^ 16'h1021 : work << 1;
            crc_byte = work;
        end
    endfunction
    function automatic [127:0] frame(
        input [7:0] kind, input [15:0] seq,
        input [7:0] op, input [7:0] target, input [15:0] token
    );
        reg [127:0] result;
        reg [15:0] crc;
        integer i;
        begin
            result = 0;
            result[0+:8]=8'h42; result[8+:8]=8'h55;
            result[16+:8]=8'd1; result[24+:8]=kind;
            result[32+:16]=seq; result[48+:8]=op;
            result[56+:8]=target; result[96+:16]=token;
            crc=16'hffff;
            for(i=0;i<14;i=i+1) crc=crc_byte(crc,result[i*8+:8]);
            result[112+:16]=crc;
            frame=result;
        end
    endfunction

    wire [7:0] rx_data;
    wire rx_valid;
    reg [7:0] tx_data=0;
    reg tx_start=0;
    wire tx_busy;
    bu_uart_rx #(.CLOCK_HZ(CLOCK_HZ),.BAUD(BAUD)) receiver
        (.clk(clk),.reset(reset),.rx(rx),.data(rx_data),.valid(rx_valid));
    bu_uart_tx #(.CLOCK_HZ(CLOCK_HZ),.BAUD(BAUD)) transmitter
        (.clk(clk),.reset(reset),.data(tx_data),.start(tx_start),.tx(tx),.busy(tx_busy));

    reg [7:0] receive [0:15];
    reg [4:0] rx_count=0;
    reg [15:0] rx_crc=16'hffff;
    reg [31:0] gap=0, period=PERIOD_CYCLES-1, age=0, ack_age=0;
    reg [127:0] tx_frame=0;
    reg [4:0] tx_index=0;
    reg sending=0, hello_sent=0;
    reg [15:0] session=0, sequence_id=0, retired_session=0;
    reg awaiting_ack=0, queued=0;
    reg [2:0] queued_command=0;
    reg [1:0] queued_port=0;
    wire [15:0] rx_sequence={receive[5],receive[4]};
    wire [15:0] rx_session={receive[13],receive[12]};
    wire framed_status = rx_valid && rx_count==15 && gap<GAP_CYCLES-1 &&
        rx_crc=={rx_data,receive[14]} && receive[2]==1 && receive[3]==3 &&
        receive[6]<=8 && receive[7]<=2 && receive[8]<=100 &&
        receive[9][7:6]==0 && receive[10]<=12 && receive[11]==0 &&
        rx_session!=0 &&
        ((receive[6]!=3 && receive[6]!=4 && receive[6]!=5) || receive[7]!=0);
    wire accepted_status = framed_status &&
        ((!linked && hello_sent && rx_sequence==0 && rx_session!=retired_session) ||
         (linked && rx_session==session &&
          (rx_sequence==sequence_id ||
           (awaiting_ack && rx_sequence==(sequence_id-16'd1)))));
    assign pending = awaiting_ack || queued;
    wire ack_received=accepted_status && rx_sequence==sequence_id;
    wire link_expired=linked &&
        ((age>=TIMEOUT_CYCLES-1 && !accepted_status) ||
         (awaiting_ack && ack_age>=TIMEOUT_CYCLES-1 && !ack_received));
    assign command_ready = linked && !pending && !link_expired;
    wire transmitter_idle = !sending && !tx_busy && !tx_start;

    always @(posedge clk) begin
        tx_start <= 0;
        if(reset) begin
            rx_count<=0; rx_crc<=16'hffff; gap<=0;
            period<=PERIOD_CYCLES-1; age<=0; ack_age<=0;
            sending<=0; hello_sent<=0; tx_index<=0;
            session<=0; sequence_id<=0; retired_session<=0; awaiting_ack<=0; queued<=0;
            linked<=0; state<=0; active_port<=0;
            progress<=0; flags<=0; error_code<=0;
        end else begin
            if(period<PERIOD_CYCLES) period<=period+1'b1;
            if(linked && age<TIMEOUT_CYCLES) age<=age+1'b1;
            if(awaiting_ack && ack_age<TIMEOUT_CYCLES) ack_age<=ack_age+1'b1;
            if(rx_count!=0 && gap<GAP_CYCLES) gap<=gap+1'b1;
            if(rx_count!=0 && gap>=GAP_CYCLES-1) begin
                rx_count<=0; rx_crc<=16'hffff;
            end
            if(rx_valid) begin
                gap<=0;
                if(rx_count==0 || gap>=GAP_CYCLES-1) begin
                    if(rx_data==8'h42) begin
                        receive[0]<=rx_data; rx_count<=1;
                        rx_crc<=crc_byte(16'hffff,rx_data);
                    end else rx_count<=0;
                end else if(rx_count==1) begin
                    if(rx_data==8'h55) begin
                        receive[1]<=rx_data; rx_count<=2;
                        rx_crc<=crc_byte(rx_crc,rx_data);
                    end else if(rx_data==8'h42) begin
                        rx_count<=1; rx_crc<=crc_byte(16'hffff,rx_data);
                    end else rx_count<=0;
                end else begin
                    receive[rx_count]<=rx_data;
                    if(rx_count<14) rx_crc<=crc_byte(rx_crc,rx_data);
                    if(rx_count==15) rx_count<=0;
                    else rx_count<=rx_count+1'b1;
                end
            end

            if(accepted_status) begin
                age<=0; linked<=1;
                session<=rx_session;
                state<=receive[6][3:0]; active_port<=receive[7][1:0];
                progress<=receive[8]; flags<=receive[9]; error_code<=receive[10];
                if(!linked) begin sequence_id<=0; awaiting_ack<=0; queued<=0; end
                else if(rx_sequence==sequence_id) awaiting_ack<=0;
            end
            if(link_expired) begin
                linked<=0; retired_session<=session; session<=0; hello_sent<=0;
                sequence_id<=0; awaiting_ack<=0; queued<=0; ack_age<=0;
                flags<=0; error_code<=8; period<=PERIOD_CYCLES;
            end

            if(action && command_ready && command>=1 && command<=4) begin
                queued<=1; queued_command<=command; queued_port<=port;
            end

            if(sending && !tx_busy && !tx_start) begin
                tx_data<=tx_frame[tx_index*8+:8]; tx_start<=1;
                if(tx_index==15) begin sending<=0; tx_index<=0; end
                else tx_index<=tx_index+1'b1;
            end
            if(transmitter_idle && !link_expired) begin
                if(linked && queued) begin
                    tx_frame<=frame(2,sequence_id+16'd1,{5'd0,queued_command},
                                    {6'd0,queued_port},session);
                    sequence_id<=sequence_id+16'd1;
                    awaiting_ack<=1; ack_age<=0; queued<=0; sending<=1; tx_index<=0;
                end else if(period>=PERIOD_CYCLES) begin
                    period<=0; sending<=1; tx_index<=0;
                    if(linked) tx_frame<=frame(2,sequence_id,0,0,session);
                    else begin tx_frame<=frame(1,0,0,0,0); hello_sent<=1; end
                end
            end
        end
    end
endmodule
