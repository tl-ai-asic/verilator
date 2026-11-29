// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

package totals;
  int bindings;
endpackage

module tracker(input int data);
  initial begin
    if (data != 17) $stop;
    ++totals::bindings;
  end
endmodule

module leaf;
  int data = 17;
endmodule

module parent #(parameter bit Enabled = 1);
  int data = 17;
  if (Enabled) begin : present
    if (1) begin : inner
      leaf child();
    end
  end
endmodule

module t;
  parent selected();
  parent sibling();
  parent #(.Enabled(0)) omitted();
  bind selected tracker check_parent(.data);
  bind selected.present.inner.child tracker check_target(.data);
  initial begin
    #1;
    if (totals::bindings != 2 || selected.present.inner.child.check_target.data != 17) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
