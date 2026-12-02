# Power grid for the gf180mcu_3v3 platform.
#
# Referenced by `cfg-pdks.gf180mcu_3v3.pdn-config` in ../../root_config.yaml.
# The P&R flow sources it after tap insertion and then calls `pdngen` itself.
#
# The 3.3 V pads (gf180mcu_ocd_io) keep the IO supplies apart from the core's:
# each pad's DVDD and DVSS pins are on their own nets, which the dvdd and dvss
# pads bring in and the core grid does not reach; its VDD and VSS pins are on
# the core nets, which the vdd and vss pads bring in. The rules cover the
# pads, corners and pad fill, so the pad ring's supply rails are on their nets
# when the pad terminals are placed.

add_global_connection -net VDD -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net VDD -inst_pattern {.*} -pin_pattern {^VNW$}
add_global_connection -net VSS -inst_pattern {.*} -pin_pattern {^VSS$} -ground
add_global_connection -net VSS -inst_pattern {.*} -pin_pattern {^VPW$}
add_global_connection -net DVDD -inst_pattern {.*} -pin_pattern {^DVDD$} -power
add_global_connection -net DVSS -inst_pattern {.*} -pin_pattern {^DVSS$} -ground
global_connect

set_voltage_domain -name CORE -power VDD -ground VSS

source [file join [file dirname [info script]] pdn_core.tcl]
