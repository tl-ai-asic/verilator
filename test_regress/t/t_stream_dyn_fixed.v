// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  byte data[];
  byte bounded[$:4];
  bit [15:0] ascending[2:3];
  bit [15:0] descending[3:2];

  initial begin
    data = '{'h12, 'h34, 'h56};
    descending = {>>byte{data}};
    ascending = {<<byte{data}};
    if (descending[3] != 'h1234 || descending[2] != 'h5600) $stop;
    if (ascending[2] != 'h5634 || ascending[3] != 'h1200) $stop;
    bounded.push_back(8'h77);
    bounded.push_back(8'h88);
    descending = {>>{bounded}};
    if (descending[3] != 'h7788 || descending[2] != '0) $stop;
    data.delete();
    descending = {>>{data}};
    if (descending[3] != '0 || descending[2] != '0) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
