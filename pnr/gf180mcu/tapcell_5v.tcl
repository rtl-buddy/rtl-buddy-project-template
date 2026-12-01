# Well taps and row endcaps for the gf180mcu_5v platform: the 7-track 5 V
# library's filltie every 20 um and its endcap, as the PDK's
# libs.tech/librelane configuration sets them. Rows stop 10 um from each
# macro, outside the halo of the macro's power grid.
#
# Referenced by `cfg-pdks.gf180mcu_5v.tapcell-tcl` in ../../root_config.yaml.

tapcell \
  -distance 20 \
  -halo_width_x 10 \
  -halo_width_y 10 \
  -tapcell_master gf180mcu_fd_sc_mcu7t5v0__filltie \
  -endcap_master gf180mcu_fd_sc_mcu7t5v0__endcap
