// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  typedef logic [4:0] words_t[];
  function automatic words_t make_words;
    words_t result = new[2];
    return result;
  endfunction
  initial begin
    $display("%0d", $bits(words_t));
    $display("%0d", $bits(make_words()));
  end
endmodule
