# The core power grid both gf180mcu platforms share, sourced by pdn_5v.tcl and
# pdn_3v3.tcl after their global connections and voltage domain.
#
# Metal1 follow-pin rails, 5 um Metal4 and Metal5 straps on a 75 um pitch,
# and a 25 um Metal4/Metal3 core ring that connects on Metal2 to the supply
# pins of the pad ring around it. The strap offsets and ring spacing are the
# PDK's libs.tech/librelane defaults; the widths, pitch and ring are
# wafer.space's chip template.

define_pdn_grid -name stdcell_grid -starts_with POWER -voltage_domains {CORE}

add_pdn_stripe -grid stdcell_grid -layer Metal1 -width 0.6 -followpins
add_pdn_stripe -grid stdcell_grid -layer Metal4 -width 5 -spacing 1 \
  -pitch 75 -offset 16.32 -starts_with POWER -extend_to_core_ring
add_pdn_stripe -grid stdcell_grid -layer Metal5 -width 5 -spacing 1 \
  -pitch 75 -offset 16.65 -starts_with POWER -extend_to_core_ring

add_pdn_ring -grid stdcell_grid -layers {Metal4 Metal3} -widths {25 25} \
  -spacings {1.7 1.7} -core_offset {6 6} \
  -connect_to_pads -connect_to_pad_layers {Metal2}

add_pdn_connect -grid stdcell_grid -layers {Metal1 Metal4}
add_pdn_connect -grid stdcell_grid -layers {Metal4 Metal5}
add_pdn_connect -grid stdcell_grid -layers {Metal4 Metal3}
add_pdn_connect -grid stdcell_grid -layers {Metal4 Metal2}
add_pdn_connect -grid stdcell_grid -layers {Metal3 Metal2}

define_pdn_grid -macro -default -name macro -starts_with POWER -halo {10 10}
add_pdn_connect -grid macro -layers {Metal4 Metal5}
