// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  class Entry;
    rand int value;
  endclass

  class Group;
    rand Entry entries[];
    int count;
    int offset;
    constraint values {
      foreach (entries[i]) entries[i].value == i + offset;
    }
    function void pre_randomize();
      entries = new[count];
      foreach (entries[i]) entries[i] = new;
    endfunction
  endclass

  class Middle extends Group;
    rand bit middle;
    constraint local_mid { middle == 1; }
  endclass

  class Final extends Middle;
    rand bit ready;
    constraint local_final { ready == 1; }
  endclass

  initial begin
    automatic Final group = new;
    automatic Entry prior;
    group.count = 2;
    group.offset = 20;
    if (group.randomize() != 1) $stop;
    if (group.entries[0].value != 20 || group.entries[1].value != 21) $stop;
    prior = group.entries[0];
    group.count = 1;
    group.offset = 30;
    if (group.randomize() != 1) $stop;
    if (prior.value != 20 || group.entries[0].value != 30) $stop;
    group.count = 3;
    group.offset = 40;
    if (group.randomize() != 1) $stop;
    foreach (group.entries[i]) if (group.entries[i].value != i + 40) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
