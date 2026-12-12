// SPDX-License-Identifier: MIT
module n64_crc_tb;
    reg clk=0; always #5 clk=~clk;
    reg reset=1,start=0,byte_valid=0;
    reg [15:0] address=0;
    reg [7:0] data_byte=0;
    wire address_aligned,busy,done;
    wire [15:0] encoded_address;
    wire [7:0] data_crc;
    n64_crc dut(.*);
    reg [31:0] addresses[0:4095];
    reg [263:0] blocks[0:1535];
    integer i,j;
    task tick;
        begin @(posedge clk); #1; @(negedge clk); end
    endtask
    initial begin
        $readmemh("addresses.hex",addresses);
        $readmemh("blocks.hex",blocks);
        tick; reset=0;
        for(i=0;i<4096;i=i+1) begin
            address=addresses[i][31:16]; #1;
            if(address_aligned!==(address[4:0]==0) ||
               encoded_address!==addresses[i][15:0])
                $fatal(1,"address mismatch %h",address);
        end
        // Explicit protocol vectors, independent of generator.
        address=16'h8000; #1; if(encoded_address!==16'h8001) $fatal(1,"probe");
        address=16'hc000; #1; if(encoded_address!==16'hc01b) $fatal(1,"motor");
        // Aborted block must not report completion.
        start=1; tick; start=0; byte_valid=1; data_byte=8'hff;
        repeat(5) begin tick; if(done) $fatal(1,"premature done"); end
        reset=1; tick; reset=0; byte_valid=0;
        if(busy||done||data_crc!==0) $fatal(1,"reset");
        for(i=0;i<1536;i=i+1) begin
            start=1; tick; start=0;
            if(!busy||done) $fatal(1,"start");
            for(j=0;j<32;j=j+1) begin
                if((j%5)==0) begin byte_valid=0; tick; if(done||!busy) $fatal(1,"gap"); end
                byte_valid=1; data_byte=blocks[i][263-j*8 -: 8]; tick;
                if(done!==(j==31)||busy!==(j!=31)) $fatal(1,"length");
            end
            if(data_crc!==blocks[i][7:0]) $fatal(1,"CRC mismatch %0d got %h want %h",i,data_crc,blocks[i][7:0]);
            // Extra bytes outside a transaction may not alter a result.
            data_byte=~data_byte; tick;
            if(done||busy||data_crc!==blocks[i][7:0]) $fatal(1,"extra");
            byte_valid=0;
        end
        $display("PASS: 2048 aligned + 2048 unaligned addresses; 1536 32-byte CRC blocks; reset, stalls, exact length, extra bytes");
        $finish;
    end
endmodule
