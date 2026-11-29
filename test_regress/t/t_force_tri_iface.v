// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

interface channels;
  typedef struct packed { logic valid; logic [6:0] data; } word_t;
  wire word_t signal_value;
endinterface

module driver(channels bus, input bit enabled, input logic [6:0] data);
  assign bus.signal_value = enabled ? {1'b0, data} : 8'bz;
endmodule

module t;
  channels bus();
  logic enabled = 1;
  logic [6:0] drive_data = 7'h35;
  logic [7:0] forced_value;

  driver source(bus, enabled, drive_data);

  initial begin
    #1;
    if (bus.signal_value !== {1'b0, 7'h35}) $stop;
    forced_value = {1'b1, 7'h16};
    force bus.signal_value = forced_value;
    #1;
    if (bus.signal_value !== forced_value) $stop;
    forced_value = {1'b1, 7'h55};
    drive_data = 7'h67;
    #1;
    if (bus.signal_value !== forced_value) $stop;
    release bus.signal_value;
    #1;
    if (bus.signal_value !== {1'b0, 7'h67}) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
