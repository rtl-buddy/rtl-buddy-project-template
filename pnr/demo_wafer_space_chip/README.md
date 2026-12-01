# demo_wafer_space_chip: a wafer.space GF180MCU chip

The example chip of wafer.space's [gf180mcu project template](https://github.com/wafer-space/gf180mcu-project-template) in rtl_buddy form: a counter core with two SRAMs behind a ring of IO pads, with the wafer.space ID cells, marker and logo, a seal ring and metal fill. There is one run per wafer.space slot (`0p5x0p5`, `0p5x1`, `1x0p5`, `1x1`) and library set:

| Set | Standard cells | Pads | SRAM | Pad supplies |
| --- | --- | --- | --- | --- |
| `5v` | `gf180mcu_fd_sc_mcu7t5v0` | `gf180mcu_fd_io` | `gf180mcu_fd_ip_sram` | Shared with the core |
| `3v3` | `gf180mcu_as_sc_mcu7t3v3` | `gf180mcu_ocd_io` | `gf180mcu_ocd_ip_sram` | DVDD and DVSS, apart from the core's VDD and VSS |

## What you need

- OpenROAD, Yosys and KLayout on `PATH`.
- The gf180mcuD PDK in the gitignored `pdk/gf180mcu/`:

  ```bash
  ./synth/demo_wafer_space_chip/download_pdk.sh
  ```

  It links `pdk/gf180mcu` to `$PDK_ROOT` when that already holds the pinned version, and otherwise fetches it with `ciel`.

## Run it

```bash
rb synth demo_wafer_space_chip_0p5x0p5_5v -c synth/demo_wafer_space_chip/synth.yaml
rb pnr demo_wafer_space_chip_0p5x0p5_5v -c pnr/demo_wafer_space_chip/pnr.yaml -l 1000 --gds
```

`--gds` writes `artefacts/<run>/chip_top.gds` with the seal ring and metal fill. The runs set `gds-mode: strict`, so a GDS with a cell missing its layout, or a failed seal ring or fill, fails the run.

## Where things are

- `design/demo_wafer_space_chip/`: the RTL, the slot defines, and the ID, marker and logo cells under `ip/`. The models pick the library set with LibreLane's `PAD_*`, `SRAM_*` and `SCL_*` defines.
- `synth/demo_wafer_space_chip/`: synthesis runs, the SDC and the PDK fetch.
- `pnr/demo_wafer_space_chip/pnr.yaml`: die and core areas and pad order per slot, from wafer.space's `librelane/slots/`, and the fixed locations of the ID cells, logo and SRAMs, from its `librelane/macros/`.
- `pnr/demo_wafer_space_chip/pdn_*.tcl`: the platform's grid and a grid for each SRAM.
- `pnr/gf180mcu/`: the gf180mcu platform files: power grid, wire RC, tracks, taps and the seal ring script. The `gf180mcu_5v` and `gf180mcu_3v3` entries in `root_config.yaml` hold the pad ring, seal ring, metal fill and layer map keys.

## Attribution

The RTL (`chip_top.sv`, `chip_core.sv`, `slot_defines.svh`), the cells under `design/demo_wafer_space_chip/ip/`, the SDC, the SRAM power grids and the slot and macro placements come from wafer.space's gf180mcu project template at commit `01a69b1d2581e11bb1fa3cdd433ccd70d85929be`, under the Apache License 2.0. The files keep their SPDX headers.
