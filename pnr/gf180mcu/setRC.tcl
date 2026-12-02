# Per-layer wire RC for the gf180mcu platforms.
#
# Referenced by `cfg-pdks.gf180mcu_5v.layer-rc-tcl` and
# `cfg-pdks.gf180mcu_3v3.layer-rc-tcl` in ../../root_config.yaml. The P&R flow
# sources it after `read_sdc`, so placement, CTS and repair see wire RC.
#
# The values are the PDK's libs.tech/librelane/config.tcl `LAYERS_RC` and
# nominal `VIAS_R` (a fit from OpenROAD-flow-scripts' gf180 setRC.tcl), in
# the Liberty units: ohm per um and pF per um.

set_layer_rc -layer Metal2 -resistance 2.25636E-01 -capacitance 1.35357E-04
set_layer_rc -layer Metal3 -resistance 2.25636E-01 -capacitance 1.46141E-04
set_layer_rc -layer Metal4 -resistance 2.25636E-01 -capacitance 1.50688E-04
set_layer_rc -layer Metal5 -resistance 5.85545E-02 -capacitance 1.55595E-04

set_layer_rc -via Via1 -resistance 4.5
set_layer_rc -via Via2 -resistance 4.5
set_layer_rc -via Via3 -resistance 4.5
set_layer_rc -via Via4 -resistance 4.5

set_wire_rc -signal -layer Metal3
set_wire_rc -clock -layer Metal4
