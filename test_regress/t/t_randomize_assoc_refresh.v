// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class Lookup;
  rand int values[string];
  constraint valid { foreach (values[k]) values[k] == 7; }
endclass

module t;
  initial begin
    automatic Lookup obj = new;
    obj.values["first"] = 0;
    if (obj.randomize() != 1 || obj.values["first"] != 7) $stop;
    obj.values.delete("first");
    obj.values["other"] = 0;
    if (obj.randomize() != 1 || obj.values["other"] != 7) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
