// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  typedef struct { int value; } item_t;
  item_t items[];
  item_t pair[2];
  initial begin
    items = new[4];
    foreach (items[i]) items[i].value = 5 + i;
    pair = items[1:2];
    if (pair[0].value != 6 || pair[1].value != 7) $stop;
    items[2:3] = pair;
    if (items[2].value != 6 || items[3].value != 7) $stop;
    items = items[1:2];
    if (items.size() != 2 || items[0].value != 6 || items[1].value != 6) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
