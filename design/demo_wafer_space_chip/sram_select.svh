// SPDX-FileCopyrightText: © 2025 Project Template Contributors
// SPDX-License-Identifier: Apache-2.0

// The SRAM macro chip_core instantiates, chosen as chip_top.sv chooses it.
// rb reads each source as its own compilation unit, so chip_core.sv cannot
// rely on chip_top.sv's definition.
`ifndef gf180mcu_xxx_ip_sram__sram512x8m8wm1
`ifdef SRAM_gf180mcu_ocd_ip_sram
`define gf180mcu_xxx_ip_sram__sram512x8m8wm1 gf180mcu_ocd_ip_sram__sram512x8m8wm1
`else
`define gf180mcu_xxx_ip_sram__sram512x8m8wm1 gf180mcu_fd_ip_sram__sram512x8m8wm1
`endif
`endif
