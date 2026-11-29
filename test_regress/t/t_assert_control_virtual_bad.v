// DESCRIPTION: Verilator: A virtual interface variable is not a hierarchical assertion scope
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

interface unit_if;
  int n;
  function void check_it;
    assert (1) n++;
  endfunction
endinterface
module t;
  unit_if i();
  virtual unit_if v;
  initial begin
    v = i;
    $assertoff(0, v);
    i.check_it();
  end
endmodule
