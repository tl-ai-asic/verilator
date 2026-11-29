// DESCRIPTION: Verilator: Instance-specific covergroup bin values
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  covergroup cg(input int low, high) with function sample(int v);
    option.per_instance = 1;
    elements: coverpoint v {
      bins values[] = {[low:high], low};
    }
    endpoint: coverpoint v {
      bins last = {high};
    }
    both: cross elements, endpoint;
  endgroup

  cg a, b;
  initial begin
    a = new(2, 3);
    b = new(6, 6);
    a.sample(1);
    a.sample(2);
    if (a.elements.get_inst_coverage() != 50.0) $stop;
    if (a.endpoint.get_inst_coverage() != 0.0) $stop;
    a.sample(3);
    if (a.elements.get_inst_coverage() != 100.0) $stop;
    if (a.endpoint.get_inst_coverage() != 100.0) $stop;
    if (a.both.get_inst_coverage() != 50.0) $stop;
    b.sample(3);
    if (b.get_inst_coverage() != 0.0) $stop;
    b.sample(6);
    if (b.get_inst_coverage() != 100.0) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
