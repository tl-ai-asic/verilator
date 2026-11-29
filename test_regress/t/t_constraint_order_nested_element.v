// DESCRIPTION: Verilator: Solve ordering on multidimensional object arrays
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class Cell;
  rand bit value;
endclass

class Grid;
  rand bit mode;
  rand Cell row[2][2];
  constraint order_c {
    solve mode before row[1][0].value;
    row[1][0].value == mode;
  }
  function new();
    foreach (row[i,j]) row[i][j] = new;
  endfunction
endclass

module t;
  initial begin
    Grid g;
    bit [1:0] seen;
    g = new;
    repeat (32) begin
      if (g.randomize() != 1) $stop;
      if (g.row[1][0].value != g.mode) $stop;
      seen[g.mode] = 1;
    end
    if (seen != 3) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
