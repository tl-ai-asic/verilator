// DESCRIPTION: Verilator: Static formal arguments in procedural continuous assignments
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

interface number_port;
  bit [6:0] base;
  wire [6:0] num = base;
  function static void update(bit enabled, bit [6:0] next_val);
    if (enabled) force num = next_val;
  endfunction
endinterface
module t;
  number_port channel();
  initial begin
    virtual number_port port;
    port = channel;
    port.update(1, 7'd12);
    #1;
    `checkd(channel.num, 12);
    port.update(0, 7'd25);
    #1;
    `checkd(channel.num, 25);
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
