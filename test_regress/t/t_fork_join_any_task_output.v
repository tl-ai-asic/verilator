// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class Source;
  task get(input int n, output int result);
    #1;
    result = n;
  endtask
endclass

task automatic read_value(input Source src, input int n, output int result);
  if (n == 0) begin
    result = 9;
    return;
  end
  fork
    begin : worker
      fork
        src.get(n, result);
        #100;
      join_any
      disable fork;
    end
  join
endtask

class Reader;
  Source src = new;
  task check(input int expected);
    int value;
    read_value(src, expected, value);
    if (value != expected) $stop;
  endtask
endclass

module t;
  initial begin
    automatic Reader reader = new;
    for (int i = 1; i <= 2; i++) begin
      automatic int n = i;
      fork
        reader.check(n);
      join_none
    end
    wait fork;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
