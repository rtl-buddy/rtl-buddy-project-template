# Power grids of the two SRAM macros of demo_wafer_space_chip on the
# gf180mcu_3v3 platform, sourced by pdn_3v3.tcl. Each macro gets its own grid
# with Metal4 straps on its west and east pin columns, plus Metal4 straps
# across it, since its pins block the core grid's Metal4 straps there.
#
# From wafer.space's gf180mcu project template (Apache-2.0),
# librelane/pdn/pdn_3v3_sram.tcl, with LibreLane's PDN variables written out
# (Metal4 vertical, Metal5 horizontal, 10 um halos) and the instances named
# as OpenROAD names them.

define_pdn_grid \
    -macro \
    -instances i_chip_core/sram_0 \
    -name sram_macros_NS \
    -starts_with POWER \
    -halo "10 10"

add_pdn_connect \
    -grid sram_macros_NS \
    -layers "Metal4 Metal5"

add_pdn_connect \
    -grid sram_macros_NS \
    -layers "Metal4 Metal3"

# Add stripes on W/E edges of SRAM
add_pdn_stripe \
    -grid sram_macros_NS \
    -layer Metal4 \
    -width 1.36 \
    -offset 0.68 \
    -spacing 0.28 \
    -pitch 298.30 \
    -starts_with GROUND \
    -number_of_straps 2

# Since the above stripes block the top level PDN at Metal4, add some more stripes
# to improve the PDN's integrity and ensure a better connection for the macro.
add_pdn_stripe \
    -grid sram_macros_NS \
    -layer Metal4 \
    -width 4.00 \
    -offset 50.80 \
    -spacing 0.28 \
    -pitch 48.86 \
    -starts_with GROUND \
    -number_of_straps 5

define_pdn_grid \
    -macro \
    -instances i_chip_core/sram_1 \
    -name sram_macros_WE \
    -starts_with POWER \
    -halo "10 10"

add_pdn_connect \
    -grid sram_macros_WE \
    -layers "Metal4 Metal5"

add_pdn_connect \
    -grid sram_macros_WE \
    -layers "Metal4 Metal3"

# Add stripes on W/E edges of SRAM
add_pdn_stripe \
    -grid sram_macros_WE \
    -layer Metal4 \
    -width 1.36 \
    -offset 0.68 \
    -spacing 0.28 \
    -pitch 319.09 \
    -starts_with POWER \
    -number_of_straps 2

# Since the above stripes block the top level PDN at Metal4, add some more stripes
# to improve the PDN's integrity and ensure a better connection for the macro.
add_pdn_stripe \
    -grid sram_macros_WE \
    -layer Metal4 \
    -width 4.00 \
    -offset 28.0 \
    -spacing 0.28 \
    -pitch 43.50 \
    -starts_with GROUND \
    -number_of_straps 7
