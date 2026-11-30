<!--
SPDX-FileCopyrightText: 2026 the Verilator contributors
SPDX-License-Identifier: LGPL-3.0-only OR Artistic-2.0
-->

# Ibex core UVM smoke

This runner builds lowRISC's core_ibex UVM testbench, assembles its directed RV32UI `add` test, and runs the upstream Spike scoreboard. A pass requires the software's `TEST_PASS` signature, at least one instruction matched by Spike, a passing UVM banner and zero UVM warnings, errors and fatals.

## Run

Build this Verilator checkout first. Install a RISC-V GCC with RV32 multilib support, its matching objcopy, Z3 and pkg-config. Build the lowRISC Spike `ibex_cosim` branch with `--enable-commitlog --enable-misaligned`. The upstream instructions cover the Spike build and its dependencies. [Ibex co-simulation guide](https://github.com/lowRISC/ibex/blob/fc139e9338e791950174ad8dc66cb25901611c15/doc/03_reference/cosim.rst)

The verified revisions are Ibex `fc139e9338e791950174ad8dc66cb25901611c15` and Spike `aadf648d742de54f0a50eec01ceffd13ed12a1d1`.

```sh
RISCV_GCC=riscv64-unknown-elf-gcc RISCV_OBJCOPY=riscv64-unknown-elf-objcopy \
  python3 uvm-1.2/ibex/run.py --ibex /path/to/ibex \
    --spike-prefix /path/to/installed/spike --out /path/to/build/ibex-add
```

On macOS with Homebrew, the cross tools may be named `riscv64-elf-gcc` and `riscv64-elf-objcopy`. The pinned Spike uses the host typedef `uint`. If the host headers omit it, create a header containing `typedef unsigned int uint;`, add `-include /path/to/header` to `CXXFLAGS` when building Spike, and supply the same flag in `CPPFLAGS` when running this script.

The runner uses the upstream generic RTL and DPI file lists, including the coverage binds, and enables assertions. It compiles the shared clock interface from a build copy with `wait (set_active_called.triggered)` so a named event fired earlier in the time-zero slot can wake the clock generator. The core's gated clock also requires Verilator's `--x-initial-edge` to observe the initial assertion of reset. The build directory holds `simulation.log`, the RTL instruction trace and `spike.log`.

## Instruction cache

The separate `ibex_icache` UVM smoke is blocked. Its sequence issued the first branch 1 ps after the driver clock edge. The clocking-block assertion and clearing of that pulse were scheduled for the same cycle, and the upstream monitor observed no branch pulse. The cache sequence is unchanged.
