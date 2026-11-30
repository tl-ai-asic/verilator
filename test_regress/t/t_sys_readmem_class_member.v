// DESCRIPTION: Verilator: File I/O on array members through class handles
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

class Buffer;
  logic [7:0] bytes_by_addr[int];
  logic [7:0] bytes_fixed[4:12];
endclass

module t;
  Buffer buffer = new;
  initial begin
    $readmemh("t/t_sys_readmem_h.mem", buffer.bytes_by_addr);
    $readmemh("t/t_sys_readmem_h.mem", buffer.bytes_fixed);
    `checkd(buffer.bytes_by_addr.num(), 4);
    `checkd(buffer.bytes_by_addr[4], 'h10);
    `checkd(buffer.bytes_fixed[12], 'h13);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
