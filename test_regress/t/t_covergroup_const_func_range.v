// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  localparam real Step = 0.5;

  function automatic int index_of(real value);
    return $rtoi($floor(value / Step));
  endfunction

  covergroup ranges with function sample(int value);
    cp: coverpoint value {
      bins lower_values = {[0:index_of(1.5) - 1]};
      bins upper_values = {[index_of(1.5):index_of(5.0)]};
    }
  endgroup

  ranges cov = new;

  initial begin
    cov.sample(2);
    if (cov.get_inst_coverage() != 50.0) $stop;
    cov.sample(3);
    if (cov.get_inst_coverage() != 100.0) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
