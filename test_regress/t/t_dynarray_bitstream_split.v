// DESCRIPTION: Verilator: Verilog Test module
//
// This file ONLY is placed under the Creative Commons Public Domain
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  typedef bit bits_t[];
  byte unsigned bytes_in[];
  bits_t unpacked_bits;
  int unsigned words[];

  function automatic bit check_word(input bits_t bits_in);
    if (bits_in.size() != 32) return 0;
    foreach (bits_in[i])
      if (bits_in[i] != words[0][31 - i]) return 0;
    return 1;
  endfunction

  initial begin
    bytes_in = '{8'h91, 8'h42};
    unpacked_bits = bits_t'(bytes_in);
    if (unpacked_bits.size() != 16) $stop;
    foreach (unpacked_bits[i]) begin
      if (unpacked_bits[i] != bytes_in[i / 8][7 - i % 8]) $stop;
    end
    words = '{32'hbeef1142};
    if (!check_word(bits_t'(words))) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
