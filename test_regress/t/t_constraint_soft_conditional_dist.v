// DESCRIPTION: Verilator: Preserve hard bounds and independent guarded preferences
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class Packet;
  rand bit enabled;
  rand int unsigned a, b;
  constraint defaults_c {
    if (enabled) {
      a inside {[1:8]};
      soft a == 2;
      if (enabled) soft b == 7;
    } else {
      a dist {[10:20] :/ 1, [21:30] :/ 1};
    }
  }
endclass

module t;
  initial begin
    Packet p;
    p = new;
    repeat (12) begin
      if (p.randomize() with { enabled == 0; a == 15; } != 1) $stop;
      if (p.a != 15) $stop;
      if (p.randomize() with { enabled == 1; a == 4; } != 1) $stop;
      if (p.a != 4 || p.b != 7) $stop;
    end
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
