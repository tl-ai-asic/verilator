// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

interface driver_if (inout wire line, inout wire [6:0] bus);
  logic drive;
  assign line = drive;
  logic [6:0] multi;
  assign bus = multi;
  task local_write(logic [6:0] value);
    multi = value;
  endtask
endinterface

class driver;
  virtual driver_if target;

  virtual driver_if source;
  int calls;
  task copy_drive();
    target.multi <= source.multi;
  endtask

  function bit select_release();
    calls++;
    return calls[0];
  endfunction

  task wide(bit data);
    target.multi = select_release() ? {data, 3'bz01, 3'b01z} : 7'b0z0_0z00;
  endtask

  task set(bit release_line);
    if (release_line) target.drive = 1'bz;
    else target.drive = 1'b0;
  endtask
endclass

module t;
  tri1 first, second;
  tri1 [6:0] bus_a, bus_b;
  driver_if a(first, bus_a);
  driver_if b(second, bus_b);
  driver master;
  initial begin
    master = new;
    master.target = a;
    master.set(0);
    master.target = b;
    master.set(0);
    #1;
    `checkh({first, second}, 2'b00);
    master.set(1);
    #1;
    `checkh({first, second}, 2'b01);
    master.target = a;
    master.set(1);
    #1;
    `checkh({first, second}, 2'b11);
    master.set(0);
    #1;
    `checkh({first, second}, 2'b01);
    master.wide(0);
    #1;
    `checkh(bus_a, 7'b0101011);
    `checkh(master.calls, 1);
    master.wide(1);
    #1;
    `checkh(bus_a, 7'b0100100);
    `checkh(master.calls, 2);
    a.local_write(7'b0001100);
    #1;
    `checkh(bus_a, 7'b0001100);
    master.target = b;
    master.wide(1);
    #1;
    `checkh(bus_b, 7'b1101011);
    `checkh(bus_a, 7'b0001100);
    `checkh(master.calls, 3);
    master.source = b;
    master.target = a;
    // A copy of the driver retains every released bit.
    master.copy_drive();
    #1;
    `checkh(bus_a, 7'b1101011);
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
