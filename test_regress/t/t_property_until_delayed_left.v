// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t (
    input clk
);
  int cycle, failures, checks;
  wire start = cycle inside {1, 5, 9, 13};
  wire done = cycle inside {1, 6, 11, 16};
  wire good = cycle inside {6, 10, 14, 15, 16};

  property delayed_until;
    @(posedge clk) start |-> (##1 good) until done;
  endproperty

  cover property (delayed_until) checks++;

  assert property (delayed_until)
  else begin
    if ($sampled(cycle) != 11) $stop;
    failures++;
  end

  always @(posedge clk) begin
    cycle <= cycle + 1;
    if (cycle == 18) begin
      if (failures != 1 || checks != 3) $stop;
      $write("*-* All Finished *-*\n");
      $finish;
    end
  end
endmodule
