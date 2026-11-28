<!--
SPDX-FileCopyrightText: 2026 Tao Liu
SPDX-License-Identifier: Apache-2.0
-->

# Accellera UVM 1.2 regression

This directory contains the Accellera UVM 1.2 regression and a Verilator adapter.
The `upstream/` tree contains the tests, library, examples, and original tools from
SourceForge tag `UVM_1_2_RELEASE` at `71f30a7473118b3cea582d7673c3af8e161fce71`.
The snapshot was tested with Verilator `5.055 devel` at `664f8840e`.

[Accellera release tree](https://sourceforge.net/p/uvm/code/ci/UVM_1_2_RELEASE/tree/)

## Run

Build Verilator in the checkout and have Python 3, Perl, GNU Make, a C++20
compiler, and Z3 on `PATH`. Then run from the repository root.

```sh
python3 uvm-1.2/run.py --workers 8 --build-jobs 2
```

Use `--verilator /path/to/bin/verilator` to select another local build.
For a quick check, select the Hello World case.

```sh
python3 uvm-1.2/run.py --stage sv --match 00basic/00hello/
```

Use `--stage sv` for SystemVerilog cases, `--stage scripts` for Perl and
Makefile cases, or `--case-list FILE` to select test directories relative to
`upstream/tests`. Each run creates a new directory in `uvm-1.2/out/` by default.
The directory contains `results.jsonl` and separate build, simulation, and
checker logs. Use `--output-dir` to change the output location.

The runner includes the `XXfail` failure controls and reports cases that require
mixed-language simulation as `blocked`. It exits with status 1 when a regular
case fails or times out, or when a failure control passes, is blocked, or times
out.

The adapter runs the VCS-shaped example recipes with Verilator and compares
transcripts using Accellera's original checks and reference files. It uses the
Verilator VPI backdoor from this checkout with the bundled UVM 1.2 DPI sources.
The upstream license and notices are in `upstream/distrib/`.
