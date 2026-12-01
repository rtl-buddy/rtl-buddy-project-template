// Testbench for demo_elab_guard. Plain procedural SV (no classes, SVA or
// LVM) so it runs on Verilator and Icarus alike.
//
// The default build uses DEPTH = 8 and checks that idx counts 0..7 and wraps.
// With +define+BAD_DEPTH it instantiates DEPTH = 6, which the design's
// elaboration guard rejects: that build must fail to compile, and the
// `bad_depth_neg` test in tests.yaml expects exactly that failure.
module tb_demo_elab_guard;

`ifdef BAD_DEPTH
  localparam int DEPTH = 6;
`else
  localparam int DEPTH = 8;
`endif

  logic                     clk;
  logic                     rst_n;
  logic                     advance;
  logic [$clog2(DEPTH)-1:0] idx;
  int                       errors;

  demo_elab_guard #(.DEPTH(DEPTH)) dut (
    .clk    (clk),
    .rst_n  (rst_n),
    .advance(advance),
    .idx    (idx)
  );

  // 10 ns clock
  initial clk = 1'b0;
  always #5 clk = ~clk;

  initial begin
    rst_n   = 1'b0;
    advance = 1'b0;
    errors  = 0;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;

    // Two full laps plus a few, so the wrap is checked twice.
    advance = 1'b1;
    for (int i = 1; i <= 2 * DEPTH + 3; i++) begin
      @(posedge clk);
      #1;
      if (idx !== ($clog2(DEPTH))'(i % DEPTH)) begin
        $display("ERR: after %0d advances idx = %0d, expected %0d", i, idx, i % DEPTH);
        errors = errors + 1;
      end
    end

    // Hold: idx must not move while advance is low.
    advance = 1'b0;
    repeat (3) @(posedge clk);
    #1;
    if (idx !== ($clog2(DEPTH))'((2 * DEPTH + 3) % DEPTH)) begin
      $display("ERR: idx moved to %0d while advance was low", idx);
      errors = errors + 1;
    end

    if (errors == 0)
      $display("PASS demo_elab_guard DEPTH=%0d", DEPTH);
    else
      $display("FAIL demo_elab_guard (%0d errors)", errors);
    $finish;
  end

  // Coarse timeout so a stuck sim still reports FAIL.
  initial begin
    #10000;
    $display("FAIL demo_elab_guard");
    $display("ERR: timeout reached");
    $finish;
  end

endmodule
