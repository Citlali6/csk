## Generated SDC file "OV5640_SDRAM.sdc"

## Copyright (C) 1991-2013 Altera Corporation
## Your use of Altera Corporation's design tools, logic functions 
## and other software and tools, and its AMPP partner logic 
## functions, and any output files from any of the foregoing 
## (including device programming or simulation files), and any 
## associated documentation or information are expressly subject 
## to the terms and conditions of the Altera Program License 
## Subscription Agreement, Altera MegaCore Function License 
## Agreement, or other applicable license agreement, including, 
## without limitation, that your use is for the sole purpose of 
## programming logic devices manufactured by Altera and sold by 
## Altera or its authorized distributors.  Please refer to the 
## applicable agreement for further details.


## VENDOR  "Altera"
## PROGRAM "Quartus II"
## VERSION "Version 13.0.0 Build 156 04/24/2013 SJ Full Version"

## DATE    "Thu Apr 26 15:04:00 2018"

##
## DEVICE  "EP4CE10F17C8"
##


#**************************************************************
# Time Information
#**************************************************************

set_time_format -unit ns -decimal_places 3



#**************************************************************
# Create Clock
#**************************************************************

create_clock -name {clk50} -period 20.000 -waveform { 0.000 10.000 } [get_ports {clk}]
create_clock -name {pclk} -period 16.000 -waveform { 0.000 8.000 } [get_ports {cmos_pclk}]


#**************************************************************
# Create Generated Clock
#**************************************************************



#**************************************************************
# Set Clock Latency
#**************************************************************



#**************************************************************
# Set Clock Uncertainty
#**************************************************************



#**************************************************************
# Set Input Delay
#**************************************************************

set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[0]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[1]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[2]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[3]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[4]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[5]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[6]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_data[7]}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_href}]
set_input_delay -add_delay -rise -max -clock [get_clocks {pclk}]  -3.000 [get_ports {cmos_vsync}]


#**************************************************************
# Set Output Delay
#**************************************************************



#**************************************************************
# Set Clock Groups
#**************************************************************



#**************************************************************
# Set False Path
#**************************************************************

set_false_path -from [get_keepers {*rdptr_g*}] -to [get_keepers {*ws_dgrp|dffpipe_qe9:dffpipe16|dffe17a*}]
set_false_path -from [get_keepers {*delayed_wrptr_g*}] -to [get_keepers {*rs_dgwp|dffpipe_pe9:dffpipe13|dffe14a*}]


#**************************************************************
# Set Multicycle Path
#**************************************************************



#**************************************************************
# Set Maximum Delay
#**************************************************************



#**************************************************************
# Set Minimum Delay
#**************************************************************



#**************************************************************
# Set Input Transition
#**************************************************************

