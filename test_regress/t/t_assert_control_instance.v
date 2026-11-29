// DESCRIPTION: Verilator: Hierarchical assertion control of individual instances
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface gate;
  int checks;
  task run_check;
    assert (1) checks++;
  endtask
endinterface

module unit;
  gate leaf();
  int first, second;
  bit pulse;
  First: assert property (@(posedge pulse) 1) first++;
  Second: assert property (@(posedge pulse) 1) second++;
endmodule

module t;
  unit u();
  gate g[2]();
  initial begin
    $assertoff(0, g[0]);
    g[0].run_check();
    g[1].run_check();
    if (g[0].checks != 0 || g[1].checks != 1) $stop;
    $asserton(0, g[0]);
    g[0].run_check();
    if (g[0].checks != 1) $stop;
    $assertoff(1, u);
    u.leaf.run_check();
    u.pulse = 1;
    #1;
    if (u.first != 0 || u.second != 0 || u.leaf.checks != 1) $stop;
    u.pulse = 0;
    #1;
    $asserton;
    $assertoff(0, u.First, g[0]);
    u.pulse = 1;
    g[0].run_check();
    #1;
    if (u.first != 0 || u.second != 1 || g[0].checks != 1) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
