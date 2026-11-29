// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

program test_program #(parameter int DELAY = 1) (output bit done, output bit early);
  timeunit 1ns;
  timeprecision 1ns;
  initial #1 early = 1;
  initial #(DELAY) done = 1;
endprogram

module t;
  timeunit 1ns;
  timeprecision 1ns;
  bit done1, done2, early1, early2;

  test_program #(2) p1 (done1, early1);
  test_program #(4) p2 (done2, early2);

  initial #10 $fatal(1, "Program completion did not finish simulation");

  final begin
    if ($time == 4 && done1 && done2 && early1 && early2) $write("*-* All Finished *-*\n");
  end
endmodule
