// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

`define AS_TEXT(X) `"X`"
`define SAME_LINE   scope.member
`define NEXT_LINE \
    scope.member
`define LATER_LINE \
  \
    scope.member

module t;
  initial begin
    if (`AS_TEXT(`SAME_LINE) != "scope.member") $stop;
    if (`AS_TEXT(`NEXT_LINE) != "scope.member") $stop;
    if (`AS_TEXT(`LATER_LINE) != "scope.member") $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
