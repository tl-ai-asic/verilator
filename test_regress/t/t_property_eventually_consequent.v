// DESCRIPTION: Verilator: Eventual obligations with a sequence antecedent
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit clk, start, enable, done;
  int completed;
  always #1 clk = !clk;
  assert property (@(posedge clk) start and enable |=> s_eventually done)
    completed++;
  else $stop;
  initial begin
    start = 1;
    enable = 1;
    repeat (2) @(negedge clk);
    start = 0;
    repeat (2) @(negedge clk);
    if (completed != 0) $stop;
    done = 1;
    @(negedge clk);
    if (completed != 2) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
