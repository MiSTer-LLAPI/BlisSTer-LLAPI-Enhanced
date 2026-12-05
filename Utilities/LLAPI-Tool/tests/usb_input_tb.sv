// SPDX-License-Identifier: MIT
`timescale 1ns/1ps
module usb_input_tb;
    reg clk=0;
    always #500 clk=~clk;
    reg reset=1,clear_stats=0;
    reg [1:0] enable=0;
    reg [1:0][31:0] joystick=0;
    reg [1:0][15:0] left_analog=0,right_analog=0;
    reg [1:0][7:0] left_trigger=0,right_trigger=0,paddle=0;
    reg [1:0][8:0] spinner=0;
    wire [1:0] state_valid,state_seen,state_update,spinner_update,change_event,change_seen;
    wire [1:0] interval_valid,identity_known,presence_known;
    wire [1:0][31:0] buttons;
    wire [1:0][71:0] analog;
    wire [1:0][8:0] spinner_state;
    wire [1:0][2:0] change_count;
    wire [1:0][7:0] age_us,last_interval_us,max_interval_us;

    genvar p;
    generate for(p=0;p<2;p=p+1)begin: ports
        llapi_usb_input #(.CLK_HZ(1000000),.TIME_WIDTH(8),.COUNT_WIDTH(3)) dut (
            .clk(clk),.reset(reset),.enable(enable[p]),.clear_stats(clear_stats),
            .joystick(joystick[p]),.left_analog(left_analog[p]),.right_analog(right_analog[p]),
            .left_trigger(left_trigger[p]),.right_trigger(right_trigger[p]),.paddle(paddle[p]),
            .spinner(spinner[p]),.state_valid(state_valid[p]),.state_seen(state_seen[p]),.state_update(state_update[p]),
            .buttons(buttons[p]),.analog(analog[p]),.spinner_state(spinner_state[p]),
            .spinner_update(spinner_update[p]),.change_event(change_event[p]),
            .change_seen(change_seen[p]),.change_count(change_count[p]),.age_us(age_us[p]),
            .interval_valid(interval_valid[p]),.last_interval_us(last_interval_us[p]),
            .max_interval_us(max_interval_us[p]),.identity_known(identity_known[p]),
            .presence_known(presence_known[p])
        );
    end endgenerate

    task automatic step;
        @(posedge clk);#1;
        if(identity_known || presence_known)$fatal(1,"USB fabricated identity/presence");
        if((^{state_valid,state_update,buttons,analog,change_count,age_us})===1'bx)
            $fatal(1,"USB helper has unknown outputs");
    endtask

    reg [2:0] saved_count;
    reg [31:0] saved_buttons;
    integer expected;
    initial begin
        step();step();reset=0;step();
        if(state_valid || change_seen || change_count)$fatal(1,"automatic USB activity");

        // A nonzero initial slot is visible but is neither a HID report nor
        // an observed transition. Extreme signed values exercise all lanes.
        joystick[0]=32'ha5000001;left_analog[0]=16'h007f;right_analog[0]=16'h80ff;
        left_trigger[0]=8'h25;right_trigger[0]=8'hca;paddle[0]=8'h77;spinner[0]=9'h1fe;
        enable[0]=1;step();
        if(state_valid!==2'b01 || state_seen!==2'b01 || state_update!==2'b01 || change_event || change_seen || change_count)
            $fatal(1,"initial sample was counted as a report/change");
        if(buttons[0]!==32'ha5000001 || analog[0]!==72'h08fe77ca007f2580ff || spinner_state[0]!==9'h1fe)
            $fatal(1,"USB normalized state/order differs: %h",analog[0]);
        repeat(12)step();
        if(state_update || change_count || age_us)$fatal(1,"identical values invented events");

        joystick[0]=32'ha5000000;step();
        if(change_count[0]!=1 || !change_event[0] || !change_seen[0] || interval_valid[0] || age_us[0])
            $fatal(1,"first observed change metrics");
        repeat(6)step();
        joystick[0]=32'h80000000;step();
        if(change_count[0]!=2 || !interval_valid[0] || last_interval_us[0]!=7 || max_interval_us[0]!=7)
            $fatal(1,"change interval is not actual elapsed microseconds");

        // Spinner's update toggle makes a repeated delta observable.
        spinner[0]=9'h0fe;step();
        if(!spinner_update[0] || !change_event[0] || change_count[0]!=3 || analog[0][63:56]!==8'hfe)
            $fatal(1,"repeated spinner delta was lost");
        step();if(spinner_update || change_event)$fatal(1,"spinner event did not pulse");
        spinner[0]=9'h1fe;step();
        if(!spinner_update[0] || change_count[0]!=4)$fatal(1,"second spinner update lost");

        // The helper observes HPS registers, not packet boundaries: separately
        // delivered button halves are two changes, never a manufactured packet.
        joystick[0][15:0]=16'h0001;step();
        joystick[0][31:16]=16'h4000;step();
        if(change_count[0]!=6 || buttons[0]!==32'h40000001)$fatal(1,"button halves discarded");

        saved_count=change_count[0];saved_buttons=buttons[0];
        joystick[1]=32'h80000000;enable[1]=1;step();
        if(!state_update[1] || change_count[1] || change_seen[1])$fatal(1,"P2 baseline counted");
        joystick[1]=32'h00000001;step();
        if(change_count[1]!=1 || change_count[0]!=saved_count || buttons[0]!=saved_buttons)
            $fatal(1,"P1/P2 input isolation failed");

        repeat(300)step();
        if(state_valid!==2'b11 || age_us[0]!=255 || age_us[1]!=255 || change_count[0]!=saved_count)
            $fatal(1,"inactivity invented disconnect/events or time wrapped");

        // Disable is an observation boundary, not a physical unplug. Preserve
        // history, and do not replay values changed while this slot was disabled.
        enable[0]=0;step();joystick[0]=32'h00000010;left_analog[0]=16'h0000;
        repeat(5)step();
        if(state_valid[0] || !state_seen[0] || state_update[0] || change_count[0]!=saved_count || buttons[0]!=saved_buttons)
            $fatal(1,"disabled slot changed saved state/history");
        enable[0]=1;step();
        if(!state_valid[0] || !state_update[0] || change_event[0] || change_count[0]!=saved_count || interval_valid[0])
            $fatal(1,"reenable replayed hidden transitions");
        joystick[0]=0;step();
        if(interval_valid[0] || change_count[0]!=7)$fatal(1,"interval crossed disabled segment");
        repeat(20)begin joystick[0]=~joystick[0];step();end
        if(change_count[0]!=7)$fatal(1,"change counter wrapped");

        // Clear wins for metrics without dropping a concurrent live change.
        clear_stats=1;joystick[0]=32'h12345678;step();clear_stats=0;
        if(change_count || interval_valid || max_interval_us || buttons[0]!==32'h12345678 || !change_event[0])
            $fatal(1,"clear lost state or retained stale interval qualification");
        joystick[0]=0;step();if(interval_valid[0])$fatal(1,"first post-clear change had interval");
        repeat(3)step();joystick[0]=1;step();
        if(!interval_valid[0] || last_interval_us[0]!=4)$fatal(1,"post-clear elapsed interval");

        // Exhaust the signed byte space against arithmetic conversion, and
        // preserve all 32 Main button bits without assuming an HID mapping.
        saved_count=change_count[0];saved_buttons=buttons[0];
        for(integer value=0;value<256;value=value+1)begin
            left_analog[1]={8'h00,value[7:0]};step();
            expected=value<128 ? value+128 : value-128;
            if(analog[1][7:0]!==expected[7:0] || analog[1][15:8]!==8'h80)
                $fatal(1,"signed stick normalization failed at %d",value);
        end
        for(integer bit_index=0;bit_index<32;bit_index=bit_index+1)begin
            joystick[1]=32'h1<<bit_index;step();
            if(buttons[1]!==joystick[1])$fatal(1,"Main button bit %d lost",bit_index);
        end
        if(change_count[0]!=saved_count || buttons[0]!=saved_buttons)$fatal(1,"P2 affected P1");

        reset=1;step();reset=0;step();
        if(change_count || change_seen || interval_valid || !state_update[0] || !state_update[1])
            $fatal(1,"reset/initial baseline lifecycle failed");
        $display("PASS USB input: normalized lanes, change-only metrics, spinner toggles, no fake presence, P1/P2 isolation");
        $finish;
    end
    initial begin #2000000;$fatal(1,"USB input test timed out");end
endmodule
