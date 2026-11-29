// DESCRIPTION: Verilator: Strong sequence delay in an implication consequent
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  bit clk, launch, done, cancel;
  int passes;

  assert property (@(posedge clk) disable iff (cancel)
                   launch |-> strong(##[2:$] done))
    passes++;
  else $display("pending attempt");

  task automatic tick(bit start_bit, bit done_bit);
    {launch, done} = {start_bit, done_bit};
    #1 clk = 1;
    #1 clk = 0;
  endtask

  initial begin
    $assertvacuousoff;
    tick(1, 1);
    tick(1, 1);
    if (passes != 0) $stop;
    tick(0, 0);
    tick(0, 1);
    if (passes != 2) $stop;
    tick(0, 1);
    if (passes != 2) $stop;
    tick(1, 0);
    cancel = 1;
    #1 cancel = 0;
    tick(0, 1);
    tick(0, 1);
    if (passes != 2) $stop;
    // One attempt matures without an endpoint and one finishes before it matures.
    tick(1, 0);
    tick(0, 0);
    tick(1, 0);
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
