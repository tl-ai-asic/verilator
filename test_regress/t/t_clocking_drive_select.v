// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  bit clk;
  logic [7:0] word_data, delayed_data;
  typedef struct packed { logic [3:0] payload; logic valid; } item_t;
  item_t item;
  int index;
  int calls;
  function automatic int pick();
    calls++;
    return index;
  endfunction

  clocking cb @(posedge clk);
    output data_out = word_data;
    output item_out = item;
    output #3 delayed_out = delayed_data;
  endclocking

  initial begin
    #1;
    word_data = 8'h81;
    delayed_data = 8'h40;
    item.payload = 4'hb;
    cb.item_out.valid <= 1;
    index = 2;
    cb.data_out[pick() +: 2] <= 3;
    cb.data_out[5] <= 1;
    cb.delayed_out[1:0] <= 3;
    #1 clk = 1;
    #1;
    if (calls != 1 || word_data !== 8'had || item !== 5'h17 || delayed_data !== 8'h40) $stop;
    delayed_data[7:4] = 4'h9;
    #3;
    if (delayed_data !== 8'h93) $stop;

    clk = 0;
    index = 5;
    cb.data_out <= 8'hfe;
    cb.data_out[index] <= 0;
    #1 clk = 1;
    #1;
    if (word_data !== 8'hde) $stop;
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
