// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module art_render_tb;
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1,start=0;
    reg [1:0][6:0] art_id={7'd12,7'd2}; // N64 / NES, distinct bodies.
    reg [1:0] valid=3,mapping_known=0;
    reg [1:0][31:0] controls=0,present='1;
    reg [1:0][63:0] axes={64'h8080808080808080,64'h8080808080808080};
    reg [1:0][7:0] axes_present=0;
    reg request=0,enable=0,port_select=0;
    reg [7:0] pixel_x=0;
    reg [5:0] pixel_y=0;
    wire opaque,busy;
    wire [23:0] color;
    llapi_controller_art dut(.*);

    reg [24:0] baseline[0:20479];
    reg [24:0] sampled;
    integer port,xx,yy,n,changed,body,cycles,phase;
    reg [63:0] hashes[0:1];

    task load_frame;
        begin
            @(negedge clk);start=1;
            @(negedge clk);start=0;
            cycles=0;
            while(busy)begin
                @(negedge clk);cycles=cycles+1;
                if(cycles>300)$fatal(1,"artwork metadata did not finish in blanking");
            end
        end
    endtask

    task pixel(input integer pp,input integer px,input integer py);
        begin
            @(negedge clk);
            request=1;enable=1;port_select=pp;pixel_x=px;pixel_y=py;
            @(posedge clk);#1;
            if((^{opaque,color})===1'bx)$fatal(1,"unknown atlas output P%0d x%0d y%0d",pp,px,py);
            sampled={opaque,opaque?color:24'd0};
            @(negedge clk);request=0;
        end
    endtask

    initial begin
        repeat(4)@(negedge clk);reset=0;
        load_frame();
        // The reported bug: a recognized identity MUST keep its body while
        // the firmware map is unknown, with no fabricated active controls.
        for(port=0;port<2;port=port+1)begin
            body=0;hashes[port]=0;
            for(yy=0;yy<64;yy=yy+1)for(xx=0;xx<160;xx=xx+1)begin
                pixel(port,xx,yy);
                baseline[port*10240+yy*160+xx]=sampled;
                if(sampled[24])body=body+1;
                hashes[port]=(hashes[port]*64'd1099511628211)^{39'd0,sampled};
            end
            if(body<400)$fatal(1,"known controller lost its physical body with unknown map");
        end
        if(hashes[0]==hashes[1])$fatal(1,"NES and N64 still share one generic drawing");

        // Press/release, unknown-map and invalid-report behavior on real ROMs.
        for(phase=0;phase<4;phase=phase+1)begin
            controls[0]=phase==1?32'd0:32'hffffffff;
            mapping_known=phase==2?2'b00:2'b01;
            valid=phase==3?2'b10:2'b11;
            load_frame();changed=0;
            for(port=0;port<2;port=port+1)
                for(yy=0;yy<64;yy=yy+1)for(xx=0;xx<160;xx=xx+1)begin
                    pixel(port,xx,yy);
                    n=port*10240+yy*160+xx;
                    if(sampled!=baseline[n])begin
                        if(port!=0||phase!=0)$fatal(1,"port isolation/release/map/valid gate failed phase%0d P%0d",phase,port);
                        if(sampled[24]!=baseline[n][24])$fatal(1,"press changed the controller silhouette");
                        if(sampled[23:0]!=24'h59d8db)$fatal(1,"mapped press did not highlight its physical control");
                        changed=changed+1;
                    end
                end
            if(phase==0&&changed<12)$fatal(1,"mapped buttons do not respond on controller artwork");
        end

        // Changing the next frame's identity cannot tear the current artwork.
        valid=3;controls=0;art_id[0]=12;
        for(yy=0;yy<64;yy=yy+1)for(xx=0;xx<160;xx=xx+1)begin
            pixel(0,xx,yy);
            if(sampled!=baseline[yy*160+xx])$fatal(1,"identity changed artwork mid-frame");
        end
        load_frame();
        // Alternate ports at every pixel: a single shared ROM must preserve
        // its corresponding port palette, mask and synchronous pixel address.
        for(yy=0;yy<64;yy=yy+1)for(xx=0;xx<160;xx=xx+1)
            for(port=0;port<2;port=port+1)begin
                pixel(port,xx,yy);
                if(sampled!=baseline[10240+yy*160+xx])$fatal(1,"new N64 body or shared ROM address/port alignment failed");
            end

        // Unknown/RAW identities never assert a model, even if a known guide
        // or previous identity was previously rendered on this physical port.
        art_id=0;load_frame();
        for(port=0;port<2;port=port+1)begin
            pixel(port,80,32);
            if(opaque)$fatal(1,"RAW identity retained stale physical artwork");
        end
        $display("PASS art renderer: distinct bodies, unknown map, control press/release, validity, frame identity, shared ROM port alignment");
        $finish;
    end
    initial begin #20000000;$fatal(1,"art renderer test timeout");end
endmodule
