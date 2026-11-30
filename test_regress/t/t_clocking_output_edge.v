// DESCRIPTION: Verilator: Edge-based clocking output drives
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t;
  bit clk, falling, falling_too, rising, either_edge;
  bit rising_from_fall;
  clocking cb @(posedge clk);
    default output negedge;
    output falling, falling_too;
    output posedge rising;
    output edge either_edge;
  endclocking
  clocking reverse_cb @(negedge clk);
    output posedge rising_from_fall;
  endclocking

  always begin
    #4 clk = 1;
    #7 clk = 0;
  end
  initial begin
    #1;
    cb.falling <= 1;
    cb.falling_too <= 1;
    cb.rising <= 1;
    cb.either_edge <= 1;
    @(cb);
    #1;
    `checkd({falling, falling_too, rising, either_edge}, 4'b0011);
    cb.falling <= 0;
    reverse_cb.rising_from_fall <= 1;
    @(negedge clk);
    #1;
    `checkd({falling, falling_too, rising_from_fall}, 3'b110);
    @(posedge clk);
    #1;
    `checkd({falling, rising_from_fall}, 2'b11);
    @(negedge clk);
    #1;
    `checkd(falling, 0);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
