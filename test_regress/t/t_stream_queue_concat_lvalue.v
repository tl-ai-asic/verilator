// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit q[$];
  bit [2:0] high_part;
  bit [4:0] low_part;
  initial begin
    q = '{1, 0, 0, 0, 1, 1, 1, 0, 1};
    {high_part, low_part} = {<<{q[1:8]}};
    if ({high_part, low_part} != 8'hb8) $stop;
    {high_part, low_part} = {>>{q[1:8]}};
    if ({high_part, low_part} != 8'h1d) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
