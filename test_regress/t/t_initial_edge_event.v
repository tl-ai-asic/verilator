// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit [3:0] pins;
  event signal_event;
  int changes, events;
  logic low = 0;
  logic high = 1;
  bit enabled;
  int wrong_pos, wrong_neg, gated;
  always @(posedge low) wrong_pos++;
  always @(negedge high) wrong_neg++;
  always @(posedge high iff enabled) gated++;
  initial forever begin
    @(pins);
    changes++;
  end
  initial forever begin
    @(signal_event);
    events++;
  end
  initial begin
    #1;
    if (changes != 0 || events != 0) $stop;
    if (wrong_pos != 0 || wrong_neg != 0 || gated != 0) $stop;
    low = 1;
    high = 0;
    pins = 4'b1100;
    -> signal_event;
    #1;
    if (changes != 1 || events != 1) $stop;
    if (wrong_pos != 1 || wrong_neg != 1 || gated != 0) $stop;
    enabled = 1;
    high = 1;
    #1;
    if (gated != 1) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
