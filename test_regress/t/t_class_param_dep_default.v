// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

package packets;
  class Factory #(type T = int);
    static function T create();
      T value = new;
      return value;
    endfunction
  endclass

  class Item #(parameter int Width = 32, parameter int DataWidth = Width);
    typedef Factory #(Item #(Width, DataWidth)) FactoryType;
    int width = Width;
    int data_width = DataWidth;
  endclass
endpackage

module t;
  import packets::*;
  Item #(.Width(7)) item;
  Item #(7, 7) explicit_default;
  Item #(7, 11) nondefault;
  initial begin
    item = Item #(.Width(7))::FactoryType::create();
    explicit_default = item;
    nondefault = new;
    if (item.width != 7 || explicit_default.data_width != 7 || nondefault.data_width != 11) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
