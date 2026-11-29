// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

class Base;
  int value;
  function new(int value);
    this.value = value;
  endfunction
endclass

class Derived extends Base;
  typedef enum int {First = 3, Last = 7} choice_t;
  function new();
    choice_t first = first.first();
    choice_t last = last.last();
    super.new(first * last);
  endfunction
endclass

module t;
  initial begin
    automatic Derived obj = new;
    if (obj.value != 21) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
