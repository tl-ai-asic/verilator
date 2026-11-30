// DESCRIPTION: Verilator: Assigning null to event handles
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

class Holder;
  event notify_event = null;
  event source;
endclass
module t;
  Holder holder = new;
  initial begin
    -> holder.notify_event;
    `checkd(holder.notify_event.triggered, 0);
    holder.notify_event = holder.source;
    -> holder.source;
    `checkd(holder.notify_event.triggered, 1);
    holder.notify_event = null;
    `checkd(holder.notify_event.triggered, 0);
    `checkd(holder.source.triggered, 1);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
