// Test-only model of the official Main configuration outputs. This is not a
// replacement HPS implementation and must never be added to the Quartus build.
module hps_io #(parameter CONF_STR="") (
    input wire clk_sys,
    inout wire [45:0] HPS_BUS,
    inout wire [35:0] EXT_BUS,
    inout wire [21:0] gamma_bus,
    output reg [1:0] buttons=0,
    output reg [127:0] status=0,
    output reg [31:0] joystick_0=0,
    output reg [31:0] joystick_1=0,
    output reg [15:0] joystick_l_analog_0=0,
    output reg [15:0] joystick_l_analog_1=0,
    output reg [15:0] joystick_r_analog_0=0,
    output reg [15:0] joystick_r_analog_1=0,
    output reg [7:0] joystick_lt_analog_0=0,
    output reg [7:0] joystick_lt_analog_1=0,
    output reg [7:0] joystick_rt_analog_0=0,
    output reg [7:0] joystick_rt_analog_1=0,
    output reg [7:0] paddle_0=0,
    output reg [7:0] paddle_1=0,
    output reg [8:0] spinner_0=0,
    output reg [8:0] spinner_1=0,
    input wire [15:0] joystick_0_rumble,joystick_1_rumble,
    input wire [15:0] joystick_2_rumble,joystick_3_rumble,
    input wire [15:0] joystick_4_rumble,joystick_5_rumble,
    input wire [127:0] status_in,
    input wire status_set,
    input wire [15:0] status_menumask,
    output wire forced_scandoubler,
    output wire [10:0] ps2_key,
    input wire info_req,
    input wire [7:0] info,
    input wire ioctl_wait,new_vmode,video_rotated
);
    assign forced_scandoubler=0;
    assign ps2_key=0;
    task automatic set_option(input integer option_bit,input bit value);
        status[option_bit]=value;
    endtask
endmodule
