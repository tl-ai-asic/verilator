// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

typedef enum int {First = 17, Second = 93} value_t;

class Base;
  rand value_t value;
  constraint allowed { value != First; }
endclass

class Derived extends Base;
  rand bit flag;
  constraint enabled { flag == 1; }
endclass

module t;
  initial begin
    automatic Derived obj = new;
    if (obj.randomize() != 1) $stop;
    if (obj.value != Second || !obj.flag) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
