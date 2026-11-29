// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit [3:0] data;
  wire [3:0] bus_up, bus_down;
  for (genvar i = 0; i < 4; i++) begin
    pulldown (weak0, strong1) pd (bus_up[i]);
    pullup (supply0, weak1) pu (bus_down[i]);
  end
  assign (highz0, pull1) bus_up = data;
  assign (pull0, highz1) bus_down = data;
  initial begin
    data = 4'b1001;
    #1;
    if (bus_up !== data || bus_down !== data) $stop;
    data = ~data;
    #1;
    if (bus_up !== data || bus_down !== data) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
