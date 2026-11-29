// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

module marker;
endmodule

module leaf;
endmodule

module t;
  if (1) begin : gen_target
    leaf inst();
  end
  bind gen_target.inst marker probe();
  if (0) begin : gen_source
    bind t.gen_target.inst marker other();
  end
endmodule
