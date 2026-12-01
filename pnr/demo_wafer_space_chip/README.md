# demo_wafer_space_chip: a wafer.space GF180MCU chip

The example chip of wafer.space's [gf180mcu project template](https://github.com/wafer-space/gf180mcu-project-template) in rtl_buddy form: a counter core with two SRAMs behind a ring of IO pads, with the wafer.space ID cells, marker and logo, a seal ring and metal fill. rtl_buddy takes it from RTL to a GDS that wafer.space's [precheck](https://github.com/wafer-space/gf180mcu-precheck) accepts, checks the GDS, and simulates the routed netlist.

There is one run per wafer.space slot and library set, named `demo_wafer_space_chip_<slot>_<set>`. The slot is one of wafer.space's die sizes: `0p5x0p5`, `0p5x1`, `1x0p5` or `1x1`. The library set picks the standard cells, pads and SRAM:

| Set | Standard cells | Pads | SRAM | Pad supplies |
| --- | --- | --- | --- | --- |
| `5v` | `gf180mcu_fd_sc_mcu7t5v0` | `gf180mcu_fd_io` | `gf180mcu_fd_ip_sram` | Shared with the core |
| `3v3` | `gf180mcu_as_sc_mcu7t3v3` | `gf180mcu_ocd_io` | `gf180mcu_ocd_ip_sram` | DVDD and DVSS, apart from the core's VDD and VSS |

Synthesis, P&R and sign-off use the same run name, so pick the slot and set once and use that name in every command.

## What you need

- Yosys, OpenROAD, KLayout, Magic, Netgen and Icarus Verilog on `PATH`. wafer.space's precheck needs a KLayout built with Ruby 3.
- The gf180mcuD PDK in the gitignored `pdk/gf180mcu/`:

  ```bash
  ./synth/demo_wafer_space_chip/download_pdk.sh
  ```

  It links `pdk/gf180mcu` to `$PDK_ROOT` when that already holds the pinned version, and otherwise fetches it with `ciel`.
- For the precheck: a checkout of [wafer-space/gf180mcu-precheck](https://github.com/wafer-space/gf180mcu-precheck) and a Python environment with its dependencies (LibreLane, `klayout`, `qrcode`, `pillow`). Point `WS_PRECHECK` at the checkout, and `WS_PRECHECK_VENV` at the environment when it is not `$WS_PRECHECK/.venv`.

## Run it

From synthesis to the precheck, for the 0p5x0p5 slot and the 5v set:

```bash
run=demo_wafer_space_chip_0p5x0p5_5v
uv run rb synth $run -c synth/demo_wafer_space_chip/synth.yaml
uv run rb pnr $run -c pnr/demo_wafer_space_chip/pnr.yaml -l 1000 --gds
export WS_PRECHECK=/path/to/gf180mcu-precheck
(cd signoff/demo_wafer_space_chip && uv run rb signoff $run -l 1000 --dispatch slurm)
(cd verif/demo_wafer_space_chip && uv run rb test counter_0p5x0p5_5v_rtl counter_0p5x0p5_5v_gl)
```

- `rb synth` flattens the design, so the core's constant outputs reach the pads as constants that P&R ties off.
- `rb pnr --gds` writes `pnr/demo_wafer_space_chip/artefacts/<run>/chip_top.gds` with the seal ring and metal fill. `pnr.yaml` has no key that writes GDS without `--gds`. The runs set `gds-mode: strict`, so a GDS with a cell missing its layout, or a failed seal ring or fill, fails the run.
- `rb signoff` runs the checks of [`signoff/demo_wafer_space_chip/signoff.yaml`](../../signoff/demo_wafer_space_chip/signoff.yaml): KLayout DRC, antenna and density with the decks and options the precheck uses, Magic DRC, LVS of the whole chip against the routed netlist, and the precheck itself as two external checks, `precheck` and `precheck-cob` (Chip-On-Board packaging). `--dispatch slurm` runs each check as its own Slurm job; without it they run one after another on the local machine. On `0p5x0p5`, KLayout DRC takes about 15 minutes and the precheck about 30; on `1x1` the precheck takes about two hours. Add `--check lvs` (or another check name) to run only some checks.
- `rb test` runs wafer.space's counter test on the RTL and on the routed netlist. The suite has the 0p5x0p5 runs; each gate-level test needs its P&R run first.

## What done looks like

- `rb pnr` passes with `gds_status: complete`, `gds_seal_ring: added` and `gds_metal_fill: added`, and its `drt_antennas.rpt` has no `VIOLATED` line. `rb pnr` does not fail on an antenna violation left after repair; the precheck does.
- `rb signoff` passes: no KLayout DRC, antenna or density violations, LVS clean, and `precheck` and `precheck-cob` exit 0. Magic DRC is advisory, as in wafer.space's own flow; it reports 0 on these runs.
- The RTL and gate-level counter tests pass.

The GDS is then `pnr/demo_wafer_space_chip/artefacts/<run>/chip_top.gds`, ready for wafer.space's submission.

## Where things are

- `design/demo_wafer_space_chip/`: the RTL, the slot defines, and the ID, marker and logo cells under `ip/`. The models pick the library set with LibreLane's `PAD_*`, `SRAM_*` and `SCL_*` defines. `models.yaml` also holds the simulation models of the 0p5x0p5 runs: the RTL with the pads' and SRAMs' models, and the routed netlist through a `netlist:` reference.
- `synth/demo_wafer_space_chip/`: synthesis runs, the SDC and the PDK fetch.
- `pnr/demo_wafer_space_chip/pnr.yaml`: die and core areas and pad order per slot, from wafer.space's `librelane/slots/`, and the fixed locations of the ID cells, logo and SRAMs, from its `librelane/macros/`.
- `pnr/demo_wafer_space_chip/pdn_*.tcl`: the platform's grid and a grid for each SRAM.
- `pnr/gf180mcu/`: the gf180mcu platform files: power grid, wire RC, tracks, taps and the seal ring script. The `gf180mcu_5v` and `gf180mcu_3v3` entries in `root_config.yaml` hold the pad ring, seal ring, metal fill, layer map, sign-off tool and simulation model keys.
- `signoff/demo_wafer_space_chip/signoff.yaml`: the sign-off runs. `signoff/gf180mcu/` holds the Magic rc file that finds the PDK under `pdk/gf180mcu`, and `precheck.sh`, which runs the precheck on one GDS.
- `verif/demo_wafer_space_chip/`: the counter test, a cocotb port of wafer.space's `cocotb/chip_top_tb.py`.

## Attribution

The RTL (`chip_top.sv`, `chip_core.sv`, `slot_defines.svh`), the cells under `design/demo_wafer_space_chip/ip/`, the SDC, the SRAM power grids, the slot and macro placements and the counter test come from wafer.space's gf180mcu project template at commit `01a69b1d2581e11bb1fa3cdd433ccd70d85929be`, under the Apache License 2.0. The files keep their SPDX headers.
