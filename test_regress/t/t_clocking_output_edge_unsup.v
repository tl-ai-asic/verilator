// DESCRIPTION: Verilator: Edge-based clocking output drives
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t(input bit clk, input bit alt);
  bit seen, driven;
  clocking monitor_cb @(posedge clk);
    input negedge seen;
  endclocking
  clocking source_cb @(posedge clk or posedge alt);
    output negedge driven;
  endclocking
  initial begin
    @(monitor_cb);
    source_cb.driven <= monitor_cb.seen;
  end
endmodule
