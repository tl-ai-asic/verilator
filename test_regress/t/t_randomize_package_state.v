// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

package settings;
  int values[$];
  class Item;
    rand int value;
  endclass
  class Caller;
    task check(int index);
      Item item = new;
      if (item.randomize() with { value == values[index]; } != 1) $stop;
      if (item.value != values[index]) $stop;
    endtask
  endclass
endpackage

module t;
  import settings::*;
  initial begin
    automatic Caller caller = new;
    values = '{13, 79};
    caller.check(1);
    values[0] = 23;
    caller.check(0);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
