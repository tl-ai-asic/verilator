// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class C;
  rand bit value;
  constraint must_be_one { value == 1; }
  function bit enabled();
    return !(!must_be_one.constraint_mode());
  endfunction
endclass
module t;
  initial begin
    C c;
    c = new;
    if (!c.enabled()) $stop;
    c.must_be_one.constraint_mode(0);
    if (c.enabled()) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
