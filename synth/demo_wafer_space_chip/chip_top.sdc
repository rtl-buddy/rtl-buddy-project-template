# Timing constraints of the wafer.space example chip: the wafer.space
# template's chip_top.sdc with its LibreLane variables written out. 25 MHz
# clock from the clk pad's core-side output; IO delays at 20 % of the period;
# the PDK's LibreLane defaults for uncertainty, transition and derating.
set clock_period 40.0
set io_delay [expr {$clock_period * 0.2}]

create_clock [get_pins clk_pad/Y] -name clk_PAD -period $clock_period
set clocks [get_clocks clk_PAD]

set_max_fanout 10 [current_design]
set_max_transition 3 [current_design]
set_max_capacitance 0.2 [current_design]

set bidir_ports [get_ports {bidir_PAD[*]}]
set_input_delay -min 0 -clock $clocks $bidir_ports
set_input_delay -max $io_delay -clock $clocks $bidir_ports
set_output_delay $io_delay -clock $clocks $bidir_ports

set input_ports [get_ports {rst_n_PAD input_PAD[*]}]
set_input_delay -min 0 -clock $clocks $input_ports
set_input_delay -max $io_delay -clock $clocks $input_ports

set_load 0.07291 [all_outputs]

set_clock_uncertainty 0.25 $clocks
set_clock_transition 0.15 $clocks
set_timing_derate -early 0.95
set_timing_derate -late 1.05
