// DESCRIPTION: Verilator: Resolve strengths on a net part select
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  wire [3:0] bus;
  bit enable;
  assign (weak0, weak1) bus[2:1] = 2'b11;
  assign bus[3] = 1'b1;
  assign bus[0] = 1'b0;
  assign bus[2:1] = enable ? 2'b01 : 2'bzz;
  initial begin
    #1;
    if (bus !== 4'b1110) $stop;
    enable = 1;
    #1;
    if (bus !== 4'b1010) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
