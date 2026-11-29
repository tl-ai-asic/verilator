// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  bit clk;
  bit changed, valid;
  bit [95:0] words[4:3];
  global clocking @(posedge clk);
  endclocking

  property check_array(values);
    @(posedge clk) valid |-> ($stable(values) == !changed) && ($changed(values) == changed)
      && ($stable_gclk(values) == !changed) && ($changed_gclk(values) == changed);
  endproperty
  assert property (check_array(words));

  initial begin
    #2 clk = 1;
    #2 clk = 0;
    valid = 1;
    words[3][88] = 1;
    changed = 1;
    #2 clk = 1;
    #2 clk = 0;
    changed = 0;
    #2 clk = 1;
    #2 clk = 0;
    changed = 1;
    words[4] = 1;
    #2 clk = 1;
    #2;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
