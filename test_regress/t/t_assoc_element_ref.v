// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  typedef int entries_t[$];
  entries_t groups[string];
  int values[int] = '{default: 7};
  int calls;

  function automatic string key();
    ++calls;
    return "row";
  endfunction

  function automatic void append(ref entries_t row);
    row.push_back(12);
  endfunction

  function automatic int read_value(const ref int value);
    return value;
  endfunction

  initial begin
    append(groups[key()]);
    if (calls != 1 || groups.num() != 1 || groups["row"] != '{12}) $stop;
    if (read_value(values[2]) != 7) $stop;
    if (!values.exists(2)) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
