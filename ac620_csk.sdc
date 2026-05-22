# AC620 OV5640 LPR Timing Constraints
# Based on vendor baseline SDC with improvements

set_time_format -unit ns -decimal_places 3

# ============================================================================
# Base Clocks
# ============================================================================
create_clock -name {clk50} -period 20.000 -waveform {0.000 10.000} [get_ports {clk}]
create_clock -name {pclk}  -period 23.810 -waveform {0.000 11.905} [get_ports {cmos_pclk}]

# ============================================================================
# Derived Clocks (from PLL)
# ============================================================================
derive_pll_clocks
derive_clock_uncertainty

# ============================================================================
# Input Delays (from baseline)
# ============================================================================
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[0]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[1]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[2]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[3]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[4]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[5]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[6]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_data[7]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_href}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}] -3.000 [get_ports {cmos_vsync}]

# ============================================================================
# Clock Groups — asynchronous CDC domains
# ============================================================================
# The design has three independent clock domains:
#   clk50  (50MHz)  — debug_mode_ctrl
#   pclk   (42MHz)  — ISP + LPR + OCR pipeline
#   clk[2] (VGA 40MHz) — overlay_renderer + debug_video_mux
# CDC between these is handled by cdc_toggle (2-FF toggle synchronizer).
set_clock_groups -asynchronous \
    -group [get_clocks {clk50}] \
    -group [get_clocks {pclk}] \
    -group [get_clocks {u_base|pll|altpll_component|auto_generated|pll1|clk[2]}]

# ============================================================================
# False Paths (from baseline)
# ============================================================================
set_false_path -from [get_keepers {*rdptr_g*}] -to [get_keepers {*ws_dgrp|dffpipe_qe9:dffpipe16|dffe17a*}]
set_false_path -from [get_keepers {*delayed_wrptr_g*}] -to [get_keepers {*rs_dgwp|dffpipe_pe9:dffpipe13|dffe14a*}]

# ============================================================================
# False Paths — CDC toggle synchronizer first stage
# ============================================================================
set_false_path -to [get_keepers {*cdc_toggle:*|dst_toggle_sync[0]*}]
set_false_path -to [get_keepers {*cdc_toggle:*|dst_toggle_sync[1]*}]
