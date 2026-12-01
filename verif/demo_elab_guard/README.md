# `verif/demo_elab_guard/` — Elaboration Guard + Compile-Stage Negative Control

A template demo of one pattern: a parameter check that fails the
**build**, and the negative-control test that proves it still does.

## When to use it

Use an elaboration guard when a parameter value would build a design that
is silently wrong rather than one that fails to compile. Here
[`design/demo_elab_guard/demo_elab_guard.sv`](../../design/demo_elab_guard/demo_elab_guard.sv)
is a ring-buffer index that wraps by overflowing its `$clog2(DEPTH)`
bits, which is only correct when `DEPTH` is a power of two. A
`$fatal` inside a generate-if rejects any other `DEPTH` while the design
elaborates:

```systemverilog
if (DEPTH < 2 || (DEPTH & (DEPTH - 1)) != 0) begin : g_depth_guard
  $fatal(1, "demo_elab_guard: DEPTH must be a power of two, at least 2");
end
```

A guard nobody exercises can be deleted or weakened without anyone
noticing, so pair it with a negative control: a test that builds the
bad value and is expected to fail to compile with the guard's message.
That is what `xfail_stage: compile` is for. Without it, a compile failure
under `xfail` is never excused (`xfail not applied (compile failure; set
xfail_stage: compile to expect one)`), because a compile that breaks
usually means the test never ran.

## Tests

| Test | Build | Expected result |
| --- | --- | --- |
| `basic` | `DEPTH = 8` | `PASS`: the index counts 0..7, wraps twice, and holds while `advance` is low |
| `bad_depth_neg` | `DEPTH = 6` (`plusdefines: BAD_DEPTH`) | `XFAIL`: the compile fails and its first error line matches `xfail_match` |

The negative control in [`tests.yaml`](tests.yaml):

```yaml
- name: "bad_depth_neg"
  plusdefines:
    BAD_DEPTH: null
  xfail_strict: true
  xfail_stage: compile
  xfail_match: "DEPTH must be a power of two"
```

- `xfail_stage: compile` says the expected failure is the compile, not
  a simulation verdict.
- `xfail_match` is required with it. rb searches the regex in the
  compiler's first error line only, so a compile that breaks for another
  reason (a typo, a missing file) is still a `FAIL`.
- `xfail_strict: true` makes a build that unexpectedly succeeds (the
  guard was removed, or no longer rejects 6) an `XPASS` that fails the
  run.

`XFAIL` counts as a pass, so both tests sit in the reglvl-0 sanity tier
of [`regression.yaml`](../../regression.yaml) and the per-push CI keeps
the guard honest.

## Run it

```bash
# from the repo root: both tests, Verilator (the platform default)
(cd verif/demo_elab_guard && uv run rb test)

# the same two tests on Icarus Verilog
(cd verif/demo_elab_guard && uv run rb -B icarus test)

# as part of the sanity regression
uv run rb regression -c regression.yaml
```

The `bad_depth_neg` row reads `XFAIL` with the guard's message as its
description, for example:

```text
bad_depth_neg  XFAIL  xfail (expected fail): Compile failed: %Warning-USERFATAL: .../demo_elab_guard.sv:24:5: demo_elab_guard: DEPTH must be a power of two, at least 2
```

## Simulator notes

- **Verilator** and **Icarus** both report the guard as the first error
  line (`%Warning-USERFATAL: ...` and `FATAL: ...`), so the test is
  `XFAIL` on both.
- Keep the `$fatal` message a single string with no format arguments.
  Icarus 13 does not elaborate a `$fatal` with format arguments
  (`sorry: Elaboration tasks currently only support a single string
  argument`), so the first error line would no longer carry the message.
- **xezim** has no first-error-line extraction, so a compile-stage
  `xfail` always reads `FAIL` there; do not run this suite with
  `-B xezim`.

## Requirements

- rtl_buddy 8.11.0 or later, the first release with `xfail_stage`.
  An older rtl_buddy ignores the key and reports `bad_depth_neg` as
  `FAIL` (`xfail not applied (compile failure)`).
- Verilator, or Icarus Verilog for `-B icarus`.
