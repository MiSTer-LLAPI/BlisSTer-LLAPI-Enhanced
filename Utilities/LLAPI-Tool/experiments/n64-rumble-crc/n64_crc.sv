// SPDX-License-Identifier: MIT
// Offline Joybus checksum experiment. Not included in production RTL/QIP.
// Address is a 32-byte-aligned byte address. Byte stream is MSB first.
// This module cannot identify an accessory or issue any wire command.
module n64_crc(
    input wire clk, reset, start, byte_valid,
    input wire [15:0] address,
    input wire [7:0] data_byte,
    output wire address_aligned,
    output wire [15:0] encoded_address,
    output reg busy = 0, done = 0,
    output reg [7:0] data_crc = 0
);
    function automatic [4:0] addr_crc(input [10:0] a);
        reg [4:0] r;
        integer i;
        begin
            r=0;
            for (i=10;i>=0;i=i-1)
                r={r[3:0],1'b0} ^ ((r[4]^a[i]) ? 5'h15 : 5'h00);
            addr_crc=r;
        end
    endfunction
    function automatic [7:0] step(input [7:0] prev,input [7:0] b);
        reg [7:0] r;
        integer i;
        begin
            r=prev ^ b;
            for (i=0;i<8;i=i+1)
                r={r[6:0],1'b0} ^ (r[7] ? 8'h85 : 8'h00);
            step=r;
        end
    endfunction
    assign address_aligned = (address[4:0]==0);
    assign encoded_address = address_aligned ?
        {address[15:5],addr_crc(address[15:5])} : 16'h0000;
    reg [4:0] count=0;
    always @(posedge clk) begin
        done<=0;
        if(reset) begin
            busy<=0; count<=0; data_crc<=0;
        end else if(start) begin
            // Explicit restart discards a partial block; no completion event.
            busy<=1; count<=0; data_crc<=0;
        end else if(busy && byte_valid) begin
            data_crc<=step(data_crc,data_byte);
            if(count==31) begin busy<=0; done<=1; end
            else count<=count+1'b1;
        end
    end
endmodule
