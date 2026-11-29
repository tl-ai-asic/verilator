// DESCRIPTION: Verilator: Distinct nested class type parameters have distinct static properties
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

package p;
  class Item;
  endclass
  class RegItem extends Item;
  endclass
  class Seq #(type REQ = Item, type RSP = REQ);
  endclass
  class RegSeq #(type BASE = Seq#(RegItem)) extends BASE;
    static int count;
    function void put(int n);
      count = n;
    endfunction
    function int get();
      return count;
    endfunction
  endclass
  class Frontdoor extends RegSeq#(Seq#(Item));
  endclass
  class MemWalk extends RegSeq#(Seq#(RegItem));
  endclass
endpackage

module t;
  import p::*;
  initial begin
    automatic Frontdoor frontdoor = new;
    automatic MemWalk walk = new;
    frontdoor.put(1);
    walk.put(2);
    `checkd(frontdoor.get(), 1);
    `checkd(walk.get(), 2);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
