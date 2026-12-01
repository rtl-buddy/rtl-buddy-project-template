// demo_elab_guard — a ring-buffer index that wraps by overflowing its own
// width, guarded at elaboration so it cannot be built with a DEPTH it would
// miscount.
//
// `idx` is $clog2(DEPTH) bits wide and wraps from DEPTH-1 back to 0 because
// the increment overflows. That is only right when DEPTH is a power of two:
// built with DEPTH = 6 it would count 0..7 and index past the end of a
// 6-entry buffer. The generate-if below turns that into an elaboration error,
// so a bad instance never reaches simulation or synthesis.
//
// The $fatal message is a single string with no format arguments: Icarus 13
// drops the message of a $fatal with format arguments, and rb's
// `xfail_match` (verif/demo_elab_guard/tests.yaml) needs the message text.
module demo_elab_guard #(
  parameter int DEPTH = 8
) (
  input  logic                     clk,
  input  logic                     rst_n,
  input  logic                     advance,
  output logic [$clog2(DEPTH)-1:0] idx
);

  if (DEPTH < 2 || (DEPTH & (DEPTH - 1)) != 0) begin : g_depth_guard
    $fatal(1, "demo_elab_guard: DEPTH must be a power of two, at least 2");
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)       idx <= '0;
    else if (advance) idx <= idx + 1'b1;
  end

endmodule
