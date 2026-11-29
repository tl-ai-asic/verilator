// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  bit clk;
  bit [7:0] data;
  int property_passes;
  int property_failures;

  property member(value, clock);
    @(posedge clock) value inside {'0, '1};
  endproperty

  a: assert property (member(data, clk)) property_passes++;
     else property_failures++;

  initial begin
    data = 8'h00;
    #1 clk = 1;
    #1 clk = 0;
    data = 8'hff;
    #1 clk = 1;
    #1 clk = 0;
    data = 8'h81;
    #1 clk = 1;
    #1 clk = 0;
    if (property_passes != 2 || property_failures != 1) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
