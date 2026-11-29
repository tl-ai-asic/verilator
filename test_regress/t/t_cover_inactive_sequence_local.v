// DESCRIPTION: Verilator: Passive coverage with sequence-local variables
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0
module t;
  bit clk, data;
  sequence capture;
    bit seen;
    (1, seen = data) ##1 seen == data;
  endsequence
  cover property (@(posedge clk) capture);
  initial begin
    #1 clk = 1;
    #1 clk = 0;
    #1 clk = 1;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
