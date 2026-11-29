// DESCRIPTION: Verilator: Verilog Test module
// SPDX-FileCopyrightText: 2026 Tao Liu
// SPDX-License-Identifier: CC0-1.0

class item #(int A = 8, int B = A);
endclass

class port #(type T = int);
  typedef port#(T) port_t;
  port_t other;
  function void connect(port_t endpoint);
    other = endpoint;
  endfunction
endclass

class relay #(int A = 8, int B = A);
  port#(item#(A, B)) output_port = new;
endclass

class bench;
  relay#() default_relay = new;
  relay#(65) wide_relay = new;
  port#(item#(65)) input_port = new;

  function void check();
    wide_relay.output_port.connect(input_port);
    if (wide_relay.output_port.other != input_port) $stop;
  endfunction
endclass

module t;
  initial begin
    bench b;
    b = new;
    b.check();
    $display("*-* All Finished *-*");
    $finish;
  end
endmodule
