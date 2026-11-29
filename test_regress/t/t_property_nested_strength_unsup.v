// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module t(input clk, a, b);
  assert property (@(posedge clk) a |-> weak(b ##2 a));
endmodule
