// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2025 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  wire u1;
  wire u2;
  wire u3;
  wire u4;
  wire u5;
  wire u6;

  pullup (supply1) pu1 (u1);
  pullup (strong1) pu2 (u2);
  pullup (pull1) pu3 (u3);
  pullup (weak1) pu4 (u4);
  pullup (supply1, supply0) pu5 (u5);
  pullup (strong0, strong1) pu6 (u6);

  wire d1;
  wire d2;
  wire d3;
  wire d4;
  wire d5;
  wire d6;

  pulldown (supply0) pd1 (d1);
  pulldown (strong0) pd2 (d2);
  pulldown (pull0) pd3 (d3);
  pulldown (weak0) pd4 (d4);
  pulldown (supply0, supply1) pd5 (d5);
  pulldown (strong1, strong0) pd6 (d6);

  initial begin
    #1;
    if ({u1, u2, u3, u4, u5, u6} !== 6'h3f) $stop;
    if ({d1, d2, d3, d4, d5, d6} !== 6'h00) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
