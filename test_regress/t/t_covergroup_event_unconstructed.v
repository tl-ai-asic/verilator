// DESCRIPTION: Verilator: Event sampling before covergroup construction
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit tick;
  bit value;
  covergroup cg @(posedge tick);
    cp: coverpoint value {bins seen = {1};}
  endgroup
  cg delayed;
  cg unused_group;

  initial begin
    #1 tick = 1;
    #1 tick = 0;
    delayed = new;
    if (int'(delayed.get_inst_coverage()) != 0) $stop;
    value = 1;
    #1 tick = 1;
    #1;
    if (int'(delayed.get_inst_coverage()) != 100) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
