// DESCRIPTION: Verilator: Signal changes through virtual interface methods
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

interface numeric_channel;
  logic [6:0] source_value;
  wire [6:0] observed = source_value;
  function void hold_low_bits();
    force observed[2:0] = 3'd5;
  endfunction
  function void restore_low_bits();
    release observed[2:0];
  endfunction
endinterface
module t;
  numeric_channel left(), right();
  wire [6:0] sample_left = left.observed, sample_right = right.observed;
  initial begin
    virtual numeric_channel port;
    port = left;
    left.source_value = 7'd8;
    right.source_value = 7'd24;
    #1;
    `checkd(sample_left, 8);
    `checkd(sample_right, 24);
    port.hold_low_bits();
    #1;
    `checkd(sample_left, 13);
    `checkd(sample_right, 24);
    left.source_value = 7'd18;
    #1;
    `checkd(sample_left, 21);
    port.restore_low_bits();
    #1;
    `checkd(sample_left, 18);
    `checkd(sample_right, 24);
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
