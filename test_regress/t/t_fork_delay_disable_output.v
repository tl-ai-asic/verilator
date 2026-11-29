// DESCRIPTION: Verilator: A fork killed before task output is copied
// SPDX-FileCopyrightText: 2026 Wilson Snyder
// SPDX-License-Identifier: CC0-1.0

module t;
  task automatic receive(output int value);
    fork
      begin
        fork
          begin #1; value = 17; end
          begin #4; value = 99; end
        join_any
        #0;
        disable fork;
      end
    join
  endtask
  initial begin
    int value;
    receive(value);
    if (value != 17) $stop;
    #6;
    if (value != 17) $stop;
    $write("*-* All Finished *-*\n");
    $finish;
  end
endmodule
