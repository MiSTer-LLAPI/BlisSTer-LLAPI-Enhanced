# Keep the official MiSTer system constraints in sys/sys_top.sdc.
# All core logic uses one PLL-derived 50 MHz clock and a 25 MHz pixel enable.
# The PLL output is required by the official system video clock selectors.
derive_pll_clocks
derive_clock_uncertainty

# The official clock groups identify the core PLL by this hierarchy. Fail
# closed if integration changes make that group empty; do not silently time
# the core and the independently selected HDMI/audio clocks as one domain.
set llapi_core_clocks [get_clocks {*|pll|pll_inst|altera_pll_i|*[*].*|divclk}]
if {[get_collection_size $llapi_core_clocks] != 1} {
    error "LLAPI Tool core PLL does not match the official MiSTer clock group"
}
unset llapi_core_clocks
