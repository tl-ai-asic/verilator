// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t;
  task automatic collect(output int value);
    value = 0;
    fork begin
      for (int i = 0; i < 4; ++i) begin
        automatic int index = i;
        fork begin
          repeat (index + 1) #1;
          value += 1 << index;
        end join_none
      end
      wait fork;
    end join
  endtask
  initial begin
    int actual;
    collect(actual);
    if (actual != 15 || $time != 4) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
