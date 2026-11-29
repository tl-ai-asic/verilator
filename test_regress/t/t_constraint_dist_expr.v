// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

class Item;
  rand bit [6:0] value;

  constraint exact_c {
    value == 7'd41 dist {1 := 1, 0 := 0};
  }
endclass

module t;
  initial begin
    Item item;
    item = new;
    repeat (4) begin
      if (item.randomize() != 1 || item.value != 7'd41) $stop;
    end
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
