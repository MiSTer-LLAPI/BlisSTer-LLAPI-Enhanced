// Copyright 2026 Ricardo Saraiva. SPDX-License-Identifier: MIT
// Observe real RGB output for schema-2 resting colors and legacy metadata.
// Only the ROM stimulus is changed for compatibility cases; no renderer cache,
// state, enable or output is forced.
`timescale 1ns/1ps
module art_palette_tb;
    localparam integer ART_COUNT=84;
    localparam PIXEL_FILE="Utilities/LLAPI-Tool/rtl/controller_art_pixels.mem";
    localparam META_FILE="Utilities/LLAPI-Tool/rtl/controller_art_metadata.hex";
    reg clk=0;
    always #10 clk=~clk;
    reg reset=1,start=0;
    reg [1:0][6:0] art_id={7'd3,7'd12};
    reg [1:0] valid=3,mapping_known=3;
    reg [1:0][31:0] controls=0,present='1;
    reg [1:0][63:0] axes=0;
    reg [1:0][7:0] axes_present=0;
    reg request=0,enable=0,port_select=0;
    reg [7:0] pixel_x=0;
    reg [5:0] pixel_y=0;
    wire opaque,busy;
    wire [23:0] color;
    llapi_controller_art dut(.*);

    reg [4:0] pixels[0:ART_COUNT*10240-1];
    reg [15:0] words[0:ART_COUNT*32-1];
    reg [511:0] metadata[0:ART_COUNT-1];
    integer point_x[0:ART_COUNT*24-1],point_y[0:ART_COUNT*24-1];
    integer a,w,s,p,n,x,y,phase,canonical,palette_index,cycles,max_cycles=0,checks=0;
    reg [23:0] expected;
    reg [71:0] pattern;

    task load_frame;
        begin
            @(negedge clk);start=1;
            @(negedge clk);start=0;cycles=0;
            while(busy)begin
                @(negedge clk);cycles=cycles+1;
                if(cycles>300)$fatal(1,"metadata exceeded the unchanged blanking budget");
            end
            if(cycles>max_cycles)max_cycles=cycles;
        end
    endtask

    task check_pixel(input integer pp,input integer aid,input integer slot,input [23:0] rgb);
        begin
            if(point_x[aid*24+slot]<0)$fatal(1,"missing declared zone art%0d slot%0d",aid,slot);
            @(negedge clk);
            request=1;enable=1;port_select=pp;
            pixel_x=point_x[aid*24+slot];pixel_y=point_y[aid*24+slot];
            @(posedge clk);#1;checks=checks+1;
            if({opaque,color}!=={1'b1,rgb})
                $fatal(1,"one-clock RGB mismatch art%0d slot%0d P%0d got%h expected%h",aid,slot,pp,{opaque,color},{1'b1,rgb});
            @(negedge clk);request=0;
        end
    endtask

    task physical_color(input integer aid,input integer role,input [23:0] rgb);
        integer slot,found;
        begin
            found=0;
            for(slot=0;slot<24;slot=slot+1)
                if(metadata[aid][192+slot*6 +:6]==role)begin
                    check_pixel(0,aid,slot,rgb);found=found+1;
                end
            if(found!=1)$fatal(1,"physical color case must bind exactly one zone");
        end
    endtask

    initial begin
        $readmemb(PIXEL_FILE,pixels);$readmemh(META_FILE,words);
        for(a=0;a<ART_COUNT;a=a+1)begin
            for(w=0;w<32;w=w+1)metadata[a][w*16 +:16]=words[a*32+w];
            if(!metadata[a][472]||metadata[a][511:473]!=0)$fatal(1,"invalid schema-2 metadata padding/flag");
            for(s=0;s<24;s=s+1)begin point_x[a*24+s]=-1;point_y[a*24+s]=-1;end
            for(y=0;y<64;y=y+1)for(x=0;x<160;x=x+1)begin
                n=pixels[a*10240+y*160+x];
                if(n>=8 && point_x[a*24+n-8]<0)begin
                    point_x[a*24+n-8]=x;point_y[a*24+n-8]=y;
                end
            end
        end
        repeat(4)@(negedge clk);reset=0;

        // Every declared zone in all 83 illustrations: rest, press and invalid
        // report. Geometry comes from the exported ROM, color from its contract.
        for(a=1;a<ART_COUNT;a=a+1)begin
            art_id[0]=a;art_id[1]=3;
            for(phase=0;phase<3;phase=phase+1)begin
                valid=phase==2?2'b10:2'b11;
                controls[0]=phase==0?32'd0:32'hffffffff;controls[1]=0;
                load_frame();
                for(s=0;s<24;s=s+1)begin
                    canonical=metadata[a][192+s*6 +:6];
                    if(canonical<32)begin
                        palette_index=metadata[a][400+s*3 +:3];
                        expected=phase==1?24'h59d8db:metadata[a][palette_index*24 +:24];
                        check_pixel(0,a,s,expected);
                    end
                end
                check_pixel(1,3,4,24'he7c35c); // SNES B stays yellow on P2.
            end
        end

        // Explicit physical-role expectations do not depend on the palette
        // selection algorithm used by the renderer.
        valid=3;controls=0;art_id[0]=3;load_frame();
        physical_color(3,4,24'he7c35c);physical_color(3,5,24'hd65a63);
        physical_color(3,6,24'h4baa78);physical_color(3,7,24'h497bc4);
        art_id[0]=12;load_frame();
        physical_color(12,4,24'h4baa78);physical_color(12,5,24'h497bc4);
        physical_color(12,11,24'hd65a63);physical_color(12,16,24'he7c35c);
        art_id[0]=2;load_frame();
        physical_color(2,4,24'hc95c68);physical_color(2,5,24'hc95c68);
        art_id[0]=13;load_frame();
        physical_color(13,5,24'h6cb38a);physical_color(13,4,24'hc95c65);
        physical_color(13,6,24'ha8afc0);physical_color(13,7,24'ha8afc0);
        art_id[0]=16;load_frame();
        physical_color(16,4,24'hd65a63);physical_color(16,5,24'he7c35c);
        physical_color(16,6,24'h4baa78);physical_color(16,7,24'h497bc4);
        art_id[0]=29;load_frame();
        physical_color(29,4,24'h4baa78);physical_color(29,5,24'hd65a63);
        physical_color(29,6,24'h497bc4);physical_color(29,7,24'he7c35c);
        art_id[0]=26;load_frame();
        physical_color(26,4,24'hd65a63);physical_color(26,5,24'h497bc4);
        physical_color(26,6,24'h4baa78);physical_color(26,7,24'he7c35c);
        art_id[0]=24;load_frame();physical_color(24,4,24'hc96365);

        // Exercise all 24 packed indices, including word boundaries and index
        // zero, using an otherwise unchanged 24-control SNES NTT ROM record.
        art_id[0]=4;pattern=0;
        for(s=0;s<24;s=s+1)pattern[s*3 +:3]=s%8;
        for(w=0;w<4;w=w+1)dut.metadata[4*32+25+w]=pattern[w*16 +:16];
        dut.metadata[4*32+29]={7'd0,1'b1,pattern[71:64]};
        load_frame();
        for(s=0;s<24;s=s+1)begin
            palette_index=s%8;check_pixel(0,4,s,metadata[4][palette_index*24 +:24]);
        end
        // Changing the next record cannot alter the current frame.
        dut.metadata[4*32+29][8]=0;
        check_pixel(0,4,0,metadata[4][23:0]);
        load_frame();
        for(s=0;s<24;s=s+1)check_pixel(0,4,s,metadata[4][191:168]);
        // Exact old-format padding also selects legacy palette[7].
        for(w=25;w<32;w=w+1)dut.metadata[4*32+w]=0;
        load_frame();
        for(s=0;s<24;s=s+1)check_pixel(0,4,s,metadata[4][191:168]);
        controls[0]=32'hffffffff;load_frame();
        for(s=0;s<24;s=s+1)check_pixel(0,4,s,24'h59d8db);

        $display("PASS art palettes: %0d RGB checks, 83 illustrations, schema2 colors, eight physical color families, all24 indices, legacy fallback, frame stability, pixel latency; prep %0d clocks",checks,max_cycles);
        $finish;
    end
    initial begin #20000000;$fatal(1,"art palette test timeout");end
endmodule
