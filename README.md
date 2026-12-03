# RTL Buddy project template

Start a Verilog or SystemVerilog project with a working design and test. This template gives you a Python environment with RTL Buddy, starter files for your own blocks, and examples you can try as your project grows.

## Setup

1. Open the [template repository](https://github.com/rtl-buddy/rtl-buddy-project-template) on GitHub. Select **Use this template**, then **Create a new repository**.
2. Choose the owner, name, and visibility for your project. Select **Create repository from template**.
3. On your new repository's page, open **Code**, select **HTTPS**, and copy the URL.

You can also ask an agent to guide you through setup. Give it this README and ask it to walk you through creating your repository and running the `basic` test. Once you have a local copy, open that project in the agent so it can read [`AGENTS.md`](AGENTS.md).

For the first test, you need Git, [uv](https://docs.astral.sh/uv/getting-started/installation/), and Verilator 5.054 with Clang and Make. See [rtl-buddy-tools](https://github.com/rtl-buddy/rtl-buddy-tools) for the pinned Verilator build.

In a terminal, clone the URL you copied and enter the new directory. Replace the example URL and `YOUR-REPO` with your own. The last command sets up the Python 3.11 environment and installs the packages listed in [`uv.lock`](uv.lock), including RTL Buddy.

```bash
git clone https://github.com/YOUR-OWNER/YOUR-REPO.git
cd YOUR-REPO
uv sync --locked --python 3.11
```

## Quick Start

From the root of your new project, run `basic`. This test checks operations such as addition and shifts in a small arithmetic and logic unit (ALU).

```bash
(cd verif/demo_tiny_alu && uv run rb test basic)
```

Look for `PASS` next to `basic` in the results table. The simulation log is at `verif/demo_tiny_alu/artefacts/basic/test.log`.

If RTL Buddy cannot find Verilator, run `uv run rb tool-check --explain verilator`. If the build log reports a missing `lz4.h` or `zlib.h`, install the matching development package for your system so Verilator can build its waveform writer. For other setup and build errors, start with `verif/demo_tiny_alu/rtl_buddy.log`.

## Make it your project

1. Copy the [starter design](design/template/), [specification](spec/template/), and [test suite](verif/template/) into directories for your first block. Use the new block's name in its files and model and test entries.
2. Add your RTL to the block's `models.yaml` and describe the test in its `tests.yaml`. Run that test on its own first, then add the suite to [`regression.yaml`](regression.yaml) so it runs with the rest of your tests.
3. Set project-wide simulator and tool settings in [`root_config.yaml`](root_config.yaml). Keep these YAML files with your RTL in Git so teammates can review and run the same setup.
4. Keep the examples you want to learn from or reuse. When you remove a demo, also remove its entries from regressions and any other configs that point to it. Rewrite `README.md` and [`AGENTS.md`](AGENTS.md) to describe your project.

After `uv sync`, you can run `uv run rb skill install` to make the RTL Buddy skills available in Claude Code or Codex. When an agent helps you make a change, ask it to explain the YAML it proposes and run a test that checks the change. Review the result and configuration diff along with the RTL.

## Repository layout

| Path | What to find there |
| --- | --- |
| [`design/`](design/), [`spec/`](spec/), [`verif/`](verif/) | RTL and model file lists, specifications, and test suites. The starter files live under `template/` in each directory. |
| [`common/`](common/), [`design/common/`](design/common/) | Shared testbench helpers and reusable RTL such as synchronizers and the dual-clock FIFO. |
| [`synth/`](synth/), [`pnr/`](pnr/), [`power/`](power/), [`signoff/`](signoff/) | Run configurations and scripts for synthesis, layout, power analysis, and sign-off. |
| [`fpv/`](fpv/), [`fpga/`](fpga/), [`lint/`](lint/) | Formal verification, FPGA implementation, and lint examples. |
| [`root_config.yaml`](root_config.yaml) | Project-wide settings for simulators, external tools, and defaults. |
| [`pyproject.toml`](pyproject.toml), [`uv.lock`](uv.lock) | Python dependencies and their exact versions. |

## Explore the examples

| What you want to try | Start here |
| --- | --- |
| Read the small ALU's design and see how a test checks it against a Python model | [ALU design](design/demo_tiny_alu/README.md) and [test walkthrough](verif/demo_tiny_alu/README.md) |
| Run the ALU with a different testbench or simulator | [cocotb](verif/demo_tiny_alu_cocotb/README.md), [SystemC](verif/demo_tiny_alu_sc/README.md), and [Icarus Verilog](verif/icarus_smoke/README.md) |
| Trace specifications to tests or check that a model elaborates | [ALU specification](spec/demo_tiny_alu/README.md), [model profiles](design/demo_tiny_alu/README.md), and [elaboration regression](elab_regression.yaml) |
| Open a waveform or review coverage and test reports | [Waveforms and test reports](verif/demo_tiny_alu/README.md), [Coverview](coverview.md), and the [browser hub guide](https://rtl-buddy.github.io/rtl_buddy/latest/concepts/hub/) |
| Verify an ALU subsystem with two clocks and a register interface | [Subsystem specification](spec/demo_tiny_alu_subsys/README.md) and [subsystem tests](verif/demo_tiny_alu_subsys/README.md) |
| Regenerate the subsystem's registers after editing their SystemRDL definition | [Register source](spec/demo_tiny_alu_subsys/demo_tiny_alu_subsys_csr.rdl) and [generation script](design/demo_tiny_alu_subsys/gen_demo_tiny_alu_subsys_csr.sh) |
| Check clock-domain crossings or run FPGA implementation | [CDC examples](lint/cdc/), [constraint check script](lint/cdc/check_cdc_xdc.sh), and [open FPGA walkthrough](fpga/demo_cdc_open/README.md) |
| Prove properties or check which deliberate design changes your properties catch | [Formal verification and mutation testing examples](design/demo_abv/README.md) |
| Measure traffic through an AXI interconnect or use third-party RTL | [AXI traffic example](design/demo_axi_2x2/README.md) and [vendored AXI example](design/demo_pulp_platform_axi/README.md) |

## Run the tests together

From the project root, run the tests listed in [`regression.yaml`](regression.yaml).

```bash
uv run rb regression
```

The default level runs the basic checks used by [Verilator CI](.github/workflows/verilator.yml), including a test that needs [SystemC](verif/demo_tiny_alu_sc/README.md#prerequisites). To run the larger examples used by [nightly CI](.github/workflows/nightly.yml), initialize the vendor submodules with `git submodule update --init --recursive` and use `uv run rb regression -l 1000`. The regression file lists the levels and any extra setup.

## Physical implementation

Start with [ALU synthesis](synth/demo_tiny_alu/README.md) if you want to turn RTL into gates. For a mapped subsystem run, [download the Nangate45 library](synth/demo_tiny_alu_subsys/download_pdk.sh), then use the subsystem's [synthesis configuration](synth/demo_tiny_alu_subsys/synth.yaml) and [place-and-route configuration](pnr/demo_tiny_alu_subsys/pnr.yaml). The [Features Tour](https://rtl-buddy.github.io/rtl_buddy/latest/tour/#synthesize) shows the commands and their output. The subsystem's [power configuration](power/demo_tiny_alu_subsys/power.yaml) includes a run that combines its power data with the synthesis area report.

| What you want to try | Walkthrough |
| --- | --- |
| Harden two blocks separately and assemble them on sky130hd | [Hierarchical place-and-route](pnr/demo_tiny_alu_subsys_hier/README.md) |
| Time a design across several sky130hd corners | [Multi-corner sign-off](pnr/demo_tiny_alu_subsys_mc/README.md) |
| Place a hard macro with OpenROAD | [Hard macro example](synth/demo_synth_macro/README.md) |
| Place, route, and analyze power on ASAP7 | [ASAP7 walkthrough](pnr/demo_tiny_alu_subsys_asap7/README.md) |
| Run a GF180MCU chip through wafer.space precheck | [wafer.space chip walkthrough](pnr/demo_wafer_space_chip/README.md) |

## Find help

Use `uv run rb --help` to see the commands or `uv run rb docs list` to find the help pages that ship with your installed version. For workflow setup and configuration, start with the [RTL Buddy documentation](https://rtl-buddy.github.io/rtl_buddy/latest/).

For contributors testing a change to RTL Buddy or its CDC checker against this project, use a separate worktree from [`dev/local-rtl-buddy`](https://github.com/rtl-buddy/rtl-buddy-project-template/tree/dev/local-rtl-buddy) and point the editable source at the checkout you want to test. See [project-template validation](https://rtl-buddy.github.io/rtl_buddy/latest/development/project-template/).
