// DESCRIPTION: Verilator: Connect a net input to a nested inout port
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface probe_if (
    inout wire pin
);
  wire sample = pin;
endinterface

module relay (
    input wire pin,
    output wire sample
);
  probe_if probe (.pin(pin));
  assign sample = probe.sample;
endmodule

module t;
  bit drive;
  wire sample;
  relay relay_i (.pin(drive), .sample(sample));
  initial begin
    #1;
    if (sample != 0) $stop;
    drive = 1;
    #1;
    if (sample != 1) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
