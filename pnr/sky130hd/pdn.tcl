# Power-delivery network for the sky130hd platform.
#
# Referenced by `cfg-pdks.sky130hd.pdn-config` in ../../root_config.yaml. The
# P&R flow sources this file after macro placement and then calls `pdngen`
# itself, the same contract ORFS uses for its `PDN_TCL` variable — so this file
# declares the grid and never runs the generator.
#
# Adapted from OpenROAD-flow-scripts flow/platforms/sky130hd/pdn.tcl
# (BSD-3-Clause, The OpenROAD Project), at the commit pinned in
# ../../synth/demo_tiny_alu_subsys_hier/download_pdk.sh. Two changes from the
# upstream file, both noted where they appear:
#
#   1. Global connections for the OpenRAM macros' vccd1 / vssd1 power pins,
#      which upstream does not carry because its default platform has no
#      memories.
#   2. Comments explaining what the hierarchical flow depends on, since this
#      file is the block-level PDN convention that
#      ../demo_tiny_alu_subsys_hier/README.md documents.
#
# Nangate45 does not use this file: its `cfg-pdks` entry declares no
# `pdn-config`, so no `pdngen` block is emitted and its flow is unchanged.

####################################
# global connections
####################################
# Standard cells: sky130 names its cell rails VPWR / VGND and its well taps
# VPB / VNB.
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDDPE$}
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^VDDCE$}
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {VPWR}
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {VPB}
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSS$} -ground
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^VSSE$}
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {VGND}
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {VNB}

# OpenRAM macros. Their LEF exposes the supply as vccd1 / vssd1 (the Caravel
# user-area net names), which match none of the patterns above — without these
# two lines the SRAM's power pins are left floating and `pdngen` builds a grid
# that reaches every standard cell and no memory.
add_global_connection -net {VDD} -inst_pattern {.*} -pin_pattern {^vccd1$} -power
add_global_connection -net {VSS} -inst_pattern {.*} -pin_pattern {^vssd1$} -ground

global_connect

####################################
# voltage domains
####################################
set_voltage_domain -name {CORE} -power {VDD} -ground {VSS}

####################################
# standard cell grid
####################################
# met1 followpins carry the cell rails; met4/met5 are the coarse straps, and
# met5 is the layer the grid is exposed on. A hardened block built with this
# same file therefore owns met1 through met5 internally and presents its supply
# on met5 — which is what lets the top-level grid land on it, since the top's
# own straps are on met4/met5 too.
define_pdn_grid -name {grid} -voltage_domains {CORE} -pins {met5}
add_pdn_stripe -grid {grid} -layer {met1} -width {0.48} -pitch {5.44} -offset {0} -followpins
add_pdn_stripe -grid {grid} -layer {met4} -width {1.600} -pitch {27.140} -offset {13.570}
add_pdn_stripe -grid {grid} -layer {met5} -width {1.600} -pitch {27.200} -offset {13.600}
add_pdn_connect -grid {grid} -layers {met1 met4}
add_pdn_connect -grid {grid} -layers {met4 met5}

####################################
# macro grid
####################################
# One grid, for the orientations that keep a macro's power pins the way its
# LEF draws them: R0, R180, MX and MY. `-grid_over_boundary` lets the
# top-level met4/met5 straps run across the macro and drop vias onto its pins,
# which is how a hard macro — an OpenRAM SRAM or a hardened partition — is
# tied into the top-level supply. The 2 um halo keeps the via stacks and strap
# ends off the macro edge. It needs the standard-cell rows cut at least as far
# around each macro, which tapcell.tcl does: pdngen fails with PDN-0008 when a
# halo reaches a row the macro does not sit on.
#
# This is the half of the hierarchical convention that lives at the top. The
# other half is the block-level grid above: a block hardened for consumption
# here must expose its supply on met5, and must not route signals on met5 in a
# way that would collide with the parent's straps.
define_pdn_grid -name {CORE_macro_grid_1} -voltage_domains {CORE} -macro \
  -orient {R0 R180 MX MY} -halo {2.0 2.0 2.0 2.0} -default -grid_over_boundary
add_pdn_connect -grid {CORE_macro_grid_1} -layers {met4 met5}

####################################
# macros turned by 90 degrees: not supported
####################################
# Upstream declares a second grid for R90, R270, MXR90 and MYR90 with the same
# met4/met5 connect. It cannot power the macros this platform is used with.
# The OpenRAM SRAM's supply ring is met4 on its vertical sides and met3 on its
# horizontal ones, and a block hardened with pdn_block.tcl exposes vertical
# met4 straps. Turned by 90 degrees the met4 shapes run parallel to the met5
# straps, so no met4/met5 via lands on them and `pdngen` fails with PDN-0232
# and PDN-0233. For the SRAM a met3/met5 connect does not work either: its
# via stack lands on the macro's met4 obstruction. Without a grid for these
# orientations `pdngen` finishes and leaves the macro's supply pins
# unconnected, which only `check_power_grid` reports.
#
# So this file stops the run here, before `pdngen`, and names the macros. The
# flow sources it after macro placement, so every orientation is final.
set turned_macros {}
foreach inst [[::ord::get_db_block] getInsts] {
  if {[[$inst getMaster] isBlock]
      && [lsearch -exact {R90 R270 MXR90 MYR90} [$inst getOrient]] >= 0} {
    lappend turned_macros "[$inst getName] ([$inst getOrient])"
  }
}
if {[llength $turned_macros] > 0} {
  error "pnr/sky130hd/pdn.tcl: the sky130hd power grid cannot power a macro\
turned by 90 degrees: [join $turned_macros {, }]. Place it R0, R180, MX or MY."
}
