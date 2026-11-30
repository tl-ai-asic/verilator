// DESCRIPTION: Verilator: Wide indices of queues and dynamic arrays
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t;
  bit [6:0] arr[];
  bit [6:0] que[$];
  bit [94:0] addr;
  bit [63:0] long_addr;
  initial begin
    arr = new[2];
    que = '{0, 0};
    addr = 1;
    arr[addr] = 35;
    que[addr] = 54;
    `checkd(arr[addr], 35);
    `checkd(que[addr], 54);
    addr[70] = 1;
    arr[addr] = 62;
    que[addr] = 62;
    `checkd(arr[addr], 0);
    `checkd(que[addr], 0);
    `checkd(arr[1], 35);
    `checkd(que[1], 54);
    long_addr = 1;
    `checkd(que[long_addr], 54);
    long_addr[32] = 1;
    que[long_addr] = 13;
    `checkd(que[long_addr], 0);
    `checkd(que[1], 54);
    que[$ - addr] = 5;
    que[$ - long_addr] = 6;
    `checkd(que.size(), 2);
    addr = '1;
    que[$ - addr] = 11;
    `checkd(que.size(), 3);
    `checkd(que[2], 11);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
