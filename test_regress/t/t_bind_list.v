// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain.
// SPDX-FileCopyrightText: 2013 by Ed Lander.
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t;
  int total;

  // Identifiers are relative to bind target
  bind moda: t.u_a1, t.u_a2 mycheck #(.CHECK('h90)) u_check ();

  moda #(.VAL('h10)) u_a1 ();
  moda #(.VAL('h20)) u_a2 ();
  moda #(.VAL('h20)) u_a3 ();

  // A separate unqualified instance list resolves in the declaring module.
  bind moda : u_a2, u_a3 mycheck #(.CHECK('h30)) u_extra ();

  initial begin
    #1;
    `checkh(u_a1.u_check.CHECK, 'h90);
    `checkh(u_a2.u_check.CHECK, 'h90);
    `checkh(u_a2.u_extra.CHECK, 'h30);
    `checkh(u_a3.u_extra.CHECK, 'h30);
    `checkh(total, 4);
    $write("*-* All Finished *-*\n");
    $finish;
  end

endmodule

module moda;
  parameter VAL = 0;
  modb #(.VAL(VAL + 1)) u_b1 ();
  modb #(.VAL(VAL + 2)) u_b2 ();
endmodule

module modb;
  parameter VAL = 0;
endmodule

module mycheck;
  parameter CHECK = 0;
  initial t.total++;
endmodule
