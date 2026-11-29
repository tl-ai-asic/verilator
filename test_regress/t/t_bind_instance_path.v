// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

package counts;
  int instances;
endpackage

module marker #(parameter int Bias = 0) (input int value);
  int observed;
  initial begin
    ++counts::instances;
    observed = value + Bias;
  end
endmodule

module endpoint;
endmodule

module leaf #(parameter int Value = 10);
  int value = Value;
  endpoint serial();
endmodule

module group #(parameter int Value = 10);
  leaf #(.Value(Value)) a();
  leaf #(.Value(Value)) b();
  bind a.serial marker local_probe(.value(6));
endmodule

module binder;
  bind t.left.b.serial marker external_probe(.value(7));
endmodule

module t;
  group left();
  group #(.Value(20)) right();
  binder binds();
  bind t.right.b marker #(.Bias(1)) extra(.value);
  bind left.a marker #(.Bias(3)) probe(.value);
  bind right.b marker #(.Bias(7)) probe(.value);
  initial begin
    #1;
    if (counts::instances != 6 || right.b.extra.observed != 21 || left.a.probe.observed != 13
        || right.b.probe.observed != 27 || left.a.serial.local_probe.observed != 6
        || right.a.serial.local_probe.observed != 6 || left.b.serial.external_probe.observed != 7) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
