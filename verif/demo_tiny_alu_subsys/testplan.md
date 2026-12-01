# demo_tiny_alu_subsys Testplan

System-level verification of the multi-clock ALU accelerator.

## Tests

| Test          | Stimulus                                                            | Coverage targets                                                                              |
|---------------|---------------------------------------------------------------------|-----------------------------------------------------------------------------------------------|
| `csr_smoke`   | 4 CSR-direct ops (op/a/b writes + GO pulse), poll BUSY, read result | `ACCEL-CSR-WRITE`, `ACCEL-CSR-READ`, `ACCEL-CSR-DIRECT-OP`, `ACCEL-RESULT-MATCH`, `ACCEL-DONE-INC` |
| `fifo_stream` | SRC=1, push 12 ops (depth 8 → drives FULL), wait drain, read result | `ACCEL-FIFO-PUSH`, `ACCEL-FIFO-FULL`, `ACCEL-FIFO-DRAIN`, `ACCEL-RESULT-MATCH`, `ACCEL-DONE-INC` |

## Pass criteria

For both tests:
1. `result.Y` and `flags.{ZF,CF,NF,VF}` for the most recent op match the
   inline SV reference (mirrors `tiny_alu_model.AluModel`).
2. `status.DONE_CNT` equals the number of submitted operations.
3. LVM `nerr == 0`.

For `fifo_stream`: `status.FIFO_FULL=1` is observed during the push
burst, and `status.FIFO_EMPTY=1` is observed after drain.

## Clock domains exercised

- `apb_clk = 10 ns` (APB bus + CSR block)
- `cclk    = 6 ns` (demo_tiny_alu_subsys_compute + alu)

These are the periods
[`synth/demo_tiny_alu_subsys/constraints.sdc`](../../synth/demo_tiny_alu_subsys/constraints.sdc)
declares, so a SAIF captured from this suite drives
[`power/demo_tiny_alu_subsys/power.yaml`](../../power/demo_tiny_alu_subsys/power.yaml)
at the clock rates the power analysis costs the clock networks at. A
testbench clock faster than the SDC's fails a SAIF power run.

The two periods are asymmetric and not integer-related (5:3), so the
CDC paths (`ip_cdc_handshake` for command and result, `ip_cdc_sync` for
SRC/empty/full, `ip_async_fifo` for streaming) see a cclk edge at five
different offsets from the preceding apb_clk edge (0, 2, 4, 6 and 8 ns),
repeating every 30 ns.
