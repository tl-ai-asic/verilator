// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module component;
endmodule

module checker_module;
endmodule

module t;
  component inst();
  bind checker_module : inst checker_module mismatched();
endmodule
