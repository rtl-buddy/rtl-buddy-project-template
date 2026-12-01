// wafer.space example chip, community 3.3 V library set: gf180mcu_ocd_io pads,
// with IO supplies apart from the core's, and gf180mcu_ocd_ip_sram SRAMs. The
// slot comes from the synthesis run's `defines:`, as in
// demo_wafer_space_chip_5v.f.
+define+PAD_gf180mcu_ocd_io
+define+SRAM_gf180mcu_ocd_ip_sram
+define+SCL_gf180mcu_as_sc_mcu7t3v3
+incdir+.
-v ../../pdk/gf180mcu/gf180mcuD/libs.ref/gf180mcu_ocd_io/verilog/gf180mcu_ocd_io__blackbox.v
-v ../../pdk/gf180mcu/gf180mcuD/libs.ref/gf180mcu_ocd_ip_sram/verilog/gf180mcu_ocd_ip_sram__sram512x8m8wm1__blackbox.v
-F ip.f
chip_top.sv
chip_core.sv
