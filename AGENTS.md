# RTL Buddy project template

This repository is a starter project and a runnable example of `rtl_buddy`.

## Start your own RTL project

If you’re starting your own RTL project, give your coding agent this repository and ask it to walk you through [Setup](README.md#setup). It can help you use GitHub’s **Use this template**, clone your new repository, and set up Verilator and the locked Python environment. From your project root, run `(cd verif/demo_tiny_alu && uv run rb test basic)`. Ask the agent to show you `PASS` for `basic` and open `verif/demo_tiny_alu/artefacts/basic/test.log`. See [Quick Start](README.md#quick-start) for setup and build errors. After setup, install the `rtl-buddy` skills with `uv run rb skill install --project` to guide the agent as you [add your first block](README.md#make-it-your-project).

## Maintain the examples

- Keep [the tiny ALU](design/demo_tiny_alu/) and [its test suite](verif/demo_tiny_alu/) runnable as the smallest complete example.
- Use block names such as `apb` for reusable IP. Name demos `demo_*` and keep tool smoke suites small and clearly named, such as `icarus_smoke`. Identify any third-party sources and submodules an example uses.
- Copy the [spec](spec/template/), [design](design/template/), and [verification](verif/template/) skeletons to start a block. Edit those directories only to change what future copies inherit.
- Keep the grouped `demo_abv` designs in [design/demo_abv](design/demo_abv/). Put their formal and simulation runs in block subdirectories of [fpv/demo_abv](fpv/demo_abv/) and [verif/demo_abv](verif/demo_abv/).
- Read the example's README before changing its flow. Update the design's `models.yaml`, the suite's `tests.yaml`, and the regression manifests where a change affects them. Preserve `toplevel:` in testbench entries so `rb hier --view tb` can find the testbench root. Project-wide tools and defaults belong in [root_config.yaml](root_config.yaml).
- For changes to the ALU subsystem registers, edit the [SystemRDL source](spec/demo_tiny_alu_subsys/demo_tiny_alu_subsys_csr.rdl) and regenerate the SystemVerilog with the [register generator](design/demo_tiny_alu_subsys/gen_demo_tiny_alu_subsys_csr.sh).
- For the wafer.space example, use the [chip walkthrough](pnr/demo_wafer_space_chip/README.md). Its synthesis, place-and-route, and sign-off runs share a name for each slot and library set.

## Validate a change

Run the affected test or flow in the locked project environment with `uv run rb`. Use `--machine` when parsing results. Use the Quick Start test to check the simplest simulation path.

Follow the tiers in [regression.yaml](regression.yaml). The per-push tier is level 0 and includes a SystemC test. Level 1000 adds suites with more dependencies for nightly CI. Level 4000 includes VCS-specific tests. Run level-5000 tests individually after downloading their process design kits and building any layouts they need. Use the affected flow's own config and prerequisites when validating an optional example.

## Update tool dependencies

Keep the release pins in [pyproject.toml](pyproject.toml) and [uv.lock](uv.lock) together. When changing the `rtl_buddy` pin, check companion tool pins, refresh the lockfile and any installed agent skills, and validate the examples that use the changed behavior. Keep generated output and installed skills out of Git.

Use a separate worktree from `dev/local-rtl-buddy` to test an unreleased tool. Bring the current `main` into the worktree's branch, set the editable source to the checkout you are testing, and refresh that worktree's lockfile. Keep editable overrides out of `main`.

## Adapt a copy of the template

Update the README and agent guidance to describe the new project. When removing a demo or optional flow, remove its entries from the regression manifests, configuration, CI, and docs. Remove unused vendor submodules and dependencies, then run the sanity checks for the project you kept.
