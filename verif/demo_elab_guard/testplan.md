# demo_elab_guard Testplan

Verification of the elaboration-time `DEPTH` guard on the ring-buffer
index, and of the index itself for a legal `DEPTH`.

## Tests

| Test            | Stimulus                                                         | Pass criteria |
|-----------------|------------------------------------------------------------------|---------------|
| `basic`         | `DEPTH = 8`; reset, `2*DEPTH+3` advances, then 3 cycles of hold  | `idx` equals the advance count modulo `DEPTH` after every advance and does not move during the hold; the log prints `PASS` |
| `bad_depth_neg` | `DEPTH = 6` via `+define+BAD_DEPTH`                              | The compile fails and its first error line matches `DEPTH must be a power of two` (`XFAIL`). A successful build (`XPASS` under `xfail_strict`) or a compile failure with another first error line is a `FAIL` |

## What the negative control protects

The guard is the only thing standing between a non-power-of-two `DEPTH`
and an index that counts past the end of its buffer. `bad_depth_neg`
fails the regression if the guard is removed, stops rejecting 6, or its
message changes without `xfail_match` following it.
