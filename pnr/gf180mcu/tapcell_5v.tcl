# Well taps and row endcaps for the gf180mcu_5v platform: the 7-track 5 V
# library's filltie every 20 um and its endcap, as the PDK's
# libs.tech/librelane configuration sets them.
#
# Referenced by `cfg-pdks.gf180mcu_5v.tapcell-tcl` in ../../root_config.yaml.

tapcell \
  -distance 20 \
  -tapcell_master gf180mcu_fd_sc_mcu7t5v0__filltie \
  -endcap_master gf180mcu_fd_sc_mcu7t5v0__endcap
