// wafer.space example chip, foundry 5 V library set: gf180mcu_fd_io pads and
// gf180mcu_fd_ip_sram SRAMs. The slot (SLOT_1X1, SLOT_0P5X1, SLOT_1X0P5 or
// SLOT_0P5X0P5) comes from the synthesis run's `defines:`. Pads, SRAMs and
// the ID cells enter as blackboxes; their LEF, Liberty and GDS come from the
// PDK entry and the P&R run.
+define+PAD_gf180mcu_fd_io
+define+SRAM_gf180mcu_fd_ip_sram
+define+SCL_gf180mcu_fd_sc_mcu7t5v0
+incdir+.
-v ../../pdk/gf180mcu/gf180mcuD/libs.ref/gf180mcu_fd_io/verilog/gf180mcu_fd_io__blackbox.v
-v ../../pdk/gf180mcu/gf180mcuD/libs.ref/gf180mcu_fd_ip_sram/verilog/gf180mcu_fd_ip_sram__sram512x8m8wm1__blackbox.v
-F ip.f
chip_top.sv
chip_core.sv
