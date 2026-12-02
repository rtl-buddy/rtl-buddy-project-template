# Well taps and row endcaps for the gf180mcu_3v3 platform: the 3.3 V
# library's tap_2 every 20 um, at the row ends too, as the PDK's
# libs.tech/librelane configuration sets them. Rows stop 10 um from each
# macro, outside the halo of the macro's power grid.
#
# Referenced by `cfg-pdks.gf180mcu_3v3.tapcell-tcl` in ../../root_config.yaml.

tapcell \
  -distance 20 \
  -halo_width_x 10 \
  -halo_width_y 10 \
  -tapcell_master gf180mcu_as_sc_mcu7t3v3__tap_2 \
  -endcap_master gf180mcu_as_sc_mcu7t3v3__tap_2
