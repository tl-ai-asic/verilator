// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  bit [15:0] forward[2:3];
  bit [15:0] backward[3:2];
  byte unsigned bytes[$];
  initial begin
    forward = '{16'h1234, 16'h5678};
    backward = '{16'h1234, 16'h5678};
    bytes = {<<16{forward}};
    if (bytes != '{8'h56, 8'h78, 8'h12, 8'h34}) $stop;
    bytes = {<<8{backward}};
    if (bytes != '{8'h78, 8'h56, 8'h34, 8'h12}) $stop;
    {>>{bytes}} = backward;
    if (bytes != '{8'h12, 8'h34, 8'h56, 8'h78}) $stop;
    {>>{bytes}} = forward;
    if (bytes != '{8'h12, 8'h34, 8'h56, 8'h78}) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
