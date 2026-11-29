// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  typedef bit [7:0] bytes_t[];
  typedef logic [7:0] queue_t[$];
  bytes_t bytes_in;
  queue_t q;
  initial begin
    q = '{8'hfc, 8'h31};
    bytes_in = bytes_t'(q);
    if (bytes_in.size() != 2 || bytes_in[0] != 8'hfc || bytes_in[1] != 8'h31) $stop;
    bytes_in[1] = 8'h65;
    q = queue_t'(bytes_in);
    if (q.size() != 2 || q[1] != 8'h65) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
