# Power grid for the gf180mcu_5v platform.
#
# Referenced by `cfg-pdks.gf180mcu_5v.pdn-config` in ../../root_config.yaml.
# The P&R flow sources it after tap insertion and then calls `pdngen` itself.
#
# The 5 V pads (gf180mcu_fd_io) share the core's supplies: each pad's DVDD and
# VDD pins are on VDD, its DVSS and VSS pins on VSS. The rules cover the pads,
# corners and pad fill, so the pad ring's supply rails are on the core nets
# when the pad terminals are placed.

add_global_connection -net VDD -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net VDD -inst_pattern {.*} -pin_pattern {^VNW$}
add_global_connection -net VDD -inst_pattern {.*} -pin_pattern {^DVDD$}
add_global_connection -net VSS -inst_pattern {.*} -pin_pattern {^VSS$} -ground
add_global_connection -net VSS -inst_pattern {.*} -pin_pattern {^VPW$}
add_global_connection -net VSS -inst_pattern {.*} -pin_pattern {^DVSS$}
global_connect

set_voltage_domain -name CORE -power VDD -ground VSS

source [file join [file dirname [info script]] pdn_core.tcl]
