// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0


module t;
  int data[];
  int values[2];
  int lower;
  function automatic int previous_index();
    return lower++;
  endfunction
  initial begin
    data = '{10, 20, 30, 40};
    lower = 1;
    values = data[lower +: 2];
    if (values[0] != 20 || values[1] != 30) $stop;
    lower++;
    data[lower -: 2] = '{50, 60};
    if (data[1] != 50 || data[2] != 60) $stop;
    values = data[lower -: 2];
    if (values[0] != 50 || values[1] != 60) $stop;
    lower = 1;
    if (data[previous_index() +: 2] != '{50, 60}) $stop;
    if (lower != 2) $stop;
    lower = -1;
    values = data[lower +: 2];
    if (values[0] != 0 || values[1] != 10) $stop;
    data[lower +: 2] = '{70, 80};
    if (data[0] != 80 || data[1] != 50) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
