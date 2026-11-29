// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class Collector;
  const int limit;
  covergroup cg with function sample(int n);
    coverpoint n {
      bins middle = {[1:limit-1]};
      bins last = {limit};
    }
  endgroup
  function new(int high);
    limit = high;
    cg = new;
  endfunction
endclass

module t;
  initial begin
    automatic Collector a = new(3);
    automatic Collector b = new(8);
    a.cg.sample(3);
    b.cg.sample(8);
    if (a.cg.get_inst_coverage() != 50.0 || b.cg.get_inst_coverage() != 50.0) $stop;
    b.cg.sample(3);
    if (b.cg.get_inst_coverage() != 100.0) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
