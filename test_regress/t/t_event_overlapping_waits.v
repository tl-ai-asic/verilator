// DESCRIPTION: Verilator: Named event waiters armed before and after a trigger
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

class Monitor;
  event tick;
  int seen;

  task listen(int id);
    @tick;
    seen |= id;
  endtask
endclass

module t;
  initial begin
    automatic Monitor mon = new;
    fork
      mon.listen(1);
      mon.listen(2);
    join_none
    #1;
    ->mon.tick;
    fork
      mon.listen(4);
    join_none
    #1;
    `checkd(mon.seen, 3);
    ->mon.tick;
    #1;
    `checkd(mon.seen, 7);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
