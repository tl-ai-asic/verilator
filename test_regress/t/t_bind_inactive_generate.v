// DESCRIPTION: Verilator: Binds in unselected generate branches
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module leaf;
  int hits;
endmodule

module probe(ref int hits);
  initial hits++;
endmodule

module t;
  leaf unit0();

  if (0) begin : off_a
    bind missing.first probe p(hits);
    bind leaf probe never_a(hits);
    initial $display("%0d", missing.first.p.hits);
  end
  if (1) begin : on_b
    bind leaf probe once_b(hits);
  end else begin : off_b
    bind missing.second probe q(hits);
    bind leaf probe never_b(hits);
  end

  if (1) begin
    localparam int Chosen = 11;
  end

  initial begin
    if (genblk3.Chosen != 11) $stop;
    #1;
    if (unit0.hits != 1) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
