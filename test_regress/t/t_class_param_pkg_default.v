// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

// verilog_format: off
`define stop $stop
`define checkd(gotv,expv) do if ((gotv) !== (expv)) begin $write("%%Error: %s:%0d:  got=%0d exp=%0d (%s !== %s)\n", `__FILE__,`__LINE__, (gotv), (expv), `"gotv`", `"expv`"); `stop; end while(0);
// verilog_format: on

package sizes;
  parameter int Word = 16;
endpackage

class Bucket #(int Count = 3, int Width = sizes::Word);
  static int shared_count;
  int id;
endclass

module t;
  Bucket#(5) inferred;
  Bucket#(5, 16) explicit_value;
  Bucket#(5, 17) other;
  initial begin
    other = new;
    inferred = new;
    inferred.id = 7;
    explicit_value = inferred;
    `checkd(explicit_value.id, 7);
    inferred.shared_count = 11;
    `checkd(explicit_value.shared_count, 11);
    `checkd(other.shared_count, 0);
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
