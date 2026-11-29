// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2020 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;

  integer a[];
  typedef bit [4:0] queue_t[$];
  queue_t q;

  initial begin
    if ($bits(a) != 0) $stop;
    a = new[10];
    if ($bits(a) != 10 * 32) $stop;
    if ($bits(q) != 0) $stop;
    q.push_back(5'd3);
    if ($bits(q) != 5) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end

endmodule
