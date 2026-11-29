// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

class Base;
  static int continued;
  virtual function void terminate();
  endfunction
endclass

class Derived extends Base;
  virtual function void terminate();
    $finish;
    Base::continued++;
  endfunction
endclass

module t;
  task automatic run(Base obj);
    #1;
    obj.terminate();
    Base::continued++;
  endtask

  initial begin
    automatic Derived obj = new;
    run(obj);
    Base::continued++;
  end

  final if (Base::continued == 0) $write("*-* All Finished *-*\n");
endmodule
