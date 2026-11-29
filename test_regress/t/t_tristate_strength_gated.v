// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

module t;
  bit enable_pull, enable_drive;
  wire up, down;
  assign (weak0, pull1) up = enable_pull ? 1'b1 : 1'bz;
  assign (pull0, weak1) down = enable_pull ? 1'b0 : 1'bz;
  assign (strong0, strong1) up = enable_drive ? 1'b0 : 1'bz;
  assign (strong0, strong1) down = enable_drive ? 1'b1 : 1'bz;
  initial begin
    enable_pull = 1;
    #1;
    `checkh(up, 1);
    `checkh(down, 0);
    enable_drive = 1;
    #1;
    `checkh(up, 0);
    `checkh(down, 1);
    enable_drive = 0;
    #1;
    `checkh(up, 1);
    `checkh(down, 0);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
