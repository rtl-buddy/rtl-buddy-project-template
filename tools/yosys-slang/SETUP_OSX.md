# Building yosys-slang on macOS

`rb synth` and `rb fpv` can use the [yosys-slang](https://github.com/povik/yosys-slang)
plugin as the SystemVerilog elaboration frontend in place of Yosys's
built-in `read_verilog -sv -defer`. Required for:

- **SV-2017 designs that the built-in frontend rejects** — `import pkg::*`,
  packed-struct typedefs, complex generates, parameterised package imports.
  Affects `rb synth` (and `rb cdc` via pyslang — see end of this doc).
- **Concurrent SVA `|->` / `|=>` / sequence operators** — needed for `rb fpv`
  with `frontend: slang` and the auto-derived vacuity covers in
  [rtl_buddy#134](https://github.com/rtl-buddy/rtl_buddy/issues/134).

This is optional. Only build it if you intend to set
`opts.frontend: "slang"` (or `tool_overrides.yosys.frontend: "slang"`)
on a synthesis or FPV verification. Default `frontend: "verilog"` and the
unset cdc default both use the built-in Yosys frontend and don't need
this plugin.

## Which repo / branch to build

Build the **[rtl-buddy/yosys-slang](https://github.com/rtl-buddy/yosys-slang)
branch `rtl-buddy-sv-elab`**, the branch
[rtl-buddy-tools](https://github.com/rtl-buddy/rtl-buddy-tools) pins
(`make yosys-slang`). It is the sv-elab revision Yosys 0.71 builds in,
plus the property flow `rb fpv` needs: sequences (`##N`, `##[m:n]`,
sequence `and`/`or`), `|->`, `|=>` and `disable iff`.

Yosys 0.71 already contains yosys-slang as its built-in `sv-elab`
frontend, which rejects several of those constructs. Loaded as a plugin,
the `rtl-buddy-sv-elab` build replaces it, so the plugin is what
`frontend: slang` runs for both `rb synth` and `rb fpv`.

## Prerequisites

Build [Yosys (rtl-buddy fork, `rtl-buddy-0.71`)](../yosys/SETUP_OSX.md)
first — yosys-slang links against the same Yosys it'll be loaded into. The `Yosys`
binary, `yosys-config` script, and Yosys headers all need to be on
`PATH` / discoverable.

Xcode command-line tools and Homebrew packages from the Yosys build
cover most of what's needed. Slang itself (the C++ parser library)
ships as a yosys-slang submodule, so no separate slang install is
required — but you'll need `cmake` and a recent `clang` (17+) for the
slang sub-build:

```bash
brew install cmake llvm
```

## Clone

The slang library is a submodule, so clone with `--recursive`:

```bash
git clone --recursive -b rtl-buddy-sv-elab https://github.com/rtl-buddy/yosys-slang.git
cd yosys-slang
```

If you already cloned without `--recursive`:

```bash
git submodule update --init --recursive
```

## Build

Build against the `yosys-config` of the Yosys you run:

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
  -DYOSYS_CONFIG="$(command -v yosys-config)"
cmake --build build -j$(sysctl -n hw.logicalcpu)
```

The slang sub-build takes ~3–8 min on an M-series Mac, then the
yosys-slang glue ~30 s. Output lands at `build/slang.so` — the plugin
file rtl_buddy points at via `opts.plugin-path`.

## Install (where to put `slang.so`)

Wherever the file lives, tell rtl_buddy about it the machine-local way: the `RTL_BUDDY_SLANG_PLUGIN` environment
variable, either exported from a toolchain env script or set in the
gitignored `.rtl-buddy/.env` at the project root (`KEY=VALUE`; rb loads
it automatically). That keeps `root_config.yaml` free of
machine-specific paths — this template ships with `plugin-path: ""`
for exactly that reason:

```sh
# .rtl-buddy/.env
RTL_BUDDY_SLANG_PLUGIN=/path/to/yosys-slang/build/slang.so
```

An explicit `plugin-path` in YAML overrides the environment; the
patterns below show where the file can live and the hard-coded
alternative.

### Option A — leave it in the build tree (no install step)

Use the absolute path in `root_config.yaml`:

```yaml
cfg-synth-tools:
  - name: "yosys"
    tool: "yosys"
    opts:
      frontend: "verilog"                                    # default for safety
      plugin-path: "/path/to/yosys-slang/build/slang.so"     # absolute
```

Or relative to the project root (resolved against the directory
containing `root_config.yaml`):

```yaml
      plugin-path: "../yosys-slang/build/slang.so"
```

### Option B — system install via Yosys's plugin dir

```bash
cmake --install build
```

This copies `slang.so` into `$(yosys-config --datdir)/plugins/` — with
the `~/.local` Yosys install above, `~/.local/share/yosys/plugins/slang.so`.
Then in `root_config.yaml`, with the path written out in full:

```yaml
      plugin-path: "/Users/<you>/.local/share/yosys/plugins/slang.so"
```

The plugin path is still required even with a system install — Yosys
doesn't auto-discover plugins from its plugin dir; rtl_buddy emits an
explicit `plugin -i <path>` line in the Yosys script.

## Verify

Quick smoke that yosys can load the plugin and `read_slang` registers:

```bash
yosys -p "plugin -i /path/to/yosys-slang/build/slang.so; help read_slang"
# Expected: prints the read_slang help text (long, --top, --std options, etc.)
```

End-to-end smoke through `rb synth` against this template's tiny ALU:

```yaml
# In synth/demo_tiny_alu/synth.yaml, add to the demo_tiny_alu_synth_generic block:
    tool_overrides:
      yosys:
        frontend: "slang"
        plugin_path: "/path/to/yosys-slang/build/slang.so"
```

```bash
uv run rb synth demo_tiny_alu_synth_generic -c synth/demo_tiny_alu/synth.yaml
# Expected: PASS, ~311 gates (vs ~306 with the default verilog frontend —
# the two frontends elaborate the same RTL slightly differently).
```

End-to-end smoke through `rb fpv` (requires the rtl-buddy fork's
`rtl-buddy-sv-elab` branch — see "Which repo / branch to build" above):

```bash
cd fpv/demo_abv/demo_abv_features
uv run rb fpv demo_abv_features_vacuity
# Expected: PASS, COI: 92% (11/12), Vacuity: 1/2 vacuous.
# The 1/2-vacuous signal comes from the deliberately-vacuous `1'b0 |-> …`
# property in demo_abv_features_props_slang.sv. If you see
# `unsupported SVA feature`, the plugin is not loaded (Yosys's built-in
# sv-elab ran) or is another build — check out the `rtl-buddy-sv-elab`
# branch of the rtl-buddy fork, rebuild, and check `plugin-path`.
```

## Notes

- Build time: 3–8 min for the slang submodule on an M-series Mac, then
  near-instant for the glue. Subsequent rebuilds (after `git pull`) are
  much faster — slang is incrementally compilable.
- ABI compatibility: yosys-slang's `slang.so` is built against the
  Yosys headers from the build environment. If you upgrade Yosys, you
  need to rebuild yosys-slang from a clean `build/` too. Mismatched ABI
  manifests as a load-time symbol error.
- `cmake --install build` writes to the plugin directory of the Yosys
  the plugin was configured against, and needs `sudo` only if that Yosys
  is installed in a root-owned prefix such as `/usr/local`. Skip it if
  you prefer the build-tree path approach (Option A).
- The cdc side (`rb cdc` with `frontend: "slang"` on a `cdc.yaml`
  analysis) does **not** use this plugin. `rb cdc` invokes
  `rtl-buddy-cdc lint --frontend slang`, which uses pyslang directly
  (installed via the `[slang]` extra: `pip install rtl-buddy-cdc[slang]`
  or set the dependency to `rtl-buddy-cdc[slang]` in `pyproject.toml`).
  No yosys-slang involvement on the cdc path.
