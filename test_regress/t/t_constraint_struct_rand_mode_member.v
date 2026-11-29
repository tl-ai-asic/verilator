// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  typedef struct { rand bit [7:0] value; } field_t;
  typedef struct { rand field_t inner; } record_t;
  class Item;
    rand record_t data;
    rand bit [7:0] result;
    constraint c { data.inner.value == result; }
  endclass
  initial begin
    automatic Item item = new;
    item.data.inner.value = 8'h43;
    item.data.rand_mode(0);
    if (item.randomize() != 1 || item.result != 8'h43 || item.data.inner.value != 8'h43) $stop;
    item.data.rand_mode(1);
    if ((item.randomize() with { result == 8'hba; }) != 1 || item.data.inner.value != 8'hba) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
