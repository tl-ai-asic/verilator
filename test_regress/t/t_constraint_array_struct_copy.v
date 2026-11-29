// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

typedef struct { int value; } slot_t;

class Holder;
  rand slot_t entries[int];
  int target;
  constraint values { entries[3].value == target; }

  function new;
    entries[3] = '{value: 0};
  endfunction
endclass

module t;
  initial begin
    Holder original;
    Holder duplicate;
    original = new;
    original.target = 7;
    if (original.randomize() != 1) $stop;
    duplicate = new original;
    duplicate.target = 15;
    if (duplicate.randomize() != 1) $stop;
    if (duplicate.entries[3].value != 15 || original.entries[3].value != 7) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
