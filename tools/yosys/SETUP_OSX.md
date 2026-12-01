# Building Yosys (rtl-buddy fork) on macOS

`rtl_buddy synth` uses the `rtl-buddy-0.71` branch of the
[rtl-buddy fork of Yosys](https://github.com/rtl-buddy/yosys): Yosys 0.71
plus SystemVerilog frontend fixes that stock Yosys lacks. There are no
published binaries for the fork. [rtl-buddy-tools](https://github.com/rtl-buddy/rtl-buddy-tools)
builds it (`make yosys`) together with a matching yosys-slang plugin and
the formal solvers at one pinned set; the steps below build it on its own.

## Prerequisites

Xcode command-line tools:

```bash
xcode-select --install
```

Yosys 0.67 and later build with CMake only. They need a C++20 compiler,
CMake 3.28 or newer, bison 3.6 or newer and flex 2.6 or newer:

```bash
brew install bison flex cmake pkgconf readline tcl-tk@8 libffi graphviz
```

Yosys finds its optional Tcl, readline and libffi support only through
`pkg-config`. Without it the build succeeds and silently leaves all three
out (rtl-buddy-tools fails its build when the installed Yosys has no
Tcl). Point `pkg-config` at `tcl-tk@8`, as
rtl-buddy-tools does, so an unversioned Homebrew `tcl-tk` (9.x) is not
picked up.

## Clone

```bash
git clone --recursive -b rtl-buddy-0.71 https://github.com/rtl-buddy/yosys.git
cd yosys
```

If you already cloned without `--recursive`:

```bash
git submodule update --init --recursive
```

## Configure, build and install

Install to `~/.local` and put it on `PATH`:

```bash
PKG_CONFIG_PATH="$(brew --prefix)/opt/tcl-tk@8/lib/pkgconfig" \
  cmake -S . -B build -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$HOME/.local"
cmake --build build -j$(sysctl -n hw.logicalcpu)
cmake --install build
export PATH="$HOME/.local/bin:$PATH"
```

Add the `export` line to your shell profile to keep `yosys` on `PATH`.

## Verify

```bash
yosys -V
# Expected: Yosys 0.71+...
printf 'puts "tcl [info patchlevel]"\n' > /tmp/tcl-check.tcl && yosys -q -c /tmp/tcl-check.tcl
# Expected: tcl 8.6.x (an error here means the build left Tcl out)
```

`rtl_buddy synth -c synth/demo_tiny_alu/synth.yaml` should now elaborate and
synthesize the sandbox ALU (~287 gates tech-independent).

## Notes

- Build takes ~5–10 min on an M-series Mac with `-j$(sysctl -n hw.logicalcpu)`.
- Yosys 0.71 builds yosys-slang in as `sv-elab`. The rtl-buddy yosys-slang
  plugin ([../yosys-slang/SETUP_OSX.md](../yosys-slang/SETUP_OSX.md))
  overrides it when loaded and must be built against this Yosys.
- Pull the `rtl-buddy-0.71` branch periodically and rebuild to pick up
  fixes used by `rtl_buddy`'s synth flow.
