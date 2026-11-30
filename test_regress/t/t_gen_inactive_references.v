// DESCRIPTION: Verilator: References in an inactive generate branch
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 the Verilator contributors
// SPDX-License-Identifier: CC0-1.0

module leaf;
endmodule

module t;
  genvar index;
  if (0) begin : disabled
    for (index = 0; index < 1; ++index) begin : lanes
      leaf element();
      initial $display("%d", absent.instance_value);
    end
  end
  initial begin
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
