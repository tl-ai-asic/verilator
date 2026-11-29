// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface bus_if;
  bit signal_value;
  function void drive();
    bit sample_value;
    if (std::randomize(sample_value) != 1) $stop;
    signal_value = 1;
  endfunction
endinterface

module t;
  bus_if bus();
  virtual bus_if vif;
  wire observed = bus.signal_value;
  initial begin
    vif = bus;
    #1;
    vif.drive();
    #1;
    if (!observed) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
