// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  import "DPI-C" context function void deposit(input string path, input int value);

  logic clk = 0;
  logic [7:0] q /*verilator public_flat_rw*/ /*verilator forceable*/;
  wire [7:0] w /*verilator public_flat_rw*/ /*verilator forceable*/ = q;
  always @(posedge clk) q <= 8'h3c;

  initial begin
    #1 clk = 1;
    #1;
    if (w != 8'h3c) $stop;
    #0;
    #0;
    deposit("t.w", 32'ha5);
    if (w != 8'ha5) $stop;
    deposit("t.q", 32'h5a);
    #0;
    if (w != 8'h5a) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
