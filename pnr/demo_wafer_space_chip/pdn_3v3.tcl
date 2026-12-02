# Power grid of demo_wafer_space_chip on the gf180mcu_3v3 platform: the
# platform's grid and a grid for each SRAM macro. Named by the runs'
# `pdn-config` in pnr.yaml.

source [file join [file dirname [info script]] .. gf180mcu pdn_3v3.tcl]
source [file join [file dirname [info script]] pdn_sram_3v3.tcl]
