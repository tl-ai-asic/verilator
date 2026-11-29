// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2022 Antmicro Ltd
// SPDX-License-Identifier: CC0-1.0

module t;
  wire (weak0, highz1) a = 1;
  wire (strong1, highz0) b = 0;
  wire (highz0, pull1) c = 0;
  wire (highz1, supply0) d = 1;

  // A complementary pull determines the value when each driver releases its net.
  pullup (pull1) pa (a), pd (d);
  pulldown (pull0) pb (b), pc (c);
  initial begin
    #1;
    if ({a, b, c, d} !== 4'b1001) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
