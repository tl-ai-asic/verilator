// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

package shared;
  int base;
  int visits;

  function automatic int visit();
    visits++;
    return visits;
  endfunction

  function automatic void update(ref int value);
    value += visit();
  endfunction

  function automatic int calculate(const ref int value);
    return base + value;
  endfunction
endpackage

module t;
  int entries[string];
  int values[3] = '{2, 3, 5};
  int observed;

  always_comb observed = shared::calculate(values[2]);

  initial begin
    shared::base = 6;
    shared::update(entries["first"]);
    shared::update(entries["second"]);
    #1;
    if (entries["first"] != 1 || entries["second"] != 2 || shared::visits != 2) $stop;
    if (observed != 11) $stop;
    shared::base = 9;
    #1;
    if (observed != 14) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
