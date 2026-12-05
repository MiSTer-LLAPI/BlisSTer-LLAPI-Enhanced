// Copyright 2026 Ricardo Saraiva aka RickDangerous (UltimateMiSTer.com)
// SPDX-License-Identifier: GPL-3.0-or-later
// MiSTer's video clock selector requires a PLL output. Keep every diagnostic
// block in one 50 MHz domain while providing the required Cyclone V clock path.
module llapi_test_pll (
    input wire refclk,
    input wire rst,
    output wire outclk_0,
    output wire locked
);
// Hardware is the default. Quartus 20.1 does not define SYNTHESIS for this
// project; simulation must explicitly opt in to the functional clock model.
`ifndef LLAPI_TEST_SIMULATION
    // Keep the exact pll|pll_inst|altera_pll_i hierarchy expected by the
    // unmodified official MiSTer clock groups in sys/sys_top.sdc.
    llapi_test_pll_intel pll_inst (
        .refclk(refclk), .rst(rst), .outclk_0(outclk_0), .locked(locked)
    );
`else
    // Functional simulation only: preserve the 50 MHz input and hold LOCKED
    // low for 127 rising edges. This does not model analog acquisition,
    // jitter, phase error, loss of reference or Cyclone V clock routing.
    reg [6:0] lock_delay = 0;
    assign outclk_0 = refclk;
    assign locked = &lock_delay;
    always @(posedge refclk or posedge rst) begin
        if (rst) lock_delay <= 0;
        else if (!(&lock_delay)) lock_delay <= lock_delay + 1'b1;
    end
`endif
endmodule

`ifndef LLAPI_TEST_SIMULATION
module llapi_test_pll_intel (
    input wire refclk,
    input wire rst,
    output wire outclk_0,
    output wire locked
);
    // Same direct-mode primitive interface as the pinned official Template
    // rtl/pll/pll_0002.v, with a 50 MHz rather than 20 MHz output.
    altera_pll #(
        .fractional_vco_multiplier("false"),
        .reference_clock_frequency("50.0 MHz"),
        .operation_mode("direct"),
        .number_of_clocks(1),
        .output_clock_frequency0("50.000000 MHz"),
        .phase_shift0("0 ps"),
        .duty_cycle0(50),
        .pll_type("General"),
        .pll_subtype("General")
    ) altera_pll_i (
        .refclk(refclk),
        .rst(rst),
        .outclk(outclk_0),
        .locked(locked),
        .fboutclk(),
        .fbclk(1'b0)
    );
endmodule
`endif
