// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class Choices;
  rand int signed lo;
  rand int unsigned hi;
  constraint ranges {
    lo dist {[$:-120] :/ 3};
    hi dist {[32'hffff_fffa:$] := 2};
  }
endclass

module t;
  initial begin
    automatic Choices obj = new;
    repeat (10) begin
      if (obj.randomize() != 1) $stop;
      if (obj.lo > -120 || obj.hi < 32'hffff_fffa) $stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
