// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkh(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got='h%x exp='h%x\n", `__FILE__,`__LINE__, (gotv), (expv)); `stop; end while(0);
// verilog_format: on

interface drivers(inout wire line);
  bit active, value, bias;
  assign (strong0, strong1) line = active ? value : 1'bz;
  assign (weak0, weak1) line = bias ? 1'b0 : 1'bz;
endinterface

module bias(inout line, input enable);
  assign (weak0, pull1) line = enable ? 1'b1 : 1'bz;
endmodule

module t;
  wire line;
  drivers source(line);
  bit enable_pull;
  bias extra_bias(line, enable_pull);
  assign (pull0, pull1) line = enable_pull ? 1'b1 : 1'bz;
  initial begin
    source.bias = 1;
    enable_pull = 1;
    #1;
    `checkh(line, 1);
    `checkh(source.line, 1);
    source.active = 1;
    source.value = 0;
    #1;
    `checkh(line, 0);
    `checkh(source.line, 0);
    source.value = 1;
    #1;
    `checkh(line, 1);
    `checkh(source.line, 1);
    source.active = 0;
    enable_pull = 0;
    #1;
    `checkh(line, 0);
    `checkh(source.line, 0);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
