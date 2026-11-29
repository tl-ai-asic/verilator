// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 PlanV GmbH
// SPDX-License-Identifier: CC0-1.0

module t;
  class Item;
    rand bit [4:0] values;
    constraint weighted {
      foreach (values[i]) values[i] dist {1'b1 :/ 95, 1'b0 :/ 5};
    }
    constraint limited {values[4:3] == 0;}
  endclass

  initial begin
    Item item;
    item = new;
    item.values.rand_mode(1);
    repeat (20) begin
      if (item.randomize() != 1) $stop;
      if (item.values[4:3] != 0) $stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
