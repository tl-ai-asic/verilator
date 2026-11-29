// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

class base;
  int total;
  function new(int value, int count = value + 1, int bias = count + 2);
    total = value + count + bias;
  endfunction
endclass

class child extends base;
  function new(int value);
    super.new(value);
  endfunction
endclass

class stopper;
  function new(process target, process victim = target);
    victim.kill();
  endfunction
endclass

module t;
  int calls;
  function automatic int next_value();
    ++calls;
    return 7;
  endfunction
  initial begin
    automatic base first = new(next_value());
    automatic base second = new(.value(2), .bias(10));
    automatic child derived = new(next_value());
    if (first.total != 25 || second.total != 15 || derived.total != 25 || calls != 2) $stop;
    begin
      bit continued;
      fork
        begin
          automatic stopper obj = new(process::self());
          continued = 1;
        end
      join
      if (continued) $stop;
    end
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
