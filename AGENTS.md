# AGENTS.md - rtl-buddy-proj-template

## Role

This repo is both:

- a starter RTL project template for `rtl_buddy`
- a runnable reference project that demonstrates the expected repo layout

The project should stay runnable. `design/demo_tiny_alu/` is the primary small working example and should not be left broken. Larger demos may require optional external tools, but their configs and docs should stay internally consistent.

## Block Categories

Blocks shipped with this template fall into four categories. Preserve this categorisation in new work: name reusable leaf IP without a prefix, keep starter skeletons under `template/`, name integrated demos with `demo_*`, and keep third-party vendor examples explicit.

- **Base IP** — leaf, reusable components (`apb`, `ip_cdc_sync`,
  `ip_cdc_handshake`, `ip_async_fifo`). No prefix.
- **Workflow templates** — `template/` skeletons that show the
  expected spec/design/verif/test shape for a new block. Copy these
  when starting fresh.
- **Demo blocks** — `demo_*` end-to-end examples that exercise
  specific rtl_buddy capabilities (`demo_tiny_alu`,
  `demo_tiny_alu_cocotb`, `demo_tiny_alu_sc`,
  `demo_tiny_alu_subsys`, `demo_tiny_alu_subsys_hier`,
  `demo_tiny_alu_subsys_mc`, `demo_tiny_alu_subsys_asap7`,
  `demo_wafer_space_chip`, `demo_cdc_src_sync`, the grouped
  `demo_abv` family, `demo_elab_guard`, `demo_axi_2x2`, and
  `demo_pulp_platform_axi`).
  Safe to delete when starting a new project, after removing their
  regression/config references. `demo_tiny_alu_subsys_hier` is not a
  separate design — it is a second set of flow configs over
  `demo_tiny_alu_subsys`, on sky130hd instead of Nangate45.
  `demo_tiny_alu_subsys_mc` and `demo_tiny_alu_subsys_asap7` are the
  same kind of flow-config set: the flat netlist signed off at three
  sky130hd corners, and the compute partition on ASAP7.
- **Focused smoke suites** — small backend or tool smoke tests such as
  `icarus_smoke`, which are intentionally minimal and may not follow
  the `demo_*` naming pattern.

Preserve this categorisation in new work — name new leaf IP without a
prefix, new demos with `demo_*`, keep backend/tool smoke suites small
and clearly named, and don't touch `template/` unless you're updating
the starter skeleton itself. The ABV/formal demos are a
special grouped family: their design models live under `design/demo_abv/`,
while their run configs live under `fpv/demo_abv/<block>/` and, where
applicable, `verif/demo_abv/<block>/`.

## This Is A Template Repo

This is a GitHub template repo. New projects are created from it via the "Use this template" button on GitHub, not by forking. It contains template structure, example designs, and `rtl_buddy` integration that downstream projects inherit.

### When Creating A New Project From This Template

Rewrite the following files so they describe the new project, not this template:

- **`README.md`** - replace template descriptions with the new project's name, purpose, and team-specific notes.
- **`CLAUDE.md` / `AGENTS.md`** - keep the `rtl_buddy` workflow guidance, but rewrite role and layout sections for the new project.

Remove or update anything that refers to:

- example project names or block names that no longer apply
- private infrastructure, private links, or organization-specific paths
- vendoring or dependency arrangements that the new project does not use
- demo or smoke blocks that were removed from `design/`, `verif/`, `fpv/`, `fpga/`, `lint/`, or regression configs
- optional tool flows that the new project will not support

The `rtl_buddy` workflow sections below are worth keeping in downstream projects because they describe how to use the toolchain inside a project repo.

## Important Paths

```text
root_config.yaml                         # builders, platforms, tools, defaults
regression.yaml                          # top-level sim regression list
elab_regression.yaml                     # named model elaboration profiles
hier_regression.yaml                     # hierarchy views rendered by rb hier-regression
synth_regression.yaml                    # top-level synth regression list
fpv_regression.yaml                      # top-level formal regression list
fpga_regression.yaml                     # top-level FPGA implementation regression list
design/template/                         # starter RTL skeleton
spec/template/                           # starter spec traceability skeleton
verif/template/                          # starter verification skeleton
design/demo_tiny_alu/                    # primary leaf demo design
verif/demo_tiny_alu*/                    # SV, cocotb, and SystemC peer suites
design/icarus_smoke/                     # minimal design for the Icarus smoke suite
verif/icarus_smoke/                      # minimal Icarus builder-selection example
verif/demo_elab_guard/                   # elaboration-time parameter guard + its `xfail_stage: compile` negative control
.github/workflows/icarus.yml             # dedicated Icarus CI coverage
.github/workflows/xezim.yml              # dedicated xezim CI coverage (builds xezim from source, cached per tag)
lint/cdc/cdc.yaml                        # CDC analyses, including slang and blackbox examples
power/demo_tiny_alu_subsys/power.yaml    # `rb power` runs; the static one carries `phys-run` for a merged physical model
pnr/demo_tiny_alu_subsys/                # `rb pnr` Nangate45 flat flow
pnr/demo_tiny_alu_subsys_hier/           # sky130hd hierarchical P&R pipeclean, plus planner files in plan/ and staged, repair and probe runs (read its README first)
pnr/demo_tiny_alu_subsys_mc/             # sky130hd multi-corner P&R with per-corner SDC and SRAM Liberty and signoff gates (read its README first)
pnr/sky130hd/                            # sky130hd hooks: PDN (top-level and block-level) + row cutting around macros
pnr/demo_tiny_alu_subsys_asap7/          # ASAP7 flat P&R from an ORFS platform (read its README first)
pnr/demo_synth_macro/                    # sky130hd hard macro hardened, then placed in a top by RTL-MP and by a run hook
pnr/asap7/                               # asap7 hooks: PDN + tap/endcap Tcl
pnr/demo_wafer_space_chip/               # wafer.space GF180MCU chip, RTL to precheck-clean GDS, per slot and library set (read its README first)
pnr/gf180mcu/                            # gf180mcu hooks: PDN, wire RC, tracks, taps + seal ring script
signoff/demo_wafer_space_chip/           # `rb signoff` of the wafer.space chip: KLayout and Magic DRC, LVS, wafer.space precheck
signoff/gf180mcu/                        # Magic rc file for pdk/gf180mcu + precheck wrapper (WS_PRECHECK)
verif/demo_wafer_space_chip/             # the chip's counter test on the RTL and the routed netlist (Icarus, reglvl 5000)
power/demo_tiny_alu_subsys_asap7/        # ASAP7 power on the split-Liberty TT corner, static and post-P&R
fpga/demo_cdc_open/                      # openXC7 FPGA flow example
fpv/demo_abv/                            # FPV and ABV examples
pyproject.toml                           # uv-managed project environment and rtl_buddy dependency pin
uv.lock                                  # committed lockfile for reproducible project setup
.python-version                          # pinned Python version for uv
```

The `rtl_buddy` agent skill family is bundled inside the `rtl_buddy` wheel and materialized on demand with `uv run rb skill install`. Default scope is user-level (`~/.claude/skills/rtl-buddy/`, `~/.codex/skills/rtl-buddy/`); `--project` installs into `.claude/skills/` and `.agents/skills/` under the project root instead (`rtl-buddy/` plus its `rtl-buddy-*` siblings). Every project-level skill dir is gitignored.

## Fresh Clone Setup

### Prerequisites (install externally)

Required for the base sanity path:

- **uv** - install from Astral and make sure it is on `PATH`.
- **Python 3.11** - standard interpreter for this repo; `.python-version` pins it for uv.
- **Verilator** - built at a pinned revision by [rtl-buddy-tools](https://github.com/rtl-buddy/rtl-buddy-tools) (`make verilator`).
- **Verible** - deployed by [rtl-buddy-tools](https://github.com/rtl-buddy/rtl-buddy-tools) (`make verible`; one pinned version on macOS and Linux). A PATH install (e.g. the Verible releases) also works via rb's documented PATH fallback.

Feature-dependent tools include Icarus Verilog (required for `verif/icarus_smoke/` and the dedicated Icarus CI path; `brew install icarus-verilog` on macOS, `apt install iverilog` on Debian/Ubuntu), xezim (`cargo install --git https://github.com/aionhw/xezim --tag 0.11.3 --locked`; `-B xezim` runs the same suites the xezim CI path does), VCS, SystemC, Yosys, yosys-slang, OpenROAD, KLayout, Surfer, Coverview, PeakRDL, SymbiYosys plus a solver, `rtl-buddy-cdc`, `rtl-buddy-xeno`, and `rtl-buddy-axi-profiler`. The README gives the current install notes and which demo uses each tool.

If you plan to use `demo_pulp_platform_axi`, initialise the vendor submodules after cloning:

```bash
git submodule update --init --recursive
```

### Setup steps

```bash
uv sync --locked --python 3.11
```

This installs the locked project environment. Run it once after cloning and again whenever `pyproject.toml` or `uv.lock` changes.

Install the `rtl_buddy` agent skill once per machine so AI-assisted workflows can use it:

```bash
uv run rb skill install
```

Re-run after upgrading `rtl_buddy`. Use `--project` to install into this repo instead of your user home; `uv run rb skill --help` shows all options.

Optionally, wire up the Neovim editor integration - one command installs the unified [`rtl-buddy-nvim`](https://github.com/rtl-buddy/rtl-buddy-nvim) plugin (hub auto-connect plus `rb wave` inline signal-value annotations), with no manual plugin clone or `init.lua` edits:

```bash
uv run rb nvim-install
```

Re-run with `--update` after upgrading `rtl_buddy`. See the [wave / nvim docs](https://rtl-buddy.github.io/rtl_buddy/latest/concepts/wave/#nvim-setup).

## wafer.space Chip Demo

`demo_wafer_space_chip` is wafer.space's GF180MCU example chip (a counter and two SRAMs behind an IO pad ring) taken from RTL to a GDS that wafer.space's precheck accepts. Each run is `demo_wafer_space_chip_<slot>_<set>`: the slot is `0p5x0p5`, `0p5x1`, `1x0p5` or `1x1`, and the set is `5v` (foundry cells, pads and SRAM) or `3v3` (community 3.3 V ones). The same name selects the synthesis, P&R and sign-off run. It needs Yosys, OpenROAD, KLayout, Magic, Netgen and Icarus Verilog, and `WS_PRECHECK` set to a checkout of wafer-space/gf180mcu-precheck for the precheck.

```bash
./synth/demo_wafer_space_chip/download_pdk.sh
run=demo_wafer_space_chip_0p5x0p5_5v
uv run rb --machine synth $run -c synth/demo_wafer_space_chip/synth.yaml
uv run rb --machine pnr $run -c pnr/demo_wafer_space_chip/pnr.yaml -l 1000 --gds
(cd signoff/demo_wafer_space_chip && uv run rb --machine signoff $run -l 1000 --dispatch slurm)
(cd verif/demo_wafer_space_chip && uv run rb --machine test counter_0p5x0p5_5v_rtl counter_0p5x0p5_5v_gl)
```

Done means: `rb pnr` passes with `gds_status: complete` and the seal ring and fill `added`; `rb signoff` passes, with KLayout DRC, antenna and density clean, LVS clean and both `precheck` and `precheck-cob` passing (Magic DRC is advisory); and both counter tests pass. Read [`pnr/demo_wafer_space_chip/README.md`](pnr/demo_wafer_space_chip/README.md) before changing the demo.

## rtl_buddy Development Overrides

Normal project work should stay on the pinned dependencies in `pyproject.toml` / `uv.lock`.

For validating unreleased `rtl_buddy` and/or `rtl-buddy-cdc` changes against this project, a standing branch exists:

- **`dev/local-rtl-buddy`** - identical to `main` except for editable `[tool.uv.sources]` overrides in `pyproject.toml` that point the toolchain at sibling local checkouts:

  ```toml
  rtl_buddy     = { path = "../../../rtl_buddy",     editable = true }
  rtl-buddy-cdc = { path = "../../../rtl-buddy-cdc", editable = true }
  ```

  The `rtl_buddy` version pin is relaxed so the editable checkout (a dynamic dev version) satisfies it. Check the branch out in a worktree (e.g. `.worktrees/dev-local/`) and test against whichever branches are checked out in the sibling `rtl_buddy/` and `rtl-buddy-cdc/` repos. Keep only the override(s) you actually need - if you're testing just `rtl_buddy`, drop the `rtl-buddy-cdc` line (and vice versa) and re-run `uv lock`. Not meant to be merged.

This branch is the standard place to validate `rtl_buddy` / `rtl-buddy-cdc` feature branches end-to-end before publishing a release. Keep `main` on the pinned PyPI/git dependencies so day-to-day clones stay reproducible.

## Validation Commands

Use this repo to validate the project setup and `rtl_buddy` integration. Prefer `--machine` when an agent will parse the result.

```bash
# from repo root
uv run rb --machine regression -c regression.yaml
uv run rb --machine regression -c regression.yaml -l 1000
uv run rb --machine elab demo_tiny_alu -c design/demo_tiny_alu/models.yaml
uv run rb --machine elab-regression -c elab_regression.yaml -l 1
uv run rb --machine hier-regression -c hier_regression.yaml -l 1
uv run rb --machine cdc-regression -c lint/cdc/cdc_regression.yaml
uv run rb --machine fpv-regression -c fpv_regression.yaml
uv run rb --machine fpga-regression -c fpga_regression.yaml -l 1000
uv run rb --machine synth-regression -c synth_regression.yaml
uv run rb --machine filelist demo_tiny_alu -c design/demo_tiny_alu/models.yaml
uv run rb --machine verible syntax design/demo_tiny_alu/demo_tiny_alu.sv
uv run rb --machine spec list
uv run rb --machine spec check-design
uv run rb --machine spec check-coverage

# Physical metrics — read-only over artefacts already on disk; no tool runs.
# `rb synth demo_tiny_alu_subsys_synth_generic` is enough to populate one
# (per-module cell counts, no area); the tech-mapped + power pair below needs
# the Nangate45 PDK and an `openroad` build.
uv run rb --machine phys runs
uv run rb --machine phys summary --limit 0

# Icarus compatibility checks (requires Icarus Verilog 12 on PATH)
(cd verif/icarus_smoke && uv run rb --machine test basic)
(cd verif/demo_tiny_alu && uv run rb --machine -B icarus test basic)
(cd verif/demo_tiny_alu_cocotb && uv run rb --machine -B icarus test cocotb_random)

# xezim checks (requires xezim on PATH)
(cd verif/icarus_smoke && uv run rb --machine -B xezim test basic)
(cd verif/demo_tiny_alu && uv run rb --machine -B xezim -M cov test flags)

# CDC constraint freshness/audit loop for the FPGA CDC demo
./lint/cdc/check_cdc_xdc.sh

# from suite dir
cd verif/demo_tiny_alu
uv run rb --machine test basic

# Icarus backend smoke suite; requires iverilog + vvp on PATH
cd ../icarus_smoke
uv run rb --machine test basic
uv run rb --machine --builder verilator test basic

# Hierarchy rendering (rtl-buddy-view #99). `--view dut` (default)
# renders the model's module tree rooted at its DUT; `--view tb`
# renders the testbench tree with the DUT called out as a subtree,
# using the test's tb.toplevel to anchor the new --tb-top flag.
uv run rb --machine hier demo_tiny_alu                   --format tree   # DUT view
uv run rb --machine hier basic --view tb --format tree                   # TB view

cd ../demo_tiny_alu_cocotb
uv run rb --machine test cocotb_random

cd ../demo_tiny_alu_sc       # requires $SYSTEMC_HOME or cfg-systemc.home set
uv run rb --machine test basic_sc

cd ../demo_axi_2x2
uv run rb --machine test basic_traffic
uv run rb --machine axi-profile run basic_traffic

# from an FPV suite dir
cd fpv/demo_abv/demo_abv_basic
uv run rb --machine fpv          # runs every verification in fpv.yaml
uv run rb --machine fpv --list   # dry-list verification names
```

`test` and `randtest` are typically run from the suite directory so relative testbench paths resolve correctly. Likewise, run `fpv` from the suite directory that contains the relevant `fpv.yaml`, and run `fpv-regression` from the repo root.

`hier --view tb` requires the test's testbench entry in `tests.yaml` to carry a `toplevel:` field (the SV module name at the testbench's root). All shipped templates include this; new suites copied from `verif/template/` inherit it. Without `toplevel:`, `--view tb` silently degrades to the DUT-rooted view.

## When rtl_buddy Changes

- Review recent `rtl_buddy` changes against this template's README, configs, and examples. New user-facing features should be either demonstrated in a focused example or explicitly called out as intentionally out of scope.
- Add or adjust examples in `design/`, `verif/`, `spec/`, `fpv/`, `fpga/`, `synth/`, `pnr/`, `lint/`, or the regression configs if the feature needs visible coverage.
- Update the pinned `rtl_buddy` dependency and refresh `uv.lock`.
- Re-run `uv run rb skill install --force` (add `--project` if you use project-scoped skill files) so the installed skill content matches the new rtl_buddy version.
- Re-check feature-dependent dependencies in `pyproject.toml`, especially git-pinned tools such as `rtl-buddy-cdc`, `rtl-buddy-xeno`, and `rtl-buddy-axi-profiler`.
- Commit relevant example, documentation, and configuration changes together with the dependency pin (`pyproject.toml` / `uv.lock`); installed skill files are gitignored.
