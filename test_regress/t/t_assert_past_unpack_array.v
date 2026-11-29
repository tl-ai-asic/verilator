// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  bit clk;
  bit valid;
  bit [7:0] data[2];
  bit [7:0] expected[2];
  bit [7:0] expected_slice[0:0];

  assert property (@(posedge clk) valid |-> ($past(data) == expected)) else $stop;
  assert property (@(posedge clk) valid |-> ($past(data[0:0]) == expected_slice)) else $stop;

  initial begin
    valid = 1;
    data = '{8'h12, 8'h34};
    #1 clk = 1;
    #1 clk = 0;
    expected = data;
    expected_slice[0] = data[0];
    data = '{8'h56, 8'h78};
    valid = 1;
    #1 clk = 1;
    #1;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
